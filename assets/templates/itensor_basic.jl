# ITensor基础操作模板
# 用于快速开始ITensor计算

using ITensors
using LinearAlgebra

println("🔬 ITensor基础操作模板")

# 1. 创建Index
println("\n📋 创建Index")
i = Index(2, "site1")
j = Index(2, "site2")
println("Index i: ", i)
println("Index j: ", j)

# 2. 创建ITensor
println("\n🔢 创建ITensor")
tensor = randomITensor(i, j)
println("随机张量:")
println(tensor)

# 3. 量子态创建
println("\n⚛️ 创建量子态")
zero_state = ITensor(i)
zero_state[i=>1] = 1.0
zero_state[i=>2] = 0.0
println("|0⟩态: ", zero_state)

# 4. 张量运算
println("\n➕ 张量运算")
result = tensor * zero_state
println("缩并结果:")
println(result)

println("✅ ITensor基础操作完成")