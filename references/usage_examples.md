# Julia Daemon Runner - 使用示例

本文档提供了Julia守护进程运行器的各种使用示例和常见模式。

## 基本使用流程

### 1. 启动守护进程
```bash
julia scripts/init_daemon.jl  # 初始化
julia scripts/julia_daemon.jl  # 启动守护进程
```

### 2. 执行Julia代码
创建 `run.jl` 文件，守护进程会自动执行并清理。

## 示例1: ITensor量子计算

```julia
# run.jl - ITensor量子态操作
using ITensors
using LinearAlgebra

println("🔬 ITensor量子计算示例")

# 创建量子位
sites = siteinds("Qubit", 2)
println("量子位点: ", sites)

# 创建Bell态 |00⟩ + |11⟩ / √2
bell_state = MPS(sites, "00")
# 应用Hadamard门到第一个量子位
H = hadamard(sites[1])
bell_state[1] = H * bell_state[1]
# 应用CNOT门
bell_state = apply(bell_state, CNOT(sites[1], sites[2]))

println("Bell态创建完成")
println("归一化检查: ", norm(bell_state))
```

## 示例2: 数据处理和分析

```julia
# run.jl - 数据处理示例
using DataFrames
using CSV
using Statistics

println("📊 数据处理示例")

# 生成示例数据
data = DataFrame(
    x = 1:100,
    y = randn(100) .+ 0.1 .* (1:100),
    category = rand(["A", "B", "C"], 100)
)

# 数据分析
result = combine(groupby(data, :category),
    :y => mean => :mean_y,
    :y => std => :std_y,
    nrow => :count)

println("数据分析结果:")
println(result)

# 保存结果
CSV.write("analysis_result.csv", result)
println("结果已保存到 analysis_result.csv")
```

## 示例3: 数值计算和优化

```julia
# run.jl - 数值优化示例
using Optim
using LinearAlgebra

println("🔢 数值优化示例")

# 定义目标函数
rosenbrock(x) = (1.0 - x[1])^2 + 100.0 * (x[2] - x[1]^2)^2

# 初始点
x0 = [0.0, 0.0]

# 优化
result = optimize(rosenbrock, x0, NelderMead())

println("优化结果:")
println("最优解: ", result.minimizer)
println("最优值: ", result.minimum)
println("迭代次数: ", result.iterations)

# 可视化（如果需要）
using Plots
x_range = -2:0.1:2
y_range = -2:0.1:2
contour(x_range, y_range, (x,y) -> rosenbrock([x,y]))
scatter!([result.minimizer[1]], [result.minimizer[2]], label="最优解")
savefig("optimization_result.png")
println("可视化已保存到 optimization_result.png")
```

## 示例4: 机器学习

```julia
# run.jl - 机器学习示例
using Flux
using Random

println("🤖 机器学习示例")

# 设置随机种子
Random.seed!(123)

# 创建简单神经网络
model = Chain(
    Dense(2, 10, relu),
    Dense(10, 1, σ)
)

# 生成训练数据
X = rand(2, 100)
y = sum(X.^2, dims=1) .> 0.5

# 损失函数
loss(x, y) = Flux.binarycrossentropy(model(x), y)

# 训练
data = [(X, y)]
opt = Descent(0.01)
for epoch in 1:100
    Flux.train!(loss, Flux.params(model), data, opt)
    if epoch % 20 == 0
        println("Epoch $epoch: Loss = ", loss(X, y))
    end
end

println("训练完成!")

# 测试
test_X = rand(2, 20)
test_y = model(test_X) .> 0.5
println("预测完成，准确率需进一步评估")
```

## 示例5: 科学计算

```julia
# run.jl - 微分方程求解
using DifferentialEquations
using Plots

println("🔬 微分方程求解示例")

# 定义微分方程 dy/dt = -y
f(u, p, t) = -u

# 初始条件
u0 = [1.0]
tspan = (0.0, 5.0)

# 求解
prob = ODEProblem(f, u0, tspan)
sol = solve(prob, Tsit5(), reltol=1e-8, abstol=1e-8)

println("求解完成")
println("最终值: ", sol.u[end])

# 绘图
plot(sol, title="dy/dt = -y", label="y(t)")
savefig("ode_solution.png")
println("解的图像已保存到 ode_solution.png")
```

## 示例6: 文件操作和批处理

```julia
# run.jl - 文件批处理示例
using Glob

println("📁 文件批处理示例")

# 查找所有.jl文件
files = glob("*.jl")
println("当前目录的Julia文件:")
for f in files
    println("  - ", f)
end

# 计算代码行数（不包括这个run.jl文件）
total_lines = 0
for f in files
    if f != "run.jl"
        try
            lines = countlines(f)
            total_lines += lines
            println("$f: $lines 行")
        catch e
            println("无法读取 $f: $e")
        end
    end
end

println("总代码行数: ", total_lines)
```

## 示例7: 并行计算

```julia
# run.jl - 并行计算示例
using Distributed

println("⚡ 并行计算示例")

# 添加工作进程（如果还没有的话）
if nprocs() == 1
    addprocs(2)
    println("添加了2个工作进程")
end

@everywhere using LinearAlgebra

# 并行矩阵乘法
@everywhere function parallel_matrix_multiply(A, B)
    return A * B
end

# 创建大矩阵
n = 1000
A = randn(n, n)
B = randn(n, n)

# 并行计算
println("开始并行矩阵乘法...")
@time C = @sync @spawnat 2 parallel_matrix_multiply(A, B)

println("并行计算完成!")
println("结果矩阵大小: ", size(fetch(C)))
```

## 示例8: 网络请求和API调用

```julia
# run.jl - HTTP请求示例
using HTTP
using JSON

println("🌐 网络请求示例")

try
    # 示例：获取随机数据
    response = HTTP.get("https://httpbin.org/json")
    data = JSON.parse(String(response.body))

    println("API响应成功:")
    println("状态码: ", response.status)
    println("数据示例: ", data)

catch e
    println("网络请求失败: ", e)
    println("使用模拟数据...")

    # 模拟数据
    mock_data = Dict(
        "slideshow" => Dict(
            "author" => "Julia Daemon",
            "date" => string(now()),
            "slides" => [
                Dict("title" => "示例1", "type" => "all"),
                Dict("title" => "示例2", "type" => "code")
            ]
        )
    )

    println("模拟数据: ", mock_data)
end
```

## 高级用法

### 保持变量状态

通过修改守护进程，可以在执行间保持变量：

```julia
# 在守护进程中添加全局变量存储
global storage = Dict()

# 在run.jl中使用
global storage
storage["last_result"] = some_computation()
```

### 错误处理和重试

```julia
# run.jl - 带重试的代码
using Retry

@retry 3 max_delay=5 try
    # 可能失败的操作
    risky_operation()
catch e
    println("操作失败: $e")
    rethrow(e)
end
```

### 定时任务

```julia
# run.jl - 定时任务示例
using Dates

println("⏰ 定时任务: ", now())

# 可以结合系统cron或sleep实现定时执行
target_time = Time(12, 0)  # 中午12点
current_time = Time(now())

if current_time >= target_time
    println("执行定时任务...")
    # 执行具体任务
end
```

## 最佳实践

1. **资源管理**: 在代码开始处加载所需包，在结束时清理资源
2. **错误处理**: 使用try-catch处理可能的错误
3. **输出格式**: 使用清晰的输出格式，包含时间戳
4. **文件管理**: 创建的临时文件要在代码结束时清理
5. **性能考虑**: 避免在守护进程中加载过大的数据集

## 故障排除

见 `troubleshooting.md` 文档。