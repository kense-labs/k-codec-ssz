namespace codec_ssz_core;

import std;

fn read_le_u32(buf: const u8[:], pos: i64) -> i64 {
    return (buf[pos] as i64)
        | ((buf[pos + 1] as i64) << 8)
        | ((buf[pos + 2] as i64) << 16)
        | ((buf[pos + 3] as i64) << 24);
}
