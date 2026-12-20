# k-audio-pcm

K1541 · 采样缓冲 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

8–384 kHz 单或双声道有符号 16 位小端交织 PCM，归一化浮点读写、复制单声道和双声道平均混音。写入支持 -1 至 1，正端饱和到 32767。未执行重采样、设备播放或其他采样格式。

## 架构与安装

公开接口与实现位于 [`audio_pcm.k`](audio_pcm.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import audio_pcm;`：

```sh
k add kense-labs/k-audio-pcm --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](audio_pcm.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：独立固定样本向量的前缀长度 0–8，通道 0–3、目标容量 0–4、采样率 7999 与 8000。核对完整帧数、符号、未写区域和错误保留。端到端含静音、双频正弦、单声道往返和量化误差。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
