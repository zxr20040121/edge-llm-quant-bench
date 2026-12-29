# Edge-LLM-Quant-Bench

基于 **llama.cpp + Qwen2.5-3B-Instruct** 的边缘 CPU 量化与推理优化实验。

项目围绕三个问题展开：

1. 权重量化后，模型体积与 decode 速度之间是什么关系？
2. KV Cache 量化在 CPU 上是否真的能提升性能？
3. 自定义混合精度能否在体积、速度和任务质量之间取得更好平衡？

## 核心结论

- 三档量化模型在修订后的数值推理题上 **正确率均为 2/3，没有稳定差异**，说明手动混合精度未带来可验证的任务质量收益。
- decode 速度随模型体积增大而下降：`Q4_0 11.43 > Q4_K_M 11.23 > custom 10.53 t/s`，再次符合带宽受限特征。
- 自定义混合精度取得最低 PPL，但差异远小于标准差，说明 **PPL 的轻微下降并不必然转化为任务质量提升**。
- CPU 上 KV Cache 量化的收益会被反量化开销抵消，长上下文场景尤其明显。
- 小模型在数值推理任务上对提示格式和采样种子敏感，评测需要控制上下文、评分标准并重复采样。

## Phase 3 结果

| 模型           | 体积（MiB） | BPW    | 速度均值（t/s） | PPL（短文本）     | 数值推理正确数 |
| ------------ | -------:| ------:| ---------:| ------------:| -------:|
| `cmp_q4_0`   | 1732.72 | 4.7101 | 11.43     | 19.74 ± 5.76 | 2/3     |
| `cmp_q4km`   | 1834.82 | 4.9876 | 11.23     | 19.41 ± 5.58 | 2/3     |
| `cmp_custom` | 1936.91 | 5.2652 | 10.53     | 18.77 ± 5.43 | 2/3     |

> 速度均值来自 3 个 seed 各一次测量；PPL 使用 228-token 短评测集，标准差较大，仅作趋势参考。综合体积与速度，标准 Q4_K_M 与 Q4_0 各有优势，自定义混合精度在无任务收益的前提下不具性价比。

## 实验环境

请按实际环境补充：

- 操作系统：Windows 11 家庭中文版
- llama.cpp 版本：b13738
- 模型：Qwen2.5-3B-Instruct GGUF（F16 作为量化源）
- CPU：AMD Ryzen 7 8745HS
- 内存：16GB DDR5 (5600MHz)
- 推理线程数：8

## 复现步骤

本仓库只包含脚本、评测集和结果，**不包含 GGUF 模型与可执行文件**。

1. 准备 llama.cpp b13738 工具与 Qwen2.5-3B-Instruct F16 GGUF。
2. 将本仓库的 `scripts/` 放入或指向 llama.cpp 工作目录。
3. 将你的 `eval.txt` 复制到 `eval/eval.txt`。
4. 执行：

```powershell
.\scripts\quantize.ps1
.\scripts\run_eval.ps1
.\scripts\run_ppl.ps1
.\scripts\run_multiseed.ps1
```

脚本支持参数覆盖，例如：

```powershell
.\scripts\run_eval.ps1 -Cli "D:\llama.cpp\llama-cli.exe" -ModelDir "D:\models"
```

## 目录结构

```text
edge-llm-quant-bench/
├── README.md
├── REPORT.md
├── .gitignore
├── eval/
│   └── README.md
├── scripts/
│   ├── quantize.ps1
│   ├── run_eval.ps1
│   ├── run_ppl.ps1
│   └── run_multiseed.ps1
└── results/
    ├── phase1_baseline.csv
    ├── phase2_kv_cache.csv
    ├── phase3_comparison.csv
    └── multi_seed.csv
```

## 局限性

- 仅测试一个 3B 模型和一台 CPU 平台。
- 短文本 PPL 误差较大，不能替代任务级评估。
- 数值推理题样本量小，结论需要更多任务验证。
- 自定义混合精度仅覆盖 `attn_v` 与 `ffn_down`，尚未使用 imatrix 做自动敏感度分析。

## 模型与许可证

本项目不重新分发模型权重。Qwen2.5-3B-Instruct 的模型权重、许可证和使用限制请以官方发布页面为准。
