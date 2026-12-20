# k-async-waitgroup

K0151 · 批量等待 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单协调者批量登记、封闭、按编号完成或取消，使用通道关闭唤醒多个异步等待者。wait_zero 返回唤醒信号，调用者通过 result 区分归零和取消。任务结束后释放，单组不复用，不负责停止外部任务或并发写入。

## 架构与安装

公开接口与实现位于 [`async_waitgroup.k`](async_waitgroup.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_waitgroup;`：

```sh
k add kense-labs/k-async-waitgroup --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_waitgroup.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两个已登记任务，四步中逐次选择完成任务一或二、取消或无效编号，枚举所有 256 条轨迹，用位集核对每步唯一性、计数、唤醒和最终释放。端到端另测三项任务、两个等待者超时、完成后拒绝取消与独立取消。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
