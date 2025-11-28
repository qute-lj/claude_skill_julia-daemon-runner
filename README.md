# Julia Daemon Runner Skill

一个用于后台Julia代码执行的技能，提供持续运行的Julia守护进程来执行各种计算任务。

## 🚀 快速开始

### 1. 初始化守护进程
```bash
julia scripts/init_daemon.jl
julia scripts/julia_daemon.jl
```

### 2. 执行Julia代码
将代码写入 `run.jl` 文件，守护进程会自动执行并清理。

### 3. 监控状态
- `running.lock`: 任务执行中
- `completed.flag`: 任务完成
- `error.flag`: 任务失败

## 📁 技能结构

```
julia-daemon-runner/
├── SKILL.md                    # 技能说明文档
├── README.md                   # 项目介绍
├── scripts/                    # 执行脚本
│   ├── julia_daemon.jl        # 主要守护进程
│   └── init_daemon.jl         # 初始化脚本
├── references/                 # 参考文档
│   ├── usage_examples.md      # 使用示例
│   └── troubleshooting.md     # 故障排除
└── assets/                     # 资源文件
    └── templates/             # 代码模板
        ├── itensor_basic.jl   # ITensor基础操作
        └── data_analysis.jl   # 数据分析模板
```

## ✨ 特性

- **持久化执行**: Julia进程持续运行，避免重复启动开销
- **包状态保持**: 已加载的包在任务间保持状态
- **错误处理**: 完善的错误捕获和报告机制
- **状态监控**: 实时任务执行状态反馈
- **自动清理**: 任务完成后自动清理临时文件
- **模板支持**: 预置常用操作模板

## 🎯 适用场景

- ITensor量子计算
- 数据分析和处理
- 机器学习模型训练
- 科学计算
- 数值优化
- 批量处理任务

## 📖 使用示例

详细的使用示例请参考 `references/usage_examples.md`

## 🔧 故障排除

常见问题和解决方案请参考 `references/troubleshooting.md`

## 📄 许可证

本技能基于现有的后台Julia执行系统开发，遵循MIT许可证。