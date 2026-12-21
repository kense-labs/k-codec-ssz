namespace codec_ssz;

import std;
import .internal.codec_ssz_core;

struct SszList {
    count:   i64     = 0,
    offsets: i64[16] = [0; 16],
    lengths: i64[16] = [0; 16],
}

inline fn ssz_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_first_offset"; }
    if rc == 2 { return "non_monotonic_offset"; }
    return "offset_out_of_bounds";
}

inline fn decode_list(buf: const u8[:], out: SszList&) -> i64 {
    var next = SszList { .. };
    if buf.len == 0 {
        out = next;
        return 0;
    }
    if buf.len < 4 {
        return 1;
    }
    let first_off = codec_ssz_core::read_le_u32(buf, 0);
    if first_off < 4 || (first_off & 3) != 0 || first_off > buf.len {
        return 1;
    }
    let count = first_off >> 2;
    if count > 16 {
        return 3;
    }
    var prev = first_off;
    for i in count {
        let off = codec_ssz_core::read_le_u32(buf, i * 4);
        if off < prev {
            return 2;
        }
        if off > buf.len {
            return 3;
        }
        next.offsets[i] = off;
        if i > 0 {
            next.lengths[i - 1] = off - prev;
        }
        prev = off;
    }
    next.lengths[count - 1] = buf.len - prev;
    next.count = count;
    out = next;
    return 0;
}
