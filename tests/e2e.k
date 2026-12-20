import std;
import sql_explain from "..";

fn main() {
    let n = sql_explain::parse_plan("SeqScan|cost=10..250|rows=42");
    assert(n.ok && n.rc == 0 && n.is_seq_scan && n.startup_cost == 10 && n.total_cost == 250 && n.rows == 42);

    let bad = sql_explain::parse_plan("IndexScan|cost=50..20|rows=5");
    assert(!bad.ok && bad.rc == 2);
    assert(sql_explain::explain_diagnostic(bad.rc) == "total cost less than startup cost");

    let j = sql_explain::parse_plan("HashJoin|cost=5..5|rows=1");
    assert(j.ok && !j.is_seq_scan && j.total_cost == 5);
    // diagnostic coverage
    assert(sql_explain::explain_diagnostic(0) == "ok");
    assert(sql_explain::explain_diagnostic(1) == "malformed EXPLAIN syntax");
    assert(sql_explain::explain_diagnostic(2) == "total cost less than startup cost");
    assert(sql_explain::explain_diagnostic(99) == "estimated rows must be positive");
    assert(sql_explain::explain_diagnostic(-1) == "estimated rows must be positive");
    // edge coverage
    assert(!sql_explain::parse_plan("nopipe").ok);
    assert(!sql_explain::parse_plan("Unknown|cost=1..2|rows=1").ok);
    assert(!sql_explain::parse_plan("SeqScan|xxxx=1..2|rows=1").ok);
    assert(!sql_explain::parse_plan("SeqScan|cost=100|rows=1").ok);
    assert(!sql_explain::parse_plan("SeqScan|cost=a..2|rows=1").ok);
    assert(!sql_explain::parse_plan("SeqScan|cost=1..2|xxxx=1").ok);
    let e_row = sql_explain::parse_plan("SeqScan|cost=1..2|rows=0");
    assert(!e_row.ok && e_row.rc == 3);
    print("E2E OK");
}
