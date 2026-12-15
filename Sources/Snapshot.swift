import Cocoa
import SpriteKit
import Metal

// MARK: - 离屏渲染自检：MacXinZhuang --snapshot <输出目录> [季节序号] [模式]
// 覆盖窗禁止截屏（sharingType = .none），所以用 SKRenderer 把场景按固定时间步推进并写成 PNG。

@MainActor enum Snapshot {
    private static var clock: TimeInterval = 100      // 同一场景连续渲染多段时，时间必须一直向前
    static func png(_ t: MTLTexture, to path: String) {
        let w = t.width, h = t.height
        var b = [UInt8](repeating: 0, count: w * h * 4)
        t.getBytes(&b, bytesPerRow: w * 4, from: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0)
        guard let ctx = CGContext(data: &b, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
              let img = ctx.makeImage() else { return }
        try? NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }

    static func render(_ scene: SKScene, size: CGSize, scale: CGFloat, steps: Int, path: String, bg: [NSColor], each: ((Int) -> Void)? = nil) {
        guard let dev = MTLCreateSystemDefaultDevice(), let q = dev.makeCommandQueue() else { print("无 Metal 设备"); return }
        let r = SKRenderer(device: dev)
        scene.scaleMode = .fill
        r.scene = scene
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: Int(size.width * scale), height: Int(size.height * scale), mipmapped: false)
        d.usage = [.renderTarget, .shaderRead]; d.storageMode = .managed
        let ds = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float_stencil8, width: d.width, height: d.height, mipmapped: false)
        ds.usage = .renderTarget; ds.storageMode = .private
        guard let tex = dev.makeTexture(descriptor: d), let dst = dev.makeTexture(descriptor: ds) else { return }
        for i in 0...steps {
            autoreleasepool {
                each?(i)
                clock += 1.0 / 30; r.update(atTime: clock)
                guard i == steps, let cb = q.makeCommandBuffer() else { return }
                let p = MTLRenderPassDescriptor()
                p.colorAttachments[0].texture = tex; p.colorAttachments[0].loadAction = .clear; p.colorAttachments[0].storeAction = .store
                let c = bg[0].usingColorSpace(.sRGB)!
                p.colorAttachments[0].clearColor = MTLClearColor(red: c.redComponent, green: c.greenComponent, blue: c.blueComponent, alpha: 1)
                p.depthAttachment.texture = dst; p.stencilAttachment.texture = dst; p.depthAttachment.clearDepth = 1; p.depthAttachment.loadAction = .clear; p.stencilAttachment.loadAction = .clear
                r.render(withViewport: CGRect(x: 0, y: 0, width: d.width, height: d.height), commandBuffer: cb, renderPassDescriptor: p)
                if let b = cb.makeBlitCommandEncoder() { b.synchronize(resource: tex); b.endEncoding() }
                cb.commit(); cb.waitUntilCompleted()
            }
        }
        png(tex, to: path)
        print("✓ \(path)")
    }

    static func run(_ args: [String]) {
        let dir = args.first ?? "."
        let only = args.count > 1 ? Int(args[1]) : nil
        let mode = args.count > 2 ? args[2] : "desk"
        for s in Season.allCases where only == nil || only == s.rawValue {
            Season.current = s
            let out = "\(dir)/\(mode)-\(s.rawValue).png"
            switch mode {
            case "desk", "burst", "wonder": desk(s, mode, out)
            case "fly": fly(s, out)
            case "buddy": buddy(s, out)
            default: extra(mode, s, out)
            }
        }
    }

    private static func desk(_ s: Season, _ mode: String, _ out: String) {
        let size = CGSize(width: 1600, height: 900)
        let wins = [CGRect(x: 560, y: 260, width: 520, height: 330)]
        SnowScene.demoWindows = wins
        let sc = SnowScene(size: size)
        sc.didMove(to: SKView(frame: CGRect(origin: .zero, size: size)))
        let dock = CGRect(x: 420, y: size.height - 72, width: 760, height: 66)
        for w in wins + [CGRect(x: 420, y: 6, width: 760, height: 62)] {
            let n = SKShapeNode(rect: w, cornerRadius: w.height < 80 ? 18 : 12); n.fillColor = NSColor(white: 0.93, alpha: w.height < 80 ? 0.4 : 1); n.strokeColor = .clear; n.zPosition = -1; sc.addChild(n)
        }
        render(sc, size: size, scale: 1, steps: mode == "desk" ? 720 : 420, path: out, bg: [s.base == .autumn || s == .christmas ? C(0.22, 0.25, 0.40) : C(0.42, 0.58, 0.70)]) { i in
            if i % 10 == 0 { sc.applyDockFrame(dock, error: "", trusted: true) }
            if i == 360 && mode == "desk" { sc.buildRandomSnowman(); sc.buildRandomSnowman() }
            if i == 590 && mode == "desk" { sc.startReindeer(forceWithSanta: true) }
            if i == 10 { sc.balls.removeAll(); Cfg.autoClear = false; sc.cleanupGraceUntil = 0; for p in Array(sc.piles.values) + [sc.ground, sc.dockPile].compactMap({ $0 }) { for c in 0..<p.count { p.h[c] = p.caps[c] * (0.6 + 0.35 * abs(sin(CGFloat(c) * 0.05))) }; p.dirty = true } }
            if i == 360 && mode == "burst" { sc.snowBurst(); sc.startCleanup(force: true) }
            if i == 330 && mode == "wonder" { s == .christmas ? { sc.meteorAcc = 0 }() : sc.spawnSeasonWonder() }
        }
    }

    private static func fly(_ s: Season, _ out: String) {
        let size = CGSize(width: 900, height: 620), sc = SKScene(size: size)
        sc.backgroundColor = C(0.34, 0.46, 0.60)
        let host = SnowScene(size: size)
        for (i, g) in [true, false].enumerated() { let n = host.makeReindeer(withSanta: g); n.setScale(1.5); n.position = CGPoint(x: 430, y: i == 0 ? 420 : 130); sc.addChild(n) }
        render(sc, size: size, scale: 1.4, steps: 40, path: out, bg: [sc.backgroundColor])
    }

    private static func buddy(_ s: Season, _ out: String) {
        let size = CGSize(width: 860, height: 520), sc = SKScene(size: size)
        sc.backgroundColor = C(0.50, 0.62, 0.70)
        let host = SnowScene(size: size); host.bulbTex = makeBulbTexture(); host.loadSeasonTextures()
        for (i, k) in SnowScene.BuddyKind.allCases.enumerated() { let (n, _, _) = host.makeBuddyNode(kind: k); n.setScale(2.6); n.position = CGPoint(x: 80 + CGFloat(i) * 140, y: 350); sc.addChild(n) }
        let tr = host.makeChristmasTree(scale: 2, phase: 0); tr.position = CGPoint(x: 100, y: 150); sc.addChild(tr)
        for i in 0..<4 { let (g, _) = host.makeChristmasGiftBox(style: i); g.setScale(2); g.position = CGPoint(x: 230 + CGFloat(i % 2) * 64, y: 170 + CGFloat(i / 2) * 64); sc.addChild(g) }
        for i in 0..<4 { let (p, _) = host.makeSnowplow(style: i); p.setScale(1.3); p.position = CGPoint(x: 400 + CGFloat(i % 2) * 110, y: 170 + CGFloat(i / 2) * 66); sc.addChild(p) }
        var st: [Snowball] = []
        for (i, r) in [38, 29, 22].enumerated() as EnumeratedSequence<[CGFloat]> { let b = Snowball(body: host.ballTex!, specks: host.speckTex!); b.r = r; b.x = 640; b.y = i == 0 ? 188 : st[i - 1].y + st[i - 1].r + r * 0.82; b.node.zPosition = CGFloat(i); b.layout(); sc.addChild(b.node); st.append(b); host.balls.append(b) }
        host.makeSnowman(st)
        let u = host.makeParachuteNode(); u.position = CGPoint(x: 780, y: 160); sc.addChild(u); u.removeAllActions(); u.setScale(2)
        for p in 0..<4 { Cfg.garlandPreset = p; let (g, _) = host.makeWindowGarland(width: 430, sag: 18, swagTargetW: 148); g.position = CGPoint(x: p % 2 == 0 ? 0 : 430, y: p < 2 ? 130 : 65); sc.addChild(g) }
        Cfg.garlandPreset = 0
        render(sc, size: size, scale: 1.5, steps: 20, path: out, bg: [sc.backgroundColor])
    }

    static func extra(_ mode: String, _ s: Season, _ out: String) {
        if mode == "overlap" {                                                // 窗口互相遮挡：灯串 / 积雪 / 伙伴不得残留在前面的窗口上
            let size = CGSize(width: 1600, height: 900)
            let a = CGRect(x: 120, y: 420, width: 760, height: 300), b = CGRect(x: 820, y: 250, width: 660, height: 330)
            let layouts: [(String, [CGRect])] = [("back", [a, b]), ("part", [CGRect(x: 380, y: 480, width: 620, height: 330), a, b]), ("full", [CGRect(x: 30, y: 72, width: 1550, height: 800), a, b])]
            SnowScene.demoWindows = [a, b]
            let sc = SnowScene(size: size)
            sc.didMove(to: SKView(frame: CGRect(origin: .zero, size: size)))
            var plates: [SKNode] = []
            for (k, l) in layouts {
                let ids = l.count == 2 ? l : Array(l.dropFirst()) + [l[0]]    // 旧窗口编号不变，新窗口排到最前
                SnowScene.demoWindows = ids; SnowScene.demoFrontLast = l.count == 3
                plates.forEach { $0.removeFromParent() }
                plates = l.reversed().enumerated().map { i, w in let n = SKShapeNode(rect: w, cornerRadius: 12); n.fillColor = NSColor(white: 0.74 + CGFloat(i) * 0.09, alpha: 1); n.strokeColor = .gray; n.zPosition = -10 + CGFloat(i); sc.addChild(n); return n }
                if k == "back", let wp = sc.piles[1], let bd = sc.buddies.first { bd.windowPile = wp; bd.prefersDock = false; bd.falling = false; bd.x = wp.minX + 400; bd.y = wp.topY }
                render(sc, size: size, scale: 1, steps: 120, path: out.replacingOccurrences(of: ".png", with: "-\(k).png"), bg: [C(0.42, 0.58, 0.70)])
                print("  ", k, sc.windowGarlands.sorted { $0.key < $1.key }.map { "窗\($0.key): 亮 \($0.value.node.isHidden ? 0 : $0.value.covered.filter { !$0 }.count)/\($0.value.covered.count)" })
            }
        }
        if mode == "icon" {                                                   // 应用图标：四季四格 + 中央灯笼
            let tx = Art.tex(nil, 512, 512, scale: 2) { g in
                let box = CGPath(roundedRect: CGRect(x: 44, y: 44, width: 424, height: 424), cornerWidth: 96, cornerHeight: 96, transform: nil)
                g.clipped(box) {
                    let q: [(CGFloat, CGFloat, [NSColor])] = [(44, 256, [C(1, 0.80, 0.85), C(0.98, 0.93, 0.92)]), (256, 256, [C(0.10, 0.46, 0.44), C(0.44, 0.80, 0.64)]),
                                                             (44, 44, [C(0.06, 0.10, 0.30), C(0.30, 0.42, 0.72)]), (256, 44, [C(0.66, 0.26, 0.12), C(0.98, 0.70, 0.30)])]
                    for (x, y, c) in q { g.clipped(CGPath(rect: CGRect(x: x, y: y, width: 212, height: 212), transform: nil)) { g.linear(P(x, y), P(x, y + 212), c) } }
                    for (x, y, r, a) in [(118.0, 398.0, 46.0, 0.2), (196, 428, 28, 1.0), (84, 312, 26, 0.7)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] { Art.blossom(g, x, y, r, rot: a, outer: C(0.97, 0.45, 0.62), inner: C(1, 0.90, 0.93)) }
                    Art.lotusLeaf(g, 396, 312, 150, 54); Art.lotus(g, 398, 336, 62)
                    Art.maple(g, 404, 112, 54, rot: 0.3, C(0.90, 0.24, 0.12)); Art.maple(g, 318, 78, 28, rot: -0.6, C(1, 0.82, 0.32)); Art.maple(g, 432, 206, 24, rot: 0.9, C(1, 0.86, 0.40))
                    var r = Seeded(4); for _ in 0..<34 { let d = r.r(4, 14); g.oval(r.r(50, 250), r.r(50, 250), d, d, .white.a(r.r(0.4, 0.95))) }
                    g.saveGState(); g.translateBy(x: 116, y: 116); for _ in 0..<6 { g.rotate(by: .pi / 3); g.line(P(0, 0), P(0, 46), .white, 6); g.line(P(0, 26), P(-13, 38), .white, 5); g.line(P(0, 26), P(13, 38), .white, 5) }; g.restoreGState()
                    g.box(256, 256, 5, 424, 0, .white.a(0.35)); g.box(256, 256, 424, 5, 0, .white.a(0.35))
                    g.radial(256, 262, 170, [C(1, 0.80, 0.40, 0.75), C(1, 0.6, 0.3, 0)])
                }
                Art.lantern(g, 256, 268, 150, C(0.88, 0.14, 0.12), char: "季")
            }
            try? NSBitmapImageRep(cgImage: tx.cgImage()).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out)); print("✓ \(out)")
        }
        if mode == "panel" {
            let ad = AppDelegate(); ad.scene = SnowScene(size: CGSize(width: 800, height: 600))
            if let n = ProcessInfo.processInfo.environment["HX_TRACK"].flatMap(Int.init) { HolidayPlayer.shared.playTrack(at: n); HolidayPlayer.shared.pause() }
            let v = ad.buildSettingsView(); let win = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
            win.contentView = v; v.layoutSubtreeIfNeeded(); win.setContentSize(v.fittingSize); v.layoutSubtreeIfNeeded(); v.display()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.6))
            let k: CGFloat = 2, sz = v.bounds.size
            let g = CGContext(data: nil, width: Int(sz.width * k), height: Int(sz.height * k), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            g.scaleBy(x: k, y: k); v.layer?.render(in: g)
            try? NSBitmapImageRep(cgImage: g.makeImage()!).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out)); print("✓ \(out) \(sz)")
        }
        if mode == "figure" {                                                 // 叠球人偶 + 冬季梅树特写
            let size = CGSize(width: 600, height: 320), sc = SKScene(size: size); sc.backgroundColor = Season.current.theme.sky
            let ball = Art.festivalBallTextures(Season.current)?.0
            for (r, y) in [(46.0, 46.0), (34, 122), (26, 176)] as [(CGFloat, CGFloat)] {
                let b: SKNode = ball.map { let n = SKSpriteNode(texture: $0); n.size = CGSize(width: r * 2, height: r * 2); return n } ?? { let n = SKShapeNode(circleOfRadius: r); n.fillColor = .white; return n }()
                b.position = CGPoint(x: 160, y: y + 20); sc.addChild(b)
                if r == 34 { b.addChild(Art.figureDecor(Season.current, head: 26, body: 34).1) }
                if r == 26 { b.addChild(Art.figureDecor(Season.current, head: 26, body: 34).0) }
            }
            let t = Art.tree(Season.current, phase: 0); t.setScale(2.4); t.position = CGPoint(x: 430, y: 20); sc.addChild(t)
            render(sc, size: size, scale: 2, steps: 2, path: out, bg: [Season.current.theme.sky])
        }
        if mode == "buddies" {                                                // 六位伙伴特写，检查节日手持物
            let size = CGSize(width: 900, height: 200), sc = SKScene(size: size), host = SnowScene(size: size); sc.backgroundColor = Season.current.theme.sky
            for k in 0..<6 { let (n, _, _) = host.makeSeasonBuddyNode(Season.current, k); n.setScale(2.6); n.position = CGPoint(x: 80 + CGFloat(k) * 148, y: 40); sc.addChild(n) }
            render(sc, size: size, scale: 1, steps: 2, path: out, bg: [Season.current.theme.sky])
        }
        if mode == "wallpaper" {
            let url = URL(fileURLWithPath: out); print(Wallpaper.render(Season.current, pixels: CGSize(width: 1920, height: 1080), to: url) ? "✓ \(out)" : "✗ \(out)")
        }
        if mode == "saver" {
            let size = CGSize(width: 1600, height: 900), sc = AuroraScreensaverScene(size: size)
            sc.didMove(to: SKView(frame: CGRect(origin: .zero, size: size)))
            render(sc, size: size, scale: 1, steps: 330, path: out, bg: [.black])
        }
    }
}
