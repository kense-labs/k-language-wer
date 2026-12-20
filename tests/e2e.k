import std;
import math;
import language_wer from "..";

fn main() {
    let r = [1, 2, 3, 4];
    let h = [1, 9, 3];
    let res = language_wer::edit_rate(r[..], h[..]);
    assert(res.ok && res.edits == 2 && abs(res.wer - 0.5) < 1.0e-12);

    var empty: i64[>..] = [];
    let bad = language_wer::edit_rate(empty[..], h[..]);
    assert(!bad.ok && bad.rc == 1);
    assert(language_wer::wer_diagnostic(bad.rc) == "reference length must be 1..15 and hypothesis length 0..15");
    print("E2E OK");
}
