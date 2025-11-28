# Julia Daemon Runner - 故障排除指南

本文档提供了Julia守护进程运行器常见问题的解决方案和调试技巧。

## 常见问题

### 1. 守护进程无法启动

**症状**: 运行 `julia scripts/julia_daemon.jl` 后立即退出或报错

**可能原因和解决方案**:

#### 端口占用
```bash
# 检查是否有其他进程占用相关资源
julia -e "println(getpid())"
```

#### 权限问题
```bash
# 确保有写入当前目录的权限
ls -la .
touch test_write.txt
rm test_write.txt
```

#### Julia版本兼容性
```julia
# 检查Julia版本
versioninfo()

# 检查必需包
using Pkg
Pkg.status(["Dates"])
```

### 2. 守护进程启动但无法检测到任务文件

**症状**: 创建 `run.jl` 文件后守护进程无响应

**解决方案**:

#### 检查文件系统监控
```julia
# 在守护进程中添加调试输出
println("📋 当前目录: ", pwd())
println("📋 run.jl是否存在: ", isfile("run.jl"))
println("📋 目录内容: ", readdir())
```

#### 检查文件权限
```bash
# 检查文件是否可读
ls -la run.jl

# 重新创建测试文件
echo "println(\"测试\")" > run.jl
```

#### 调整监控间隔
修改 `scripts/julia_daemon.jl` 中的sleep时间：
```julia
sleep(0.1)  # 从0.5秒减少到0.1秒
```

### 3. 任务执行失败但无错误信息

**症状**: 任务文件被处理但没有输出，也没有error.flag文件

**解决方案**:

#### 启用详细日志
修改守护进程，添加更多调试输出：
```julia
println("🔍 开始执行任务，文件大小: ", filesize("run.jl"))
println("🔍 任务内容预览:")
try
    content = read("run.jl", String)
    println("📄 前100字符: ", content[1:min(100, length(content))])
catch e
    println("无法读取任务文件: ", e)
end
```

#### 检查Julia包依赖
在 `run.jl` 中添加包检查：
```julia
try
    using ITensors
    println("✅ ITensors加载成功")
catch e
    println("❌ ITensors加载失败: ", e)
    using Pkg
    Pkg.add("ITensors")
end
```

### 4. 内存泄漏或性能问题

**症状**: 守护进程运行时间越长，内存占用越高

**解决方案**:

#### 添加内存监控
```julia
# 在守护进程中添加内存监控
using Base.gc

function check_memory()
    gc_num()
    println("📊 GC统计: ", Base.gc_num())
end

# 定期检查
if time() - last_check > 60  # 每分钟检查一次
    check_memory()
end
```

#### 强制垃圾回收
在任务执行完成后：
```julia
# 任务完成后清理
GC.gc()
println("🧹 已执行垃圾回收")
```

### 5. 包状态不一致

**症状**: 不同任务间包状态发生冲突

**解决方案**:

#### 隔离包环境
使用项目环境：
```julia
# 在守护进程启动时激活项目
using Pkg
Pkg.activate(".")

# 或者使用特定环境
Pkg.activate("julia_project")
```

#### 重置包状态
```julia
# 在每个任务开始前重置状态
function reset_package_state()
    # 清理全局变量
    for name in names(Main)
        if name != :Main && name != :Core && name != :Base
            eval(Main, :( $(name) = nothing ))
        end
    end
end
```

## 调试技巧

### 1. 使用日志文件

修改守护进程，将输出同时写入日志文件：
```julia
using Dates

log_file = open("daemon.log", "a")
function log_message(msg)
    timestamp = Dates.format(now(), "yyyy-mm-dd HH:MM:SS")
    log_entry = "[$timestamp] $msg"
    println(log_entry)
    println(log_file, log_entry)
    flush(log_file)
end
```

### 2. 异步执行监控

使用线程或异步任务监控执行状态：
```julia
using Base.Async

# 设置超时监控
function run_with_timeout(timeout_seconds=30)
    task = @async begin
        # 执行用户代码
        include("run.jl")
    end

    # 等待执行完成或超时
    try
        wait(task)
        return true
    catch e
        if isa(e, TimeoutError)
            println("⏰ 任务执行超时")
            return false
        else
            rethrow(e)
        end
    end
end
```

### 3. 交互式调试

为守护进程添加交互式调试模式：
```julia
# 添加调试模式参数
if length(ARGS) > 0 && ARGS[1] == "--debug"
    println("🐛 调试模式已启用")
    println("按Enter键继续执行任务...")
    readline()
end
```

## 性能优化

### 1. 预加载常用包

在守护进程启动时预加载常用包：
```julia
println("📦 预加载常用包...")
using LinearAlgebra
using Statistics
using Dates

# 尝试预加载ITensors（如果可用）
try
    using ITensors
    println("✅ ITensors预加载成功")
catch e
    println("⚠️  ITensors预加载失败: ", e)
end
```

### 2. 缓存机制

为频繁使用的计算结果添加缓存：
```julia
# 简单的内存缓存
const cache = Dict()

function cached_computation(key, compute_func)
    if haskey(cache, key)
        println("🎯 使用缓存结果: ", key)
        return cache[key]
    else
        result = compute_func()
        cache[key] = result
        println("💾 已缓存结果: ", key)
        return result
    end
end
```

### 3. 批量执行

支持批量执行多个任务：
```julia
function process_batch_tasks()
    # 查找所有 .task 文件
    task_files = glob("*.task")

    for file in task_files
        println("📋 处理批量任务: ", file)
        mv(file, "run.jl")

        # 等待执行完成
        while isfile("run.jl")
            sleep(0.5)
        end

        if isfile("error.flag")
            println("❌ 任务失败: ", file)
        else
            println("✅ 任务成功: ", file)
        end
    end
end
```

## 安全考虑

### 1. 代码执行安全

守护进程执行任意代码存在安全风险，建议：

#### 限制执行环境
```julia
# 创建受限的执行环境
function safe_include(file_path)
    # 检查文件大小
    if filesize(file_path) > 1000000  # 1MB限制
        error("文件过大，拒绝执行")
    end

    # 检查危险操作
    content = read(file_path, String)
    dangerous_patterns = ["rm(", "eval(", "using HTTP"]
    for pattern in dangerous_patterns
        if occursin(pattern, content)
            error("检测到危险操作: $pattern")
        end
    end

    include(file_path)
end
```

#### 用户权限控制
```julia
# 记录执行历史
function log_execution(code_content, result)
    log_entry = Dict(
        "timestamp" => string(now()),
        "code_preview" => code_content[1:min(200, length(code_content))],
        "result" => result
    )

    open("execution_history.log", "a") do f
        println(f, JSON.json(log_entry))
    end
end
```

### 2. 资源限制

```julia
# 设置执行时间限制
function timed_include(file_path, timeout_seconds=60)
    task = @async include(file_path)

    try
        wait(task, timeout_seconds)
        return fetch(task)
    catch e
        if isa(e, TimeoutError)
            println("⏰ 执行超时，终止任务")
            # 强制终止可能很困难，这里只是示例
            return nothing
        else
            rethrow(e)
        end
    end
end
```

## 系统集成

### 1. 系统服务配置

将守护进程配置为系统服务（Linux示例）：
```bash
# 创建systemd服务文件
sudo tee /etc/systemd/system/julia-daemon.service > /dev/null <<EOF
[Unit]
Description=Julia Daemon Runner
After=network.target

[Service]
Type=simple
User=juliauser
WorkingDirectory=/path/to/project
ExecStart=/usr/local/bin/julia scripts/julia_daemon.jl
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# 启用服务
sudo systemctl enable julia-daemon
sudo systemctl start julia-daemon
```

### 2. Docker容器化

```dockerfile
FROM julia:latest

WORKDIR /app
COPY . .

# 安装依赖
RUN julia -e 'using Pkg; Pkg.instantiate()'

# 启动守护进程
CMD ["julia", "scripts/julia_daemon.jl"]
```

## 监控和维护

### 1. 健康检查

```julia
# 添加健康检查端点
function health_check()
    status = Dict(
        "status" => "healthy",
        "pid" => getpid(),
        "uptime" => time() - start_time,
        "memory_usage" => Base.gc_bytes().live,
        "last_task" => last_task_time
    )

    open("health.json", "w") do f
        JSON.print(f, status)
    end
end
```

### 2. 自动恢复

```julia
# 自动恢复机制
function auto_recovery()
    if time() - last_heartbeat > 300  # 5分钟无响应
        println("🚨 检测到守护进程异常，尝试恢复...")
        # 重置状态
        for flag in ["running.lock", "completed.flag", "error.flag"]
            if isfile(flag)
                rm(flag)
            end
        end
        return true
    end
    return false
end
```

通过这些故障排除技巧和优化方案，可以显著提高Julia守护进程运行器的稳定性和性能。