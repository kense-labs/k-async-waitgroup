# 有限域契约验证

- 实现提交 `479777ba761bb7a0a3a02e53141d99c2675df6f4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单协调者批量登记、封闭、按编号完成或取消，使用通道关闭唤醒多个异步等待者。wait_zero 返回唤醒信号，调用者通过 result 区分归零和取消。任务结束后释放，单组不复用，不负责停止外部任务或并发写入。
- [独立判据及枚举](model.k) 生成 257 个观察值，期望为真的有 32 个，为假的有 225 个。
- 输入边界为两个已登记任务，四步中逐次选择完成任务一或二、取消或无效编号，枚举所有 256 条轨迹，用位集核对每步唯一性、计数、唤醒和最终释放。端到端另测三项任务、两个等待者超时、完成后拒绝取消与独立取消。
- 契约文件 SHA-256 为 `9ed9b3031a23681a84b6ab0758b6eade794aaf06c838261831f91f4695f6704d`。

## 结果

```text
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
states: 515 generated, 258 distinct, 0 left on queue, depth 2
actions (times enabled): Done=257 Evaluate=257
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if g.id == 0 || g.cancelled || id < 0 || id >= g.count { return 1; }` 改为 `    if g.id == 0 || g.cancelled || id < 0 || id + 1 >= g.count { return 1; }` 后，第 1 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
