# 数据分析模板
# 用于快速数据分析和可视化

using DataFrames
using Statistics
using Plots

println("📊 数据分析模板")

# 1. 生成示例数据
println("\n📋 生成示例数据")
n = 100
data = DataFrame(
    x = 1:n,
    y = randn(n) .+ 0.01 .* (1:n),
    category = rand(["A", "B", "C"], n)
)

println("数据预览:")
println(first(data, 5))

# 2. 基本统计
println("\n📈 基本统计分析")
println("y的均值: ", mean(data.y))
println("y的标准差: ", std(data.y))
println("y的最大值: ", maximum(data.y))
println("y的最小值: ", minimum(data.y))

# 3. 分组分析
println("\n📊 分组统计")
group_stats = combine(groupby(data, :category),
    :y => mean => :mean_y,
    :y => std => :std_y,
    nrow => :count)

println("分组统计结果:")
println(group_stats)

# 4. 简单可视化
println("\n📈 创建可视化...")
try
    p = scatter(data.x, data.y,
        title="数据散点图",
        xlabel="X",
        ylabel="Y",
        legend=false,
        alpha=0.7)

    # 保存图像
    savefig(p, "data_scatter.png")
    println("✅ 图像已保存到 data_scatter.png")

catch e
    println("⚠️ 可视化失败（可能缺少图形后端）: ", e)
end

println("✅ 数据分析完成")