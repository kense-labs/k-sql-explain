namespace sql_explain_core;

import std;

fn parse_nonneg_int(s: const u8[:], pos: i64, end: i64) -> i64 {
    if pos >= end || pos < 0 || end > s.len { return -1; }
    var acc: i64 = 0;
    for i in pos..end {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        acc = acc * 10 + ((c - 48) as! i64);
    }
    return acc;
}

fn find_byte(s: const u8[:], from: i64, ch: u8) -> i64 {
    for i in from..s.len {
        if s[i] == ch { return i; }
    }
    return -1;
}
