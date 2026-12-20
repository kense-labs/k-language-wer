namespace language_wer;

import std;
import .internal.language_wer_core;

struct WerResult {
    ok:    bool = false,
    rc:    i64  = 0,
    edits: i64  = 0,
    wer:   f64  = 0.0,
}

fn wer_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "reference length must be 1..15 and hypothesis length 0..15";
}

fn edit_rate(ref_toks: const i64[:], hyp_toks: const i64[:]) -> WerResult {
    let r_len = ref_toks.len;
    let h_len = hyp_toks.len;
    if r_len < 1 || r_len > 15 || h_len > 15 {
        return WerResult { ok: false, rc: 1, .. };
    }
    var dp: i64[256] = [0; 256];
    let cols = h_len + 1;
    for i in 0..(r_len + 1) { dp[i * cols] = i; }
    for j in 0..(h_len + 1) { dp[j] = j; }
    for i in 1..(r_len + 1) {
        for j in 1..(h_len + 1) {
            let cost: i64 = if ref_toks[i - 1] == hyp_toks[j - 1] { 0 } else { 1 };
            dp[i * cols + j] = language_wer_core::min3(
                dp[(i - 1) * cols + j] + 1,
                dp[i * cols + (j - 1)] + 1,
                dp[(i - 1) * cols + (j - 1)] + cost,
            );
        }
    }
    let edits = dp[r_len * cols + h_len];
    return WerResult { ok: true, rc: 0, edits: edits, wer: (edits * 1.0) / (r_len * 1.0) };
}
