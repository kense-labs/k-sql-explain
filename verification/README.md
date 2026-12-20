# 有限域契约验证

- 实现提交 `fe72c06bef89f13785cf50b251e4cc8248ddc46c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为SQL EXPLAIN 查询计划解析器，解析算子类型、startup..total 代价与估计行数，拒绝 total < startup 或非正行数。
- [独立判据及枚举](model.k) 生成 54 个观察值，期望为真的有 12 个，为假的有 42 个。
- 输入边界为算子类型 0..3、startup 0..3、total 0..3 与估计行数 0..2 共 64 组计划节点。
- 契约文件 SHA-256 为 `5c8d5cfe99a0c32fcc83b6a5cde097ff9d9d099e327ebeecc10782c65f2616d3`。

## 结果

```text
states: 107 generated, 54 distinct, 0 left on queue, depth 2
actions (times enabled): Done=53 Evaluate=53
VERDICT: PASS
states: 109 generated, 55 distinct, 0 left on queue, depth 2
actions (times enabled): Done=54 Evaluate=54
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if total_cost < startup_cost {` 改为 `    if total_cost <= startup_cost {` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
