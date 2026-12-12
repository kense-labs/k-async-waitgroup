# k-async-waitgroup

K0151 · 批量等待 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单协调者批量登记、封闭、按编号完成或取消，使用通道关闭唤醒多个异步等待者。wait_zero 返回唤醒信号，调用者通过 result 区分归零和取消。任务结束后释放，单组不复用，不负责停止外部任务或并发写入。

## 使用与验证

在消费项目运行 `k add kense-labs/k-async-waitgroup` 和 `k lock`，然后在源码中使用 `import async_waitgroup;`。

[实现](async_waitgroup.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两个已登记任务，四步中逐次选择完成任务一或二、取消或无效编号，枚举所有 256 条轨迹，用位集核对每步唯一性、计数、唤醒和最终释放。端到端另测三项任务、两个等待者超时、完成后拒绝取消与独立取消。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
