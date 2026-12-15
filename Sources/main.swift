import Cocoa

// 离屏自检：不启动桌面覆盖窗，只把各季画面渲染成 PNG
if let i = CommandLine.arguments.firstIndex(of: "--snapshot") {
    MainActor.assumeIsolated {
        _ = NSApplication.shared
        Cfg.persistenceEnabled = false
        Snapshot.run(Array(CommandLine.arguments.dropFirst(i + 1)))
    }
    exit(0)
}

// 日历自检：打印某段日期里自动换装选中的主题（只列出变化的日子）
if let i = CommandLine.arguments.firstIndex(of: "--calendar") {
    MainActor.assumeIsolated {
        let y = Int(CommandLine.arguments.dropFirst(i + 1).first ?? "") ?? 2026
        var c = Calendar(identifier: .gregorian); c.timeZone = .current
        var d = c.date(from: DateComponents(year: y, month: 1, day: 1))!, last: Season? = nil
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        while c.component(.year, from: d) < y + 2 {
            let s = Season.automatic(for: d)
            if s != last { print(f.string(from: d), s.theme.short, "·", Almanac.lunarText(d)); last = s }
            d = c.date(byAdding: .day, value: 1, to: d)!
        }
    }
    exit(0)
}

// 合成缓存自检：按播放器的路径合成一首到缓存目录
if CommandLine.arguments.contains("--scores") {                    // 打印程序作曲的简谱，检查旋律
    for p in MusicSynth.allPieces where MusicSynth.composed.contains(where: { $0.title == p.file }) { print("\(p.file)\t\(p.score)") }
    exit(0)
}
if let i = CommandLine.arguments.firstIndex(of: "--synth-test") {
    let file = (CommandLine.arguments.dropFirst(i + 1).first ?? "迎春") + ".m4a", t0 = Date()
    MusicSynth.ensure(file) { u in print(u?.path ?? "失败", String(format: "%.1f 秒", Date().timeIntervalSince(t0))); exit(u == nil ? 1 : 0) }
    dispatchMain()
}

if let i = CommandLine.arguments.firstIndex(of: "--render-music") {
    MusicSynth.renderAll(to: CommandLine.arguments.dropFirst(i + 1).first ?? "assets/music")
    exit(0)
}

// 巡演：每隔几秒换一个主题（演示 / 自检用，不改动已保存的设置）
let cycleSeconds: Double? = CommandLine.arguments.firstIndex(of: "--cycle").map { Double(CommandLine.arguments.dropFirst($0 + 1).first ?? "") ?? 12 }
if cycleSeconds != nil { Cfg.persistenceEnabled = false }

// 单实例：再次双击 App 时不要叠出第二层景致
let lockFD = open("/tmp/huaxia-seasons.\(getuid()).lock", O_CREAT | O_RDWR, 0o644)
if lockFD >= 0 && flock(lockFD, LOCK_EX | LOCK_NB) != 0 {
    print("🌸 Mac新装已经在运行了，请看菜单栏图标。")
    exit(0)
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)   // no Dock icon
    if let sec = cycleSeconds {
        Timer.scheduledTimer(withTimeInterval: sec, repeats: true) { _ in
            MainActor.assumeIsolated {
                let all = Season.selectable; delegate.applySeason(all[((all.firstIndex(of: Season.current) ?? -1) + 1) % all.count], auto: false)
                print("巡演 → \(Season.current.theme.name)  fps 目标 \(delegate.scene.view?.preferredFramesPerSecond ?? 0)  飘落 \(delegate.scene.flakes.count)  窗口 \(delegate.scene.piles.count)  伙伴 \(delegate.scene.buddies.count)")
                fflush(stdout)
            }
        }
    }
    app.run()
}
