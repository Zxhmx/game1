import argparse
import collections
import hashlib
import json
import os
import re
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
