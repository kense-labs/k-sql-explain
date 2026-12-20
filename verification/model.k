import std;
import sql_explain from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for op_i in 0..3 {
        for s_i in 0..3 {
            for t_i in 0..3 {
                for r_i in 0..2 {
                    var q = str("");
                    if op_i == 0 { q.append("SeqScan|cost="); }
                    else if op_i == 1 { q.append("IndexScan|cost="); }
                    else { q.append("BadOp|cost="); }
                    q.push((48 + s_i) as! u8);
                    q.append("..");
                    q.push((48 + t_i) as! u8);
                    q.append("|rows=");
                    q.push((48 + r_i) as! u8);

                    let exp = op_i <= 1 && t_i >= s_i && r_i >= 1;
                    let res = sql_explain::parse_plan(q[..]);
                    let post = if exp {
                        res.rc == 0 && res.startup_cost == s_i && res.total_cost == t_i && res.rows == r_i && res.is_seq_scan == (op_i == 0)
                    } else {
                        res.rc > 0 && res.rows == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
