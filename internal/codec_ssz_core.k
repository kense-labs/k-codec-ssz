namespace codec_ssz_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn read_le_u32(buf: const u8[:], pos: i64) -> i64 {
    return _k_at(buf[..], pos)
        | ((_k_at(buf[..], pos + 1) as i64) << 8)
        | ((_k_at(buf[..], pos + 2) as i64) << 16)
        | ((_k_at(buf[..], pos + 3) as i64) << 24);
}
