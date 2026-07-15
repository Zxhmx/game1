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
