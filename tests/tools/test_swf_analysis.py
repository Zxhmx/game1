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
