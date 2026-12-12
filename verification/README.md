# 有限域契约验证

- 实现提交 `da6202689041f10a06ae20b01aa2255521338d03`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为8–384 kHz 单或双声道有符号 16 位小端交织 PCM，归一化浮点读写、复制单声道和双声道平均混音。写入支持 -1 至 1，正端饱和到 32767。未执行重采样、设备播放或其他采样格式。
- [独立判据及枚举](model.k) 生成 360 个观察值，期望为真的有 24 个，为假的有 336 个。
- 输入边界为独立固定样本向量的前缀长度 0–8，通道 0–3、目标容量 0–4、采样率 7999 与 8000。核对完整帧数、符号、未写区域和错误保留。端到端含静音、双频正弦、单声道往返和量化误差。
- 契约文件 SHA-256 为 `d80551f103ca4e5de6e00f4bc6c50c7f391de9b7afc0e2b566d589690842822d`。

## 结果

```text
states: 719 generated, 360 distinct, 0 left on queue, depth 2
actions (times enabled): Done=359 Evaluate=359
VERDICT: PASS
states: 721 generated, 361 distinct, 0 left on queue, depth 2
actions (times enabled): Done=360 Evaluate=360
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `count > dst.len / dest_channels` 改为 `count >= dst.len / dest_channels` 后，第 11 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
