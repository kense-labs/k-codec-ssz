# 确定性序列化接口草案

建议导入名为 `codec_ssz`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_list(buf: const u8[:], out: SszList&) -> i64
encode_list_offsets(lengths: const i64[:], out: u8[>..]&) -> bool
list_element_slice(buf: const u8[:], lst: const SszList&, idx: i64) -> const u8[:]
encode_u32(val: u32, out: u8[>..]&)
decode_u32(buf: const u8[:], offset: i64, out: u32&) -> i64
encode_u64(val: u64, out: u8[>..]&)
decode_u64(buf: const u8[:], offset: i64, out: u64&) -> i64
ssz_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为确定性序列化构造最小有效模式与二进制片段，调用 decode_list。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
