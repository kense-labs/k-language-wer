namespace language_wer;

import std;
import .internal.language_wer_core;

struct WerResult {
    ok:    bool = false,
    rc:    i64  = 0,
    edits: i64  = 0,
    wer:   f64  = 0.0,
}

inline fn wer_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "reference length must be 1..15 and hypothesis length 0..15";
}

inline fn edit_rate(ref_toks: const i64[:], hyp_toks: const i64[:]) -> WerResult {
    let r_len = ref_toks.len;
    let h_len = hyp_toks.len;
    if r_len < 1 || r_len > 15 || h_len > 15 {
        return WerResult { ok: false, rc: 1, .. };
    }
    var dp: i64[256] = [0; 256];
    for i in 0..(r_len + 1) { dp[(i << 4) & 255] = i; }
    for j in 0..(h_len + 1) { dp[j & 255] = j; }
    for i in 1..(r_len + 1) {
        let r0 = (i - 1) << 4;
        let r1 = i << 4;
        let rt = ref_toks[i - 1];
        for j in 1..(h_len + 1) {
            let cost: i64 = if rt == hyp_toks[j - 1] { 0 } else { 1 };
            dp[(r1 + j) & 255] = language_wer_core::min3(
                dp[(r0 + j) & 255] + 1,
                dp[(r1 + j - 1) & 255] + 1,
                dp[(r0 + j - 1) & 255] + cost,
            );
        }
    }
    let edits = dp[((r_len << 4) + h_len) & 255];
    return WerResult { ok: true, rc: 0, edits: edits, wer: (edits * 1.0) / (r_len * 1.0) };
}
