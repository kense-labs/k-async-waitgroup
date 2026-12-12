# 批量等待接口草案

建议导入名为 `async_waitgroup`。以下为讨论用伪签名，未承诺 K ABI。

```text
wait_zero(input, options) -> Result
waitgroup_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 任务与调度事件，首个夹具使用「为批量等待构造最小有效任务与调度事件，调用 wait_zero。对照组覆盖一个已完成任务和两个等待任务」 |
| 成功 | 返回完成或取消结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。取消竞争后不得重复通知 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
