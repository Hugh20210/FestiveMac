import Cocoa
import SpriteKit
import Metal

// MARK: - 主题壁纸：换主题时同步更换 Mac 桌面壁纸
// 四季 / 节日：用屏保同款水墨山水（含节日角落景物）离屏渲染成一张静态图；圣诞用木屋实景照片。
// 第一次更换前记下用户原来的壁纸，关闭「同步壁纸」时还原。

@MainActor enum Wallpaper {
    static let version = "w3"
    private static let originalKey = "wallpaperOriginal"     // [屏幕名: 原壁纸路径]

    static var dir: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.hugh.huaxia-seasons").appendingPathComponent("wallpapers")
    }

    /// 按当前主题更换所有屏幕的壁纸（只影响当前桌面空间，这是 macOS 的限制）
    static func apply(for s: Season = Season.current) {
        guard Cfg.wallpaperSync, Cfg.persistenceEnabled else { return }
        rememberOriginals()
        if let old = try? FileManager.default.contentsOfDirectory(atPath: dir.path) {     // 画法更新后，删掉旧版本渲染的壁纸
            for f in old where !f.hasPrefix(version + "-") { try? FileManager.default.removeItem(at: dir.appendingPathComponent(f)) }
        }
        for screen in NSScreen.screens {
            guard let url = image(for: s, screen: screen) else { continue }
            try? NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [
                .imageScaling: NSNumber(value: NSImageScaling.scaleProportionallyUpOrDown.rawValue), .allowClipping: true])
        }
    }

    /// 还原到第一次更换前的壁纸
    static func restore() {
        guard let saved = UserDefaults.standard.dictionary(forKey: originalKey) as? [String: String] else { return }
        for screen in NSScreen.screens {
            guard let p = saved[screen.localizedName] ?? saved.values.first, FileManager.default.fileExists(atPath: p) else { continue }
            try? NSWorkspace.shared.setDesktopImageURL(URL(fileURLWithPath: p), for: screen, options: [:])
        }
        UserDefaults.standard.removeObject(forKey: originalKey)
    }

    private static func rememberOriginals() {
        var saved = UserDefaults.standard.dictionary(forKey: originalKey) as? [String: String] ?? [:]
        var changed = false
        for screen in NSScreen.screens where saved[screen.localizedName] == nil {
            guard let u = NSWorkspace.shared.desktopImageURL(for: screen), !u.path.hasPrefix(dir.path) else { continue }
            saved[screen.localizedName] = u.path; changed = true
        }
        if changed { UserDefaults.standard.set(saved, forKey: originalKey) }
    }

    /// 取（必要时渲染）某主题在某块屏幕尺寸下的壁纸
    static func image(for s: Season, screen: NSScreen) -> URL? {
        if s.isChristmas {
            return Bundle.main.resourceURL?.appendingPathComponent("screensaver_bg.jpg")
        }
        let px = CGSize(width: min(5120, screen.frame.width * screen.backingScaleFactor), height: min(2880, screen.frame.height * screen.backingScaleFactor))
        let url = dir.appendingPathComponent("\(version)-\(s.rawValue)-\(Int(px.width))x\(Int(px.height)).png")
        if FileManager.default.fileExists(atPath: url.path) { return url }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return render(s, pixels: px, to: url) ? url : nil
    }

    /// 离屏渲染：屏保山水的第一帧，不含飘落物与飞行彩蛋
    static func render(_ s: Season, pixels: CGSize, to url: URL) -> Bool {
        let saved = Season.current
        Season.current = s
        defer { Season.current = saved }
        let size = CGSize(width: 1920, height: 1920 * pixels.height / pixels.width)
        let sc = AuroraScreensaverScene(size: size)
        sc.wallpaperMode = true
        sc.didMove(to: SKView(frame: CGRect(origin: .zero, size: size)))
        guard let dev = MTLCreateSystemDefaultDevice(), let q = dev.makeCommandQueue() else { return false }
        let r = SKRenderer(device: dev); sc.scaleMode = .fill; r.scene = sc
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: Int(pixels.width), height: Int(pixels.height), mipmapped: false)
        d.usage = [.renderTarget, .shaderRead]; d.storageMode = .managed
        let ds = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float_stencil8, width: d.width, height: d.height, mipmapped: false)
        ds.usage = .renderTarget; ds.storageMode = .private
        guard let tex = dev.makeTexture(descriptor: d), let dst = dev.makeTexture(descriptor: ds), let cb = q.makeCommandBuffer() else { return false }
        r.update(atTime: 1)
        let p = MTLRenderPassDescriptor()
        p.colorAttachments[0].texture = tex; p.colorAttachments[0].loadAction = .clear; p.colorAttachments[0].storeAction = .store
        p.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        p.depthAttachment.texture = dst; p.stencilAttachment.texture = dst; p.depthAttachment.clearDepth = 1; p.depthAttachment.loadAction = .clear; p.stencilAttachment.loadAction = .clear
        r.render(withViewport: CGRect(x: 0, y: 0, width: d.width, height: d.height), commandBuffer: cb, renderPassDescriptor: p)
        if let b = cb.makeBlitCommandEncoder() { b.synchronize(resource: tex); b.endEncoding() }
        cb.commit(); cb.waitUntilCompleted()
        let w = tex.width, h = tex.height
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        tex.getBytes(&bytes, bytesPerRow: w * 4, from: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0)
        guard let ctx = CGContext(data: &bytes, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
              let img = ctx.makeImage(), let data = NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:]) else { return false }
        return (try? data.write(to: url, options: .atomic)) != nil
    }
}
