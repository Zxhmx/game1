import hashlib
import json
import os
import struct
import tempfile
import unittest
import zlib

from tools.swf_analysis import SwfError, analyze_file, parse_swf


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


if __name__ == "__main__":
    unittest.main()
