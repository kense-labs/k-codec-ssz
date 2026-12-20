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
}
