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
    if buf.len == 0 {
        out = SszList { .. };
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
    var next = SszList { .. };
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

inline fn encode_u32(val: u32, out: u8[>..]&) {
    out.push((val & 0xff) as u8);
    out.push(((val >> 8) & 0xff) as u8);
    out.push(((val >> 16) & 0xff) as u8);
    out.push(((val >> 24) & 0xff) as u8);
}

inline fn decode_u32(buf: const u8[:], offset: i64, out: u32&) -> i64 {
    out = 0;
    if offset < 0 || offset + 4 > buf.len {
        return 3;
    }
    out = buf[offset]
        | ((buf[offset + 1] as u32) << 8)
        | ((buf[offset + 2] as u32) << 16)
        | ((buf[offset + 3] as u32) << 24);
    return 0;
}

inline fn encode_u64(val: u64, out: u8[>..]&) {
    out.push((val & 0xff) as u8);
    out.push(((val >> 8) & 0xff) as u8);
    out.push(((val >> 16) & 0xff) as u8);
    out.push(((val >> 24) & 0xff) as u8);
    out.push(((val >> 32) & 0xff) as u8);
    out.push(((val >> 40) & 0xff) as u8);
    out.push(((val >> 48) & 0xff) as u8);
    out.push(((val >> 56) & 0xff) as u8);
}

inline fn decode_u64(buf: const u8[:], offset: i64, out: u64&) -> i64 {
    out = 0;
    if offset < 0 || offset + 8 > buf.len {
        return 3;
    }
    out = buf[offset]
        | ((buf[offset + 1] as u64) << 8)
        | ((buf[offset + 2] as u64) << 16)
        | ((buf[offset + 3] as u64) << 24)
        | ((buf[offset + 4] as u64) << 32)
        | ((buf[offset + 5] as u64) << 40)
        | ((buf[offset + 6] as u64) << 48)
        | ((buf[offset + 7] as u64) << 56);
    return 0;
}

inline fn encode_list_offsets(lengths: const i64[:], out: u8[>..]&) -> bool {
    if lengths.len > 16 {
        return false;
    }
    var off: i64 = lengths.len * 4;
    for i in lengths.len {
        if lengths[i] < 0 {
            return false;
        }
        encode_u32(off as u32, out);
        off += lengths[i];
    }
    return true;
}

inline fn list_element_slice(buf: const u8[:], lst: const SszList&, idx: i64) -> const u8[:] {
    if idx < 0 || idx >= lst.count {
        return buf[0..0];
    }
    let off = lst.offsets[idx];
    let len = lst.lengths[idx];
    if off < 0 || len < 0 || off + len > buf.len {
        return buf[0..0];
    }
    return buf[off..off + len];
}
