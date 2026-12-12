# k-audio-pcm

K1541 · 采样缓冲 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

8–384 kHz 单或双声道有符号 16 位小端交织 PCM，归一化浮点读写、复制单声道和双声道平均混音。写入支持 -1 至 1，正端饱和到 32767。未执行重采样、设备播放或其他采样格式。

## 使用与验证

在消费项目运行 `k add kense-labs/k-audio-pcm` 和 `k lock`，然后在源码中使用 `import audio_pcm;`。

[实现](audio_pcm.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

独立固定样本向量的前缀长度 0–8，通道 0–3、目标容量 0–4、采样率 7999 与 8000。核对完整帧数、符号、未写区域和错误保留。端到端含静音、双频正弦、单声道往返和量化误差。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
