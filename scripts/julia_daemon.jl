# Julia后台守护进程 - 修复版本
# 持续监控run.jl文件并执行其中的代码

using Dates

println("🚀 Julia后台守护进程启动")
println("📋 PID: ", getpid())
println("📂 当前工作目录: ", pwd())
println("⏰ 启动时间: ", now())
println("📝 等待任务文件 'run.jl' ...")

# 创建锁文件防止重复执行
if isfile("running.lock")
    println("⚠️  检测到锁文件，可能已有进程在运行")
    println("🔄 尝试清理旧锁文件...")
    rm("running.lock")
end

# 主循环
while true
    try
        # 检查是否有新的任务文件
        if isfile("run.jl") && !isfile("running.lock")
            println("🔥 检测到新任务文件: run.jl")

            # 创建锁文件
            touch("running.lock")

            try
                println("⚡ 开始执行任务...")
                println("📋 任务开始时间: ", now())

                # 执行任务文件
                include("run.jl")

                println("✅ 任务执行完成!")
                println("📋 任务结束时间: ", now())

                # 创建结果文件表示任务完成
                open("completed.flag", "w") do io
                    println(io, "任务完成时间: ", now())
                end

            catch e
                println("❌ 任务执行出错: ", e)
                println("📍 错误位置: ", catch_backtrace()[1])

                # 创建错误标志文件
                open("error.flag", "w") do io
                    println(io, "错误: ", e)
                    println(io, "时间: ", now())
                    if !isempty(catch_backtrace())
                        println(io, "位置: ", catch_backtrace()[1])
                    end
                end
            end

            # 清理任务文件和锁文件
            if isfile("run.jl")
                rm("run.jl")
            end
            if isfile("running.lock")
                rm("running.lock")
            end

            println("📝 等待下一个任务...")
        end

        # 短暂休眠避免CPU占用过高
        sleep(0.5)

    catch e
        println("💥 守护进程异常: ", e)
        sleep(1)  # 出错后等待更长时间
    end
end