# k-codec-ssz

K0274 · 确定性序列化 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SSZ 确定性变长列表偏移表解码器，校验首偏移对齐、偏移单调非递减与越界检查。

## 架构与安装

根门面 [`codec_ssz.k`](codec_ssz.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_ssz;`：

```sh
k add kense-labs/k-codec-ssz --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_ssz.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖 2 元素变长列表的合法偏移、首偏移错位、非单调偏移与越界偏移共 24 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
