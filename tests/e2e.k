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
    print("E2E OK");
}
