# Julia Daemon 初始化脚本
# 启动后台Julia守护进程的便捷脚本

using Dates

function init_julia_daemon()
    println("🚀 正在初始化Julia守护进程系统...")

    # 检查是否已有守护进程在运行
    if isfile("running.lock")
        println("⚠️  检测到运行中的守护进程")
        try
            lock_content = read("running.lock", String)
            println("📋 锁文件内容: ", lock_content)
        catch e
            println("无法读取锁文件内容")
        end

        print("是否要重新启动守护进程? (y/N): ")
        response = readline()
        if !(lowercase(response) in ["y", "yes", "是"])
            println("❌ 取消初始化")
            return false
        end

        # 清理旧的锁文件
        try
            rm("running.lock")
            println("🧹 已清理旧锁文件")
        catch e
            println("⚠️  无法删除锁文件: ", e)
        end
    end

    # 清理之前的标志文件
    for flag in ["completed.flag", "error.flag"]
        if isfile(flag)
            try
                rm(flag)
                println("🧹 已清理: ", flag)
            catch e
                println("⚠️  无法删除 ", flag, ": ", e)
            end
        end
    end

    # 检查守护进程脚本是否存在
    daemon_script = "scripts/julia_daemon.jl"
    if !isfile(daemon_script)
        println("❌ 找不到守护进程脚本: ", daemon_script)
        return false
    end

    println("✅ 守护进程系统初始化完成")
    println("📝 使用以下命令启动守护进程:")
    println("   julia ", daemon_script)
    println("")
    println("🔄 然后可以通过以下方式运行Julia代码:")
    println("   1. 编写Julia代码到 run.jl 文件")
    println("   2. 守护进程会自动检测并执行")
    println("   3. 执行完成后文件会被自动清理")

    return true
end

# 运行初始化
if !isinteractive()
    init_julia_daemon()
end