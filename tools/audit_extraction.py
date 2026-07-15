import argparse
import hashlib
import json
import os
import re


BLOCKED_EXTENSIONS = {".exe", ".dll", ".com", ".bat", ".cmd", ".ps1", ".msi", ".scr", ".jar"}
TEXT_EXTENSIONS = {".as", ".txt", ".xml", ".json", ".html", ".htm", ".css", ".js"}
URL_PATTERN = re.compile(rb"(?:https?|wss?)://[^\s\"'<>]+", re.IGNORECASE)
LEGACY_PATH_PATTERN = re.compile(rb"\./(?:save|user|medals)/[A-Za-z0-9_./-]+", re.IGNORECASE)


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
                matches = URL_PATTERN.findall(content) + LEGACY_PATH_PATTERN.findall(content)
                for match in matches:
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
