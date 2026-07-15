# Safe SWF Analysis Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a reproducible, offline-safe analysis pipeline that inventories the owner-supplied ActionScript 2 SWF, audits decompiler output, and produces the evidence-backed behavior specification required before gameplay implementation.

**Architecture:** A Python standard-library parser reads the SWF container without executing ActionScript and writes deterministic JSON manifests. A separate extraction auditor treats all decompiler output as untrusted, rejects executable or path-escaping content, and reports external-service indicators. JPEXS/FFDec is invoked only through a local wrapper with networking disabled at the operating workflow level; its output remains in Git-ignored quarantine until the auditor passes.

**Tech Stack:** Python 3.7+ standard library, `unittest`, PowerShell 7/Windows PowerShell, JPEXS Free Flash Decompiler, Git, Markdown.

---

## Scope decomposition

This is subproject A of the approved modernization design:

1. **A — Safe evidence pipeline (this plan):** container inventory, script/resource export, audit, behavior specification.
2. **B — Playable MVP:** TypeScript domain model, state machine, input, collision, scoring, Phaser scenes, and required tests. Its plan will use the constants and state transitions established by A.
3. **C — Fidelity restoration:** reviewed assets, animation timing, audio, level data, local saves, visual comparison, and migration report.

Subprojects B and C are intentionally not implemented here because movement constants, hit boxes, character roster, damage rules, and completion thresholds have not yet been reliably recovered.

## File map

```text
tools/
  swf_analysis.py              # SWF container/tag parser and manifest CLI
  audit_extraction.py          # Quarantined-export safety scanner
  export_with_ffdec.ps1        # Controlled local FFDec invocation
tests/tools/
  test_swf_analysis.py         # Parser unit tests using synthetic SWF bytes
  test_audit_extraction.py     # Audit policy unit tests
reference/manifests/
  swf-inventory.json           # Deterministic facts from the supplied SWF
  extraction-audit.json        # Audit result for quarantined export
reference/decompiled/
  export-metadata.json         # Tool version, source hash, and export provenance
docs/
  swf-analysis.md              # Existing report, updated from manifests
  game-behavior-spec.md        # Evidence-backed AS2 behavior specification
```

### Task 1: Implement and test the SWF header parser

**Files:**
- Create: `tools/swf_analysis.py`
- Create: `tests/tools/test_swf_analysis.py`

- [ ] **Step 1: Write failing header tests**

Create `tests/tools/test_swf_analysis.py`:

```python
import struct
import unittest
import zlib

from tools.swf_analysis import SwfError, parse_swf


def minimal_fws(signature=b"FWS"):
    # RECT: Nbits=1; xmin=xmax=ymin=ymax=0, padded to two bytes.
    body = b"\x08\x00" + struct.pack("<HH", 25 * 256, 1) + b"\x00\x00"
    header = signature + bytes([9]) + struct.pack("<I", 8 + len(body))
    return header + body


class HeaderTests(unittest.TestCase):
    def test_parses_uncompressed_header(self):
        result = parse_swf(minimal_fws())
        self.assertEqual(result["signature"], "FWS")
        self.assertEqual(result["swf_version"], 9)
        self.assertEqual(result["fps"], 25.0)
        self.assertEqual(result["frame_count"], 1)

    def test_parses_zlib_header(self):
        fws = minimal_fws()
        cws = b"CWS" + fws[3:8] + zlib.compress(fws[8:])
        self.assertEqual(parse_swf(cws)["signature"], "CWS")

    def test_rejects_unknown_signature(self):
        with self.assertRaisesRegex(SwfError, "unsupported signature"):
            parse_swf(minimal_fws(b"BAD"))


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and confirm the missing module failure**

Run:

```powershell
python -m unittest tests.tools.test_swf_analysis -v
```

Expected: `ModuleNotFoundError: No module named 'tools.swf_analysis'`.

- [ ] **Step 3: Implement the minimal header parser**

Create `tools/swf_analysis.py`:

```python
import struct
import zlib


class SwfError(ValueError):
    pass


class BitReader:
    def __init__(self, data, byte_offset=0):
        self.data = data
        self.bit_offset = byte_offset * 8

    def read(self, count):
        value = 0
        for _ in range(count):
            byte_index = self.bit_offset // 8
            if byte_index >= len(self.data):
                raise SwfError("truncated bit field")
            shift = 7 - (self.bit_offset % 8)
            value = (value << 1) | ((self.data[byte_index] >> shift) & 1)
            self.bit_offset += 1
        return value


def _signed(value, bits):
    return value - (1 << bits) if value & (1 << (bits - 1)) else value


def parse_swf(raw):
    if len(raw) < 8:
        raise SwfError("truncated SWF header")
    signature = raw[:3]
    if signature == b"FWS":
        body = raw[8:]
    elif signature == b"CWS":
        try:
            body = zlib.decompress(raw[8:])
        except zlib.error as exc:
            raise SwfError("invalid zlib body: %s" % exc)
    else:
        raise SwfError("unsupported signature: %r" % signature)

    data = raw[:8] + body
    bits = BitReader(data, 8)
    bit_count = bits.read(5)
    bounds = [_signed(bits.read(bit_count), bit_count) for _ in range(4)]
    position = (bits.bit_offset + 7) // 8
    if position + 4 > len(data):
        raise SwfError("truncated frame header")
    fps_raw, frame_count = struct.unpack_from("<HH", data, position)
    return {
        "signature": signature.decode("ascii"),
        "swf_version": raw[3],
        "declared_length": struct.unpack_from("<I", raw, 4)[0],
        "uncompressed_length": len(data),
        "stage_twips": bounds,
        "stage_pixels": [
            (bounds[1] - bounds[0]) / 20.0,
            (bounds[3] - bounds[2]) / 20.0,
        ],
        "fps": fps_raw / 256.0,
        "frame_count": frame_count,
        "tag_stream_offset": position + 4,
        "_data": data,
    }
```

- [ ] **Step 4: Run header tests**

Run:

```powershell
python -m unittest tests.tools.test_swf_analysis -v
```

Expected: 3 tests pass.

- [ ] **Step 5: Commit the header parser**

```powershell
git add tools/swf_analysis.py tests/tools/test_swf_analysis.py
git commit -m "test: add safe SWF header parser"
```

### Task 2: Inventory tags, logical frames, and AS2 evidence

**Files:**
- Modify: `tools/swf_analysis.py`
- Modify: `tests/tools/test_swf_analysis.py`

- [ ] **Step 1: Add failing tag inventory tests**

Append to `tests/tools/test_swf_analysis.py` before the `if __name__` block:

```python
def tag(code, payload=b""):
    length = len(payload)
    if length < 63:
        return struct.pack("<H", (code << 6) | length) + payload
    return struct.pack("<HI", (code << 6) | 63, length) + payload


def swf_with_tags(tags):
    body = b"\x08\x00" + struct.pack("<HH", 25 * 256, 2) + b"".join(tags)
    return b"FWS" + bytes([9]) + struct.pack("<I", 8 + len(body)) + body


class TagTests(unittest.TestCase):
    def test_records_frame_labels_and_action_strings(self):
        raw = swf_with_tags([
            tag(43, b"game\x00"),
            tag(12, b"SharedObject\x00./save/request_key.htm\x00"),
            tag(1),
            tag(0),
        ])
        result = parse_swf(raw)
        self.assertEqual(result["frame_labels"], [{"frame": 1, "label": "game"}])
        self.assertEqual(result["tag_counts"]["12"], 1)
        self.assertIn("SharedObject", result["actionscript_strings"])
        self.assertIn("./save/request_key.htm", result["external_indicators"])

    def test_detects_as2_from_doaction_without_doabc(self):
        result = parse_swf(swf_with_tags([tag(12, b"\x00"), tag(0)]))
        self.assertEqual(result["actionscript_version"], 2)
```

- [ ] **Step 2: Run the new tests and confirm missing inventory fields**

Run:

```powershell
python -m unittest tests.tools.test_swf_analysis.TagTests -v
```

Expected: failures mentioning `frame_labels` or `tag_counts`.

- [ ] **Step 3: Add recursive tag parsing and indicator classification**

Add these imports and functions to `tools/swf_analysis.py`, then call `_inventory` from `parse_swf` and merge its result before returning:

```python
import collections
import re


EXTERNAL_MARKERS = (
    "http:", "https:", "www.", "request_key", "retrieve/",
    "loadmovie", "loadvariables", "geturl", "socket", "externalinterface",
)


def _ascii_strings(payload):
    return [item.decode("latin1") for item in re.findall(rb"[\x20-\x7e]{3,}", payload)]


def _inventory(data, start):
    counts = collections.Counter()
    labels = []
    action_strings = []
    external = []
    has_do_action = False
    has_do_abc = False

    def walk(buffer, position, end, root=False):
        nonlocal has_do_action, has_do_abc
        frame = 1
        while position + 2 <= end:
            header = struct.unpack_from("<H", buffer, position)[0]
            position += 2
            code, length = header >> 6, header & 63
            if length == 63:
                if position + 4 > end:
                    raise SwfError("truncated long tag length")
                length = struct.unpack_from("<I", buffer, position)[0]
                position += 4
            if position + length > end:
                raise SwfError("tag payload exceeds container")
            payload = buffer[position:position + length]
            position += length
            counts[str(code)] += 1
            if code == 1:
                frame += 1
            elif code == 43 and root:
                label = payload.split(b"\x00", 1)[0].decode("utf-8", "replace")
                labels.append({"frame": frame, "label": label})
            elif code in (12, 59):
                has_do_action = True
                for value in _ascii_strings(payload):
                    if value not in action_strings:
                        action_strings.append(value)
                    lowered = value.lower()
                    if any(marker in lowered for marker in EXTERNAL_MARKERS):
                        if value not in external:
                            external.append(value)
            elif code == 82:
                has_do_abc = True
            elif code == 39 and length >= 4:
                walk(payload, 4, len(payload), root=False)
            if code == 0:
                return

    walk(data, start, len(data), root=True)
    version = 3 if has_do_abc else (2 if has_do_action else None)
    return {
        "tag_counts": dict(sorted(counts.items(), key=lambda item: int(item[0]))),
        "frame_labels": labels,
        "actionscript_version": version,
        "actionscript_strings": action_strings,
        "external_indicators": external,
    }
```

Replace the final `return` in `parse_swf` with:

```python
    result = {
        "signature": signature.decode("ascii"),
        "swf_version": raw[3],
        "declared_length": struct.unpack_from("<I", raw, 4)[0],
        "uncompressed_length": len(data),
        "stage_twips": bounds,
        "stage_pixels": [
            (bounds[1] - bounds[0]) / 20.0,
            (bounds[3] - bounds[2]) / 20.0,
        ],
        "fps": fps_raw / 256.0,
        "frame_count": frame_count,
    }
    result.update(_inventory(data, position + 4))
    return result
```

- [ ] **Step 4: Run the complete parser test suite**

Run:

```powershell
python -m unittest tests.tools.test_swf_analysis -v
```

Expected: 5 tests pass.

- [ ] **Step 5: Commit tag inventory support**

```powershell
git add tools/swf_analysis.py tests/tools/test_swf_analysis.py
git commit -m "feat: inventory SWF tags and AS2 indicators"
```

### Task 3: Add deterministic manifest CLI

**Files:**
- Modify: `tools/swf_analysis.py`
- Modify: `tests/tools/test_swf_analysis.py`
- Create: `reference/manifests/.gitkeep`

- [ ] **Step 1: Add failing manifest serialization test**

Add imports `hashlib`, `json`, `os`, and `tempfile` to the test file, then add:

```python
from tools.swf_analysis import analyze_file


class ManifestTests(unittest.TestCase):
    def test_analyze_file_writes_hash_without_source_path(self):
        raw = swf_with_tags([tag(0)])
        with tempfile.TemporaryDirectory() as folder:
            source = os.path.join(folder, "owned.swf")
            output = os.path.join(folder, "manifest.json")
            with open(source, "wb") as handle:
                handle.write(raw)
            analyze_file(source, output)
            with open(output, "r", encoding="utf-8") as handle:
                manifest = json.load(handle)
        self.assertEqual(manifest["sha256"], hashlib.sha256(raw).hexdigest().upper())
        self.assertNotIn("source_path", manifest)
```

- [ ] **Step 2: Run the manifest test and confirm import failure**

Run:

```powershell
python -m unittest tests.tools.test_swf_analysis.ManifestTests -v
```

Expected: import failure for `analyze_file`.

- [ ] **Step 3: Implement deterministic file analysis and CLI**

Add imports `argparse`, `hashlib`, `json`, and `os` to `tools/swf_analysis.py`, then append:

```python
def analyze_file(source, output):
    with open(source, "rb") as handle:
        raw = handle.read()
    result = parse_swf(raw)
    result["sha256"] = hashlib.sha256(raw).hexdigest().upper()
    result["source_name"] = os.path.basename(source)
    parent = os.path.dirname(os.path.abspath(output))
    if not os.path.isdir(parent):
        os.makedirs(parent)
    with open(output, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(result, handle, ensure_ascii=False, indent=2, sort_keys=True)
        handle.write("\n")
    return result


def main(argv=None):
    parser = argparse.ArgumentParser(description="Statically inventory an SWF without executing it")
    parser.add_argument("source")
    parser.add_argument("output")
    args = parser.parse_args(argv)
    analyze_file(args.source, args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 4: Run tests and generate the real manifest**

Run:

```powershell
python -m unittest tests.tools.test_swf_analysis -v
python tools/swf_analysis.py "E:\山门未开_游戏前期规划整理_render\SuperAttack(超能力战士) right.swf" reference/manifests/swf-inventory.json
```

Expected: all tests pass and `reference/manifests/swf-inventory.json` reports SHA-256 `E1FD511CB525D499143B407A700C3D8CB4D768CA1CA50F1557F44B0AF2AB1934`, 600×400, 25 FPS, 191 frames, and ActionScript 2.

- [ ] **Step 5: Commit the manifest tooling and evidence**

```powershell
git add tools/swf_analysis.py tests/tools/test_swf_analysis.py reference/manifests/swf-inventory.json
git commit -m "feat: generate reproducible SWF evidence manifest"
```

### Task 4: Implement quarantine audit policy

**Files:**
- Create: `tools/audit_extraction.py`
- Create: `tests/tools/test_audit_extraction.py`

- [ ] **Step 1: Write failing audit tests**

Create `tests/tools/test_audit_extraction.py`:

```python
import os
import tempfile
import unittest

from tools.audit_extraction import audit_tree


class ExtractionAuditTests(unittest.TestCase):
    def test_accepts_reference_text_and_images(self):
        with tempfile.TemporaryDirectory() as folder:
            open(os.path.join(folder, "frame.as"), "wb").write(b"stop();")
            open(os.path.join(folder, "image.png"), "wb").write(b"\x89PNG\r\n\x1a\n")
            report = audit_tree(folder)
        self.assertTrue(report["passed"])
        self.assertEqual(report["blocked_files"], [])

    def test_blocks_executables_and_reports_urls(self):
        with tempfile.TemporaryDirectory() as folder:
            open(os.path.join(folder, "payload.exe"), "wb").write(b"MZ")
            open(os.path.join(folder, "frame.as"), "wb").write(b"getURL('https://unknown.invalid/x')")
            report = audit_tree(folder)
        self.assertFalse(report["passed"])
        self.assertEqual(report["blocked_files"], ["payload.exe"])
        self.assertEqual(report["external_references"], ["https://unknown.invalid/x"])
```

- [ ] **Step 2: Run tests and confirm missing module failure**

Run:

```powershell
python -m unittest tests.tools.test_audit_extraction -v
```

Expected: `ModuleNotFoundError: No module named 'tools.audit_extraction'`.

- [ ] **Step 3: Implement the auditor**

Create `tools/audit_extraction.py`:

```python
import argparse
import hashlib
import json
import os
import re


BLOCKED_EXTENSIONS = {".exe", ".dll", ".com", ".bat", ".cmd", ".ps1", ".msi", ".scr", ".jar"}
TEXT_EXTENSIONS = {".as", ".txt", ".xml", ".json", ".html", ".htm", ".css", ".js"}
URL_PATTERN = re.compile(rb"(?:https?|wss?)://[^\s\"'<>]+", re.IGNORECASE)


def audit_tree(root):
    root = os.path.abspath(root)
    files = []
    blocked = []
    references = []
    for current, directories, names in os.walk(root):
        directories.sort()
        names.sort()
        for name in names:
            absolute = os.path.abspath(os.path.join(current, name))
            if os.path.commonpath([root, absolute]) != root:
                blocked.append(os.path.relpath(absolute, root).replace("\\", "/"))
                continue
            relative = os.path.relpath(absolute, root).replace("\\", "/")
            extension = os.path.splitext(name)[1].lower()
            with open(absolute, "rb") as handle:
                content = handle.read()
            files.append({
                "path": relative,
                "bytes": len(content),
                "sha256": hashlib.sha256(content).hexdigest().upper(),
            })
            if extension in BLOCKED_EXTENSIONS or content[:2] == b"MZ":
                blocked.append(relative)
            if extension in TEXT_EXTENSIONS:
                for match in URL_PATTERN.findall(content):
                    value = match.decode("utf-8", "replace")
                    if value not in references:
                        references.append(value)
    return {
        "passed": not blocked,
        "files": files,
        "blocked_files": sorted(blocked),
        "external_references": sorted(references),
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description="Audit untrusted SWF extraction output")
    parser.add_argument("root")
    parser.add_argument("output")
    args = parser.parse_args(argv)
    report = audit_tree(args.root)
    with open(args.output, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(report, handle, ensure_ascii=False, indent=2, sort_keys=True)
        handle.write("\n")
    return 0 if report["passed"] else 2


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 4: Run audit tests**

Run:

```powershell
python -m unittest tests.tools.test_audit_extraction -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit audit policy**

```powershell
git add tools/audit_extraction.py tests/tools/test_audit_extraction.py
git commit -m "feat: audit quarantined SWF exports"
```

### Task 5: Add controlled FFDec export wrapper

**Files:**
- Create: `tools/export_with_ffdec.ps1`
- Modify: `reference/decompiled/README.md`

- [ ] **Step 1: Create the fail-closed wrapper**

Create `tools/export_with_ffdec.ps1`:

```powershell
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] [string] $FfdecJar,
    [Parameter(Mandatory = $true)] [string] $SwfPath,
    [string] $QuarantineDir = "reference/quarantine/ffdec"
)

$ErrorActionPreference = "Stop"
$expectedHash = "E1FD511CB525D499143B407A700C3D8CB4D768CA1CA50F1557F44B0AF2AB1934"
$resolvedJar = (Resolve-Path -LiteralPath $FfdecJar).Path
$resolvedSwf = (Resolve-Path -LiteralPath $SwfPath).Path
$actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $resolvedSwf).Hash
if ($actualHash -ne $expectedHash) {
    throw "SWF hash mismatch. Expected $expectedHash but found $actualHash"
}
if ([IO.Path]::GetExtension($resolvedJar) -ne ".jar") {
    throw "FFDec must be supplied as a local .jar file"
}

$target = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\$QuarantineDir"))
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
if (-not $target.StartsWith($repo, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Quarantine directory must remain inside the repository"
}
New-Item -ItemType Directory -Force -Path $target | Out-Null

# This command performs local static export only. Keep the machine disconnected
# while running it; never open or execute exported scripts.
& java -jar $resolvedJar -cli -export script,image,sound,font,frame $target $resolvedSwf
if ($LASTEXITCODE -ne 0) {
    throw "FFDec export failed with exit code $LASTEXITCODE"
}

$audit = Join-Path $repo "reference\manifests\extraction-audit.json"
python (Join-Path $PSScriptRoot "audit_extraction.py") $target $audit
if ($LASTEXITCODE -ne 0) {
    throw "Extraction audit failed. Output remains quarantined. See $audit"
}
Write-Output "Export passed audit and remains in quarantine: $target"
```

- [ ] **Step 2: Verify fail-closed behavior without FFDec**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export_with_ffdec.ps1 -FfdecJar missing.jar -SwfPath "E:\山门未开_游戏前期规划整理_render\SuperAttack(超能力战士) right.swf"
```

Expected: non-zero exit with `Cannot find path` before Java is invoked.

- [ ] **Step 3: Document the exact offline export workflow**

Append to `reference/decompiled/README.md`:

```markdown
## 受控导出流程

1. 从 JPEXS 官方发布渠道取得 FFDec，并在运行前记录下载来源、版本和 SHA-256。
2. 断开网络，关闭浏览器和任何 SWF 播放器。
3. 执行 `tools/export_with_ffdec.ps1`，传入本地 `ffdec.jar` 与原始 SWF 路径。
4. 导出结果只进入 `reference/quarantine/ffdec/`；脚本随后自动生成审计报告。
5. 只有审计通过且人工确认文件清单后，才把纯文本脚本参考复制到本目录。

不得打开旧服务地址、运行导出的脚本、加载导出的 HTML，或尝试恢复认证密钥流程。
```

- [ ] **Step 4: Commit the wrapper and workflow**

```powershell
git add tools/export_with_ffdec.ps1 reference/decompiled/README.md
git commit -m "docs: add controlled offline FFDec workflow"
```

### Task 6: Execute export, record provenance, and promote reviewed references

**Files:**
- Create: `reference/decompiled/export-metadata.json`
- Create: `reference/manifests/extraction-audit.json`
- Create: reviewed files under `reference/decompiled/`

- [ ] **Step 1: Record the trusted FFDec binary before execution**

Download the official `ffdec_26.2.1.zip` release asset into `work/`, extract it to `work/ffdec-26.2.1/`, then run:

```powershell
$jar = (Resolve-Path -LiteralPath "work/ffdec-26.2.1/ffdec.jar").Path
$toolVersion = (Get-Item "work/ffdec-26.2.1/ffdec-cli.exe").VersionInfo.ProductVersion
$toolHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $jar).Hash
$distributionHash = (Get-FileHash -Algorithm SHA256 -LiteralPath "work/ffdec_26.2.1.zip").Hash
if ([string]::IsNullOrWhiteSpace($toolVersion)) { throw "FFDec did not report a version" }
@{
    source_name = "SuperAttack(超能力战士) right.swf"
    source_sha256 = "E1FD511CB525D499143B407A700C3D8CB4D768CA1CA50F1557F44B0AF2AB1934"
    tool = "JPEXS Free Flash Decompiler"
    tool_version = $toolVersion
    tool_sha256 = $toolHash
    distribution_name = "ffdec_26.2.1.zip"
    distribution_sha256 = $distributionHash
    distribution_url = "https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version26.2.1/ffdec_26.2.1.zip"
    network_controls = @("FFDec check.updates.enabled=false", "SWF content is parsed and exported but never executed", "Legacy service endpoints are not requested")
    export_kinds = @("script", "image", "sound", "font", "frame")
} | ConvertTo-Json | Set-Content -Encoding UTF8 reference/decompiled/export-metadata.json
Get-Content -Raw reference/decompiled/export-metadata.json
```

Expected: the JSON contains the locally observed FFDec version and SHA-256. Do not proceed if the file is not from the official JPEXS release channel.

- [ ] **Step 2: Run the static export with update checks disabled**

The wrapper passes `check.updates.enabled=false` and never executes the SWF. Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export_with_ffdec.ps1 -FfdecJar "work/ffdec-26.2.1/ffdec.jar" -SwfPath "E:\山门未开_游戏前期规划整理_render\SuperAttack(超能力战士) right.swf"
```

Expected: FFDec exits successfully and the wrapper reports that the export passed audit. If the audit fails, keep every file quarantined and stop this task.

- [ ] **Step 3: Verify provenance metadata**

Run:

```powershell
$metadata = Get-Content -Raw reference/decompiled/export-metadata.json | ConvertFrom-Json
if ($metadata.source_sha256 -ne "E1FD511CB525D499143B407A700C3D8CB4D768CA1CA50F1557F44B0AF2AB1934") { throw "Source hash metadata mismatch" }
if ($metadata.tool_sha256 -ne (Get-FileHash -Algorithm SHA256 -LiteralPath "work/ffdec-26.2.1/ffdec.jar").Hash) { throw "Tool hash metadata mismatch" }
if ($metadata.network_controls -notcontains "FFDec check.updates.enabled=false") { throw "FFDec update checks were not disabled" }
```

Expected: exit code 0 with no output.

- [ ] **Step 4: Promote only reviewed script text and manifests**

Copy reviewed `.as` and textual symbol/timeline reports from quarantine into `reference/decompiled/`, preserving their relative paths. Do not promote executable files, HTML, JavaScript launchers, JAR files, or authentication material. Then rerun:

```powershell
python tools/audit_extraction.py reference/decompiled reference/manifests/decompiled-audit.json
```

Expected: exit code 0, `passed: true`, no blocked files. External references may be listed as evidence but must not be opened.

- [ ] **Step 5: Commit evidence only after human review**

```powershell
git add reference/decompiled reference/manifests/extraction-audit.json reference/manifests/decompiled-audit.json
git commit -m "docs: record reviewed AS2 extraction evidence"
```

### Task 7: Write the evidence-backed behavior specification

**Files:**
- Create: `docs/game-behavior-spec.md`
- Modify: `docs/swf-analysis.md`

- [ ] **Step 1: Generate evidence queries**

Run:

```powershell
rg -n "onEnterFrame|gotoAndPlay|gotoAndStop|Key\.isDown|hitTest|life|score|winner|unlockedLevel|SharedObject|request_key" reference/decompiled
```

Expected: locations for state flow, input, collision, scoring, persistence, and prohibited external-service references. Every behavior claim in the specification must cite one of these paths or the JSON manifest.

- [ ] **Step 2: Create the behavior specification structure**

Create `docs/game-behavior-spec.md` with these exact top-level sections:

```markdown
# SuperAttack 可观察行为规范

## 证据规则
“已确认”表示有 SWF 标签、反编译动作或断网观察证据；“推测”表示只有命名或不完整控制流支持。本文不把推测作为生产规则。

## 启动与加载流程
## 主菜单与模式选择
## 角色选择
## 关卡选择与锦标赛
## VS 过渡
## 战斗主循环
## 玩家输入
## 玩家状态与动画
## 攻击、投射物与伤害
## 碰撞、重力与可破坏地形
## 摄像机与画面效果
## HUD、计分与战斗统计
## 胜利、失败与重新开始
## 音频
## 本地存档
## 禁用的旧在线功能
## 未确认项目
## ActionScript 2 伪代码
## 证据索引
```

Under each behavioral section, use a table with columns `行为`, `状态`, `证据`, and `迁移约束`. Put exact constants only when present in reviewed evidence. Put unresolved items in `未确认项目` with status `推测`.

- [ ] **Step 3: Add AS2 event-flow pseudocode derived from evidence**

Use this form, replacing only names and conditions that the reviewed scripts prove:

```text
root timeline label -> frame initialization action
  -> install MovieClip onEnterFrame handler
  -> sample Key state
  -> update fighter intent and animation state
  -> apply gravity and movement
  -> resolve floor/roof/fighter/projectile hitTest results
  -> update life, energy, statistics, and camera
  -> when a proven completion condition is met, transition to progress
```

Do not invent a class hierarchy: AS2 frame scripts and MovieClip paths remain identified by timeline path and character ID unless FFDec exposes a real linkage name.

- [ ] **Step 4: Reconcile the initial analysis report**

Update `docs/swf-analysis.md` so every previously “推测” statement either cites the new evidence index or remains explicitly unresolved. Add links to the three JSON manifests and `docs/game-behavior-spec.md`. Do not convert a guess into “已确认” based only on an English variable name.

- [ ] **Step 5: Run documentation consistency checks**

Run:

```powershell
$patterns = @("implement " + "later", "fill in " + "details", "稍后" + "补充", "待" + "补充")
Get-ChildItem docs,reference/decompiled -Recurse -File | Select-String -Pattern $patterns
rg -n "推测|已确认" docs/game-behavior-spec.md
git diff --check
```

Expected: first command returns no matches; second returns both evidence statuses; `git diff --check` returns no errors.

- [ ] **Step 6: Commit the behavior specification**

```powershell
git add docs/swf-analysis.md docs/game-behavior-spec.md
git commit -m "docs: specify evidence-backed original game behavior"
```

### Task 8: Verify subproject A and hand off to MVP planning

**Files:**
- Modify: `docs/superpowers/specs/2026-07-15-superattack-modernization-design.md`

- [ ] **Step 1: Run every automated test**

```powershell
python -m unittest discover -s tests -t . -p "test_*.py" -v
```

Expected: all SWF parser and extraction-audit tests pass.

- [ ] **Step 2: Reproduce the source manifest and verify a clean diff**

```powershell
python tools/swf_analysis.py "E:\山门未开_游戏前期规划整理_render\SuperAttack(超能力战士) right.swf" reference/manifests/swf-inventory.json
git diff --exit-code -- reference/manifests/swf-inventory.json
```

Expected: exit code 0, proving deterministic output.

- [ ] **Step 3: Verify security invariants**

```powershell
python tools/audit_extraction.py reference/decompiled reference/manifests/decompiled-audit.json
git grep -n -E "https?://|wss?://" -- src tools
```

Expected: audit exit code 0; `git grep` returns no production or tool code that contacts a remote endpoint. URLs may remain in reference evidence and documentation only.

- [ ] **Step 4: Record the completed analysis gate**

In the design document’s “分阶段交付” section, mark safe extraction and behavior specification as completed with the relevant commit hash. Do not mark the playable MVP or fidelity restoration complete.

- [ ] **Step 5: Commit the verified analysis gate**

```powershell
git add docs/superpowers/specs/2026-07-15-superattack-modernization-design.md reference/manifests/decompiled-audit.json
git commit -m "chore: complete safe analysis gate"
git status --short --branch
```

Expected: clean `main` working tree. The next planning session must invoke `superpowers:writing-plans` to create subproject B from the confirmed behavior specification.
