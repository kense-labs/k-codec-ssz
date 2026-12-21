import std;
import codec_ssz from "..";

fn main() {
    var lst = codec_ssz::SszList { .. };
    // 2 elements: off0=8, off1=10, total=13 -> lens=[2, 3]
    let good: u8[13] = [8, 0, 0, 0, 10, 0, 0, 0, 1, 2, 3, 4, 5];
    assert(codec_ssz::decode_list(good, lst) == 0 && lst.count == 2 && lst.lengths[0] == 2 && lst.lengths[1] == 3);
    let s0 = codec_ssz::list_element_slice(good, lst, 0);
    let s1 = codec_ssz::list_element_slice(good, lst, 1);
    assert(s0.len == 2 && s0[0] == 1 && s0[1] == 2);
    assert(s1.len == 3 && s1[0] == 3 && s1[2] == 5);

    // Non-monotonic offsets (off0=8, off1=7) rejected
    let bad: u8[10] = [8, 0, 0, 0, 7, 0, 0, 0, 1, 2];
    let rc_b = codec_ssz::decode_list(bad, lst);
    assert(rc_b == 2 && codec_ssz::ssz_diagnostic(rc_b) == "non_monotonic_offset");
    assert(lst.count == 2);

    // Empty list, short buf, bad first offset, >16 count, out-of-bounds offset & diagnostic
    var l2 = codec_ssz::SszList { .. };
    let empty: u8[0] = [];
    assert(codec_ssz::decode_list(empty, l2) == 0 && l2.count == 0);
    let tiny: u8[2] = [1, 2];
    assert(codec_ssz::decode_list(tiny, l2) == 1);
    let bad_first: u8[4] = [2, 0, 0, 0];
    assert(codec_ssz::decode_list(bad_first, l2) == 1);
    var big: u8[>..] = [];
    big.push(68);
    for i in 67 { big.push(0); }
    assert(codec_ssz::decode_list(big[..], l2) == 3);
    let oob: u8[8] = [8, 0, 0, 0, 99, 0, 0, 0];
    assert(codec_ssz::decode_list(oob, l2) == 3);
    assert(codec_ssz::ssz_diagnostic(3) == "offset_out_of_bounds");

    // New APIs: encode_u32/decode_u32, encode_u64/decode_u64, encode_list_offsets
    var nbuf: u8[>..] = [];
    codec_ssz::encode_u32(0x12345678, nbuf);
    codec_ssz::encode_u64(0x0102030405060708, nbuf);
    var u32v: u32 = 0;
    var u64v: u64 = 0;
    assert(codec_ssz::decode_u32(nbuf[..], 0, u32v) == 0 && u32v == 0x12345678);
    assert(codec_ssz::decode_u64(nbuf[..], 4, u64v) == 0 && u64v == 0x0102030405060708);
    var obuf: u8[>..] = [];
    let lens: i64[2] = [2, 3];
    assert(codec_ssz::encode_list_offsets(lens, obuf));
    for i in 5 { obuf.push((i + 1) as u8); }
    assert(codec_ssz::decode_list(obuf[..], l2) == 0 && l2.count == 2 && l2.lengths[0] == 2 && l2.lengths[1] == 3);
    print("E2E OK");
}
