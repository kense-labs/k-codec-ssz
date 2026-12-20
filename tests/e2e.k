import std;
import codec_ssz from "..";

fn main() {
    var lst = codec_ssz::SszList { .. };
    // 2 elements: off0=8, off1=10, total=13 -> lens=[2, 3]
    let good: u8[13] = [8, 0, 0, 0, 10, 0, 0, 0, 1, 2, 3, 4, 5];
    assert(codec_ssz::decode_list(good, lst) == 0 && lst.count == 2 && lst.lengths[0] == 2 && lst.lengths[1] == 3);

    // Non-monotonic offsets (off0=8, off1=7) rejected
    let bad: u8[10] = [8, 0, 0, 0, 7, 0, 0, 0, 1, 2];
    let rc_b = codec_ssz::decode_list(bad, lst);
    assert(rc_b == 2 && codec_ssz::ssz_diagnostic(rc_b) == "non_monotonic_offset");
    assert(lst.count == 2);
    print("E2E OK");
}
