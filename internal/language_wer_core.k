namespace language_wer_core;

import std;

inline fn min3(a: i64, b: i64, c: i64) -> i64 {
    let m = if a < b { a } else { b };
    return if m < c { m } else { c };
}
