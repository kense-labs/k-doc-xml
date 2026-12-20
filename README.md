# k-doc-xml

K0242 · 流式标签解析 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

无属性的 ASCII 标签子集，流式返回打开、自闭合、关闭和原文文本区间。深度 32，不展开实体或处理 DTD。

## 架构与安装

公开接口与实现位于 [`doc_xml.k`](doc_xml.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_xml;`：

```sh
k add kense-labs/k-doc-xml --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_xml.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：8 个开始和结束标签名的所有组合，错配不消费。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
