# k-sql-explain

K0616 · 查询计划解析 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SQL EXPLAIN 查询计划解析器，解析算子类型、startup..total 代价与估计行数，拒绝 total < startup 或非正行数。

## 架构与安装

根门面 [`sql_explain.k`](sql_explain.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import sql_explain;`：

```sh
k add kense-labs/k-sql-explain --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](sql_explain.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：算子类型 0..3、startup 0..3、total 0..3 与估计行数 0..2 共 64 组计划节点。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
