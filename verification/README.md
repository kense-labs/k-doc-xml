# 有限域契约验证

- 实现提交 `02d20efa09f5487114707f430e3cdbe1819585cd`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为无属性的 ASCII 标签子集，流式返回打开、自闭合、关闭和原文文本区间。深度 32，不展开实体或处理 DTD。
- [独立判据及枚举](model.k) 生成 65 个观察值，期望为真的有 9 个，为假的有 56 个。
- 输入边界为8 个开始和结束标签名的所有组合，错配不消费。
- 契约文件 SHA-256 为 `826f32260c51263f29566e3e5a40b7bca9356d0d25f1f3b112f9b32303a44dea`。

## 结果

```text
states: 129 generated, 65 distinct, 0 left on queue, depth 2
actions (times enabled): Done=64 Evaluate=64
VERDICT: PASS
states: 131 generated, 66 distinct, 0 left on queue, depth 2
actions (times enabled): Done=65 Evaluate=65
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if close { if c.depth == 0 || c.names[c.depth - 1][..] != name { return false; } c.depth -= 1; }` 改为 `    if close { if c.depth == 0 || c.names[c.depth - 1][..] == name { return false; } c.depth -= 1; }` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
