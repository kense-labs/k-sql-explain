namespace sql_explain;

import std;
import .internal.sql_explain_core;

struct PlanNode {
    ok:           bool = false,
    rc:           i64  = 0,
    is_seq_scan:  bool = false,
    startup_cost: i64  = 0,
    total_cost:   i64  = 0,
    rows:         i64  = 0,
}

inline fn explain_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed EXPLAIN syntax"; }
    if rc == 2 { return "total cost less than startup cost"; }
    return "estimated rows must be positive";
}

// Format: "<OP>|cost=<startup>..<total>|rows=<n>"
inline fn parse_plan(line: const u8[:]) -> PlanNode {
    let p1 = sql_explain_core::find_byte(line, 0, 124);
    if p1 <= 0 { return PlanNode { ok: false, rc: 1, .. }; }
    let p2 = sql_explain_core::find_byte(line, p1 + 1, 124);
    if p2 <= p1 + 6 { return PlanNode { ok: false, rc: 1, .. }; }

    let op = sql_explain_core::_k_sub(line[..], 0, p1);
    let is_seq = op == "SeqScan";
    let is_idx = op == "IndexScan";
    let is_join = op == "HashJoin";
    if !is_seq && !is_idx && !is_join {
        return PlanNode { ok: false, rc: 1, .. };
    }
    // expect "cost=" after p1
    if p1 + 6 >= p2 || sql_explain_core::_k_sub(line[..], p1 + 1, p1 + 6) != "cost=" {
        return PlanNode { ok: false, rc: 1, .. };
    }
    let dot = sql_explain_core::find_byte(line, p1 + 6, 46);
    if dot <= p1 + 6 || dot + 2 >= p2 || line[dot + 1] != 46 {
        return PlanNode { ok: false, rc: 1, .. };
    }
    let startup_cost = sql_explain_core::parse_nonneg_int(line, p1 + 6, dot);
    let total_cost = sql_explain_core::parse_nonneg_int(line, dot + 2, p2);
    if startup_cost < 0 || total_cost < 0 {
        return PlanNode { ok: false, rc: 1, .. };
    }
    if total_cost < startup_cost {
        return PlanNode { ok: false, rc: 2, .. };
    }
    if p2 + 6 >= line.len || sql_explain_core::_k_sub(line[..], p2 + 1, p2 + 6) != "rows=" {
        return PlanNode { ok: false, rc: 1, .. };
    }
    let rows = sql_explain_core::parse_nonneg_int(line, p2 + 6, line.len);
    if rows <= 0 {
        return PlanNode { ok: false, rc: 3, .. };
    }
    return PlanNode {
        ok:           true,
        rc:           0,
        is_seq_scan:  is_seq,
        startup_cost: startup_cost,
        total_cost:   total_cost,
        rows:         rows,
    };
}
