import std;
import language_wer from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let rns = [0, 1, 4, 15];
    for ri in 0..4 {
        let rn = rns[ri];
        for same in 0..2 {
            var rf: i64[>..] = [];
            var hp: i64[>..] = [];
            for i in 0..rn {
                rf.push(i + 1);
                hp.push(if same == 1 { i + 1 } else { 99 });
            }
            let res = language_wer::edit_rate(rf[..], hp[..]);
            let expected = rn >= 1 && rn <= 15;
            let post = if expected {
                res.rc == 0 && res.edits == (if same == 1 { 0 } else { rn })
            } else {
                res.rc == 1
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
