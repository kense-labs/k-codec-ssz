import std;
import codec_ssz from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for off0 in 7..10 {
        for off1 in 7..15 {
            // total buffer length = 12
            var buf: u8[12] = [0; 12];
            buf[0] = off0 as! u8;
            buf[4] = off1 as! u8;
            let expected = off0 == 8 && off1 >= 8 && off1 <= 12;
            var lst = codec_ssz::SszList { .. };
            let rc = codec_ssz::decode_list(buf, lst);
            let actual = rc == 0;
            let post = if expected {
                lst.count == 2 && lst.lengths[0] == off1 - 8 && lst.lengths[1] == 12 - off1
            } else {
                lst.count == 0 && rc != 0
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
    var nbuf: u8[>..] = [];
    codec_ssz::encode_u32(0x12345678, nbuf);
    codec_ssz::encode_u64(0x0102030405060708, nbuf);
    var u32v: u32 = 0;
    var u64v: u64 = 0;
    let r1 = codec_ssz::decode_u32(nbuf[..], 0, u32v);
    let r2 = codec_ssz::decode_u64(nbuf[..], 4, u64v);
    law(idx, true, r1 == 0 && r2 == 0, u32v == 0x12345678 && u64v == 0x0102030405060708);
    idx += 1;
    var obuf: u8[>..] = [];
    let lens: i64[2] = [2, 3];
    let ok = codec_ssz::encode_list_offsets(lens, obuf);
    for i in 5 { obuf.push((i + 1) as u8); }
    var l2 = codec_ssz::SszList { .. };
    let r3 = codec_ssz::decode_list(obuf[..], l2);
    let s1 = codec_ssz::list_element_slice(obuf[..], l2, 1);
    law(idx, true, ok && r3 == 0, l2.count == 2 && s1.len == 3 && s1[0] == 3);
}
