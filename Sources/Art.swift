import Cocoa
import SpriteKit

// MARK: - 程序化绘画工具箱（CoreGraphics → SKTexture，全部原创矢量绘制，无外部图片）

extension CGContext {
    func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: NSColor, rot: CGFloat = 0) {
        saveGState(); translateBy(x: x, y: y); rotate(by: rot)
        setFillColor(c.cgColor); fillEllipse(in: CGRect(x: -w / 2, y: -h / 2, width: w, height: h))
        restoreGState()
    }
    func fill(_ p: CGPath, _ c: NSColor) { addPath(p); setFillColor(c.cgColor); fillPath() }
    func stroke(_ p: CGPath, _ c: NSColor, _ w: CGFloat) {
        addPath(p); setStrokeColor(c.cgColor); setLineWidth(w); setLineCap(.round); setLineJoin(.round); strokePath()
    }
    func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, _ c: NSColor) {
        fill(CGPath(roundedRect: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h),
                    cornerWidth: min(r, w / 2, h / 2), cornerHeight: min(r, w / 2, h / 2), transform: nil), c)
    }
    func line(_ a: CGPoint, _ b: CGPoint, _ c: NSColor, _ w: CGFloat) {
        let p = CGMutablePath(); p.move(to: a); p.addLine(to: b); stroke(p, c, w)
    }
    func curve(_ a: CGPoint, _ q: CGPoint, _ b: CGPoint, _ c: NSColor, _ w: CGFloat) {
        let p = CGMutablePath(); p.move(to: a); p.addQuadCurve(to: b, control: q); stroke(p, c, w)
    }
    /// 径向渐变填充当前裁剪区
    func radial(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ cols: [NSColor], _ locs: [CGFloat]? = nil) {
        let n = cols.count
        let l = locs ?? (0..<n).map { CGFloat($0) / CGFloat(max(1, n - 1)) }
        guard let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols.map { $0.usingColorSpace(.deviceRGB)!.cgColor } as CFArray, locations: l) else { return }
        drawRadialGradient(g, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: r, options: [])
    }
    func linear(_ a: CGPoint, _ b: CGPoint, _ cols: [NSColor], _ locs: [CGFloat]? = nil) {
        let n = cols.count
        let l = locs ?? (0..<n).map { CGFloat($0) / CGFloat(max(1, n - 1)) }
        guard let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols.map { $0.usingColorSpace(.deviceRGB)!.cgColor } as CFArray, locations: l) else { return }
        drawLinearGradient(g, start: a, end: b, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    func clipped(_ p: CGPath, _ body: () -> Void) { saveGState(); addPath(p); clip(); body(); restoreGState() }
    func at(_ x: CGFloat, _ y: CGFloat, rot: CGFloat = 0, scale: CGFloat = 1, _ body: () -> Void) {
        saveGState(); translateBy(x: x, y: y); rotate(by: rot); scaleBy(x: scale, y: scale); body(); restoreGState()
    }
    func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ c: NSColor, font: String = "STKaiti") {
        let f = NSFont(name: font, size: size) ?? NSFont(name: "Kaiti SC", size: size) ?? .boldSystemFont(ofSize: size)
        let str = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c])
        let sz = str.size()
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: self, flipped: false)
        str.draw(at: CGPoint(x: x - sz.width / 2, y: y - sz.height / 2))
        NSGraphicsContext.restoreGraphicsState()
    }
}

/// 固定种子随机，让程序化画面每次一致
struct Seeded {
    var s: UInt64
    init(_ seed: UInt64) { s = seed &* 0x9E3779B97F4A7C15 | 1 }
    mutating func next() -> CGFloat {
        s ^= s << 13; s ^= s >> 7; s ^= s << 17
        return CGFloat(s % 100_000) / 100_000
    }
    mutating func r(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * next() }
}

@inline(__always) func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

extension NSColor {
    func mix(_ o: NSColor, _ f: CGFloat) -> NSColor { blended(withFraction: f, of: o) ?? self }
    func a(_ v: CGFloat) -> NSColor { withAlphaComponent(v) }
}

@MainActor enum Art {
    private static var cache: [String: SKTexture] = [:]
    static let gold = C(0.98, 0.80, 0.30), red = C(0.86, 0.15, 0.15), dark = C(0.13, 0.11, 0.12), cream = C(1.0, 0.96, 0.88)

    static func tex(_ key: String? = nil, _ w: CGFloat, _ h: CGFloat, scale: CGFloat = 3, _ draw: (CGContext) -> Void) -> SKTexture {
        if let k = key, let t = cache[k] { return t }
        let pw = max(1, Int(ceil(w * scale))), ph = max(1, Int(ceil(h * scale)))
        guard let ctx = CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return SKTexture() }
        ctx.scaleBy(x: scale, y: scale)
        ctx.setShouldAntialias(true); ctx.interpolationQuality = .high
        draw(ctx)
        let t = ctx.makeImage().map { SKTexture(cgImage: $0) } ?? SKTexture()
        t.usesMipmaps = pw >= 64 && ph >= 64 && pw.nonzeroBitCount == 1 && ph.nonzeroBitCount == 1
        if let k = key { cache[k] = t }
        return t
    }

    static func sprite(_ key: String? = nil, _ w: CGFloat, _ h: CGFloat, scale: CGFloat = 3, anchor: CGPoint = CGPoint(x: 0.5, y: 0.5),
                       at p: CGPoint = .zero, z: CGFloat = 0, _ draw: (CGContext) -> Void) -> SKSpriteNode {
        let s = SKSpriteNode(texture: tex(key, w, h, scale: scale, draw))
        s.size = CGSize(width: w, height: h); s.anchorPoint = anchor; s.position = p; s.zPosition = z
        return s
    }

    static func glow(_ d: CGFloat, _ c: NSColor, _ alpha: CGFloat = 0.6, at p: CGPoint = .zero, z: CGFloat = 0) -> SKSpriteNode {
        let s = SKSpriteNode(texture: tex("softglow", 64, 64, scale: 1) { $0.radial(32, 32, 32, [.white, .white.a(0.42), .white.a(0)], [0, 0.34, 1]) })
        s.size = CGSize(width: d, height: d); s.color = c; s.colorBlendFactor = 1; s.blendMode = .add
        s.alpha = alpha; s.position = p; s.zPosition = z
        return s
    }

    // MARK: 花叶基础形

    static func petalPath(_ w: CGFloat, _ h: CGFloat, notch: CGFloat = 0.12) -> CGPath {   // 根部在原点，向 +y 展开
        let p = CGMutablePath()
        p.move(to: .zero)
        p.addCurve(to: P(w * 0.16, h), control1: P(w * 0.62, h * 0.22), control2: P(w * 0.66, h * 0.92))
        p.addQuadCurve(to: P(0, h * (1 - notch)), control: P(w * 0.04, h))
        p.addQuadCurve(to: P(-w * 0.16, h), control: P(-w * 0.04, h))
        p.addCurve(to: .zero, control1: P(-w * 0.66, h * 0.92), control2: P(-w * 0.62, h * 0.22))
        p.closeSubpath()
        return p
    }

    static func blossom(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, rot: CGFloat = 0, outer: NSColor, inner: NSColor,
                        core: NSColor = C(0.98, 0.82, 0.36), squash: CGFloat = 1) {
        g.saveGState(); g.translateBy(x: x, y: y); g.scaleBy(x: 1, y: squash); g.rotate(by: rot)
        for i in 0..<5 {
            g.saveGState(); g.rotate(by: CGFloat(i) * .pi * 2 / 5)
            let p = petalPath(r * 1.06, r)
            g.clipped(p) { g.linear(.zero, P(0, r), [inner, outer, outer.mix(.white, 0.25)], [0, 0.6, 1]) }
            g.stroke(p, inner.a(0.35), r * 0.035)
            g.restoreGState()
        }
        for i in 0..<9 {
            let a = CGFloat(i) * .pi * 2 / 9 + 0.2
            let e = P(cos(a) * r * (i % 2 == 0 ? 0.40 : 0.30), sin(a) * r * (i % 2 == 0 ? 0.40 : 0.30))
            g.line(.zero, e, inner.mix(.white, 0.2), r * 0.03)
            g.oval(e.x, e.y, r * 0.11, r * 0.11, core)
        }
        g.oval(0, 0, r * 0.2, r * 0.2, core.mix(inner, 0.3))
        g.restoreGState()
    }

    static func leaf(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ len: CGFloat, _ w: CGFloat, rot: CGFloat, _ c: NSColor) {
        g.at(x, y, rot: rot) {
            let p = CGMutablePath()
            p.move(to: .zero)
            p.addQuadCurve(to: P(len, 0), control: P(len * 0.42, w))
            p.addQuadCurve(to: .zero, control: P(len * 0.42, -w))
            g.clipped(p) { g.linear(P(0, -w / 2), P(0, w / 2), [c.mix(.black, 0.18), c, c.mix(.white, 0.25)]) }
            g.line(P(len * 0.06, 0), P(len * 0.86, 0), c.mix(.white, 0.45).a(0.7), max(0.4, w * 0.07))
        }
    }

    static func maplePath(_ r: CGFloat) -> CGPath {
        let p = CGMutablePath()
        // 五裂枫叶：尖角 / 凹口交替（极坐标：角度°，半径）
        let pts: [(CGFloat, CGFloat)] = [(90, 1.0), (77, 0.66), (66, 0.74), (58, 0.42), (38, 0.98), (28, 0.66), (14, 0.72), (10, 0.42), (-14, 0.78), (-28, 0.48), (-58, 0.34), (-80, 0.22)]
        func pt(_ a: CGFloat, _ k: CGFloat) -> CGPoint { P(cos(a * .pi / 180) * r * k, sin(a * .pi / 180) * r * k) }
        p.move(to: pt(pts[0].0, pts[0].1))
        for q in pts.dropFirst() { p.addLine(to: pt(q.0, q.1)) }
        for q in pts.reversed().dropLast() { p.addLine(to: pt(180 - q.0, q.1)) }
        p.closeSubpath()
        return p
    }

    static func maple(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, rot: CGFloat, _ c: NSColor) {
        g.at(x, y, rot: rot) {
            g.line(P(0, -r * 0.15), P(r * 0.06, -r * 0.95), c.mix(.black, 0.35), r * 0.07)
            let p = maplePath(r)
            g.clipped(p) { g.radial(0, -r * 0.1, r * 1.1, [c.mix(C(1, 0.86, 0.36), 0.55), c, c.mix(.black, 0.16)], [0, 0.6, 1]) }
            g.stroke(p, c.mix(.black, 0.22).a(0.5), r * 0.03)
            for a in [90.0, 38.0, 142.0, -14.0, 194.0] as [CGFloat] {
                g.line(P(0, -r * 0.15), P(cos(a * .pi / 180) * r * 0.74, sin(a * .pi / 180) * r * 0.74), c.mix(C(1, 0.92, 0.6), 0.5).a(0.7), r * 0.035)
            }
        }
    }

    static func ginkgo(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, rot: CGFloat, _ c: NSColor) {
        g.at(x, y, rot: rot) {
            g.curve(P(0, -r * 0.2), P(r * 0.02, -r * 0.6), P(r * 0.14, -r), c.mix(.black, 0.22), r * 0.07)
            let p = CGMutablePath()
            p.move(to: P(0, -r * 0.3))
            p.addQuadCurve(to: P(r * 0.98, r * 0.36), control: P(r * 0.36, r * 0.02))
            p.addQuadCurve(to: P(r * 0.52, r * 0.74), control: P(r * 0.86, r * 0.66))
            p.addQuadCurve(to: P(r * 0.06, r * 0.82), control: P(r * 0.28, r * 0.92))
            p.addLine(to: P(0, r * 0.42)); p.addLine(to: P(-r * 0.06, r * 0.82))
            p.addQuadCurve(to: P(-r * 0.52, r * 0.74), control: P(-r * 0.28, r * 0.92))
            p.addQuadCurve(to: P(-r * 0.98, r * 0.36), control: P(-r * 0.86, r * 0.66))
            p.addQuadCurve(to: P(0, -r * 0.3), control: P(-r * 0.36, r * 0.02))
            p.closeSubpath()
            g.clipped(p) {
                g.radial(0, -r * 0.3, r * 1.3, [c.mix(C(0.62, 0.78, 0.30), 0.35), c, c.mix(.white, 0.2)])
                for k in -5...5 {
                    let a = .pi / 2 + CGFloat(k) * 0.17
                    g.line(P(0, -r * 0.3), P(cos(a) * r * 1.3, -r * 0.3 + sin(a) * r * 1.3), c.mix(.black, 0.25).a(0.35), r * 0.02)
                }
            }
        }
    }

    static func lotusPetalPath(_ w: CGFloat, _ h: CGFloat) -> CGPath {
        let p = CGMutablePath()
        p.move(to: .zero)
        p.addCurve(to: P(0, h), control1: P(w * 0.72, h * 0.26), control2: P(w * 0.42, h * 0.82))
        p.addCurve(to: .zero, control1: P(-w * 0.42, h * 0.82), control2: P(-w * 0.72, h * 0.26))
        p.closeSubpath()
        return p
    }

    /// 莲花：base 为花托位置
    static func lotus(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: NSColor = C(0.98, 0.52, 0.68)) {
        let tip = c, base = C(1.0, 0.95, 0.92)
        func petal(_ ang: CGFloat, _ w: CGFloat, _ h: CGFloat, _ shade: CGFloat) {
            g.at(x, y, rot: ang) {
                let p = lotusPetalPath(w, h)
                g.clipped(p) { g.linear(.zero, P(0, h), [base.mix(.black, shade * 0.12), tip.mix(.white, 0.45), tip.mix(.black, shade * 0.16)], [0, 0.45, 1]) }
                g.stroke(p, tip.mix(C(0.72, 0.14, 0.36), 0.4).a(0.45), r * 0.018)
                for k in [-0.12, 0, 0.12] as [CGFloat] { g.curve(P(0, h * 0.12), P(w * k * 2.2, h * 0.5), P(w * k * 0.6, h * 0.86), tip.mix(.white, 0.1).a(0.35), r * 0.012) }
            }
        }
        for a in [-1.28, 1.28, -0.96, 0.96] as [CGFloat] { petal(a, r * 0.62, r * 0.98, 1) }
        for a in [-0.64, 0.64, -0.32, 0.32, 0] as [CGFloat] { petal(a, r * 0.66, r * 1.04, 0.5) }
        g.oval(x, y + r * 0.40, r * 0.36, r * 0.2, C(0.96, 0.84, 0.36))
        for a in [-1.10, 1.10, -0.74, 0.74] as [CGFloat] { petal(a, r * 0.58, r * 0.78, 0.2) }
        for a in [-0.38, 0.38, 0] as [CGFloat] { petal(a, r * 0.58, r * 0.66, 0) }
    }

    /// 荷叶（侧视略俯）
    static func lotusLeaf(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: NSColor = C(0.26, 0.60, 0.38), tilt: CGFloat = 0) {
        g.at(x, y, rot: tilt) {
            let p = CGMutablePath()
            let n = 28
            for i in 0...n {
                let a = CGFloat(i) / CGFloat(n) * .pi * 2
                let k = 1 + 0.045 * sin(a * 7) + 0.03 * cos(a * 4)
                let q = P(cos(a) * w / 2 * k, sin(a) * h / 2 * k)
                if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
            }
            p.closeSubpath()
            g.clipped(p) {
                g.radial(w * 0.02, h * 0.06, w * 0.62, [c.mix(C(0.82, 0.96, 0.60), 0.62), c, c.mix(.black, 0.30)], [0, 0.55, 1])
                for i in 0..<14 {
                    let a = CGFloat(i) / 14 * .pi * 2
                    g.curve(P(0, h * 0.06), P(cos(a + 0.12) * w * 0.26, sin(a + 0.12) * h * 0.26), P(cos(a) * w * 0.5, sin(a) * h * 0.5), c.mix(.white, 0.42).a(0.42), max(0.4, w * 0.011))
                }
                g.oval(0, h * 0.06, w * 0.07, h * 0.09, c.mix(.white, 0.6))
            }
            g.stroke(p, c.mix(.black, 0.35).a(0.45), max(0.4, w * 0.012))
            g.oval(w * 0.16, h * 0.15, w * 0.055, h * 0.085, .white.a(0.75)); g.oval(-w * 0.2, -h * 0.1, w * 0.035, h * 0.055, .white.a(0.6))
        }
    }

    /// 苍劲花枝：沿贝塞尔主干分叉，返回所有落花点
    static func branch(_ g: CGContext, from a: CGPoint, ctrl q: CGPoint, to b: CGPoint, width: CGFloat, _ c: NSColor, seed: UInt64, twigs: Int, twigLen: CGFloat, down: CGFloat = 0) -> [CGPoint] {
        var rng = Seeded(seed)
        func bez(_ t: CGFloat) -> CGPoint { P((1 - t) * (1 - t) * a.x + 2 * (1 - t) * t * q.x + t * t * b.x, (1 - t) * (1 - t) * a.y + 2 * (1 - t) * t * q.y + t * t * b.y) }
        var pts: [CGPoint] = []
        let n = 40
        for i in 0..<n {
            let t0 = CGFloat(i) / CGFloat(n), t1 = CGFloat(i + 1) / CGFloat(n)
            let w = width * (1 - t0 * 0.82) * (1 + 0.10 * sin(t0 * 31))
            g.line(bez(t0), bez(t1), c, w)
            g.line(P(bez(t0).x, bez(t0).y + w * 0.24), P(bez(t1).x, bez(t1).y + w * 0.24), c.mix(.white, 0.22).a(0.55), w * 0.22)
        }
        for k in 0..<twigs {
            let t = 0.12 + 0.86 * CGFloat(k) / CGFloat(max(1, twigs - 1))
            let s = bez(t), d = bez(min(1, t + 0.02)), e = bez(max(0, t - 0.02))
            let dirA = atan2(d.y - e.y, d.x - e.x)
            let side: CGFloat = k % 2 == 0 ? 1 : -1
            let ang = dirA + side * rng.r(0.45, 1.0) - down * 0.3
            let L = twigLen * rng.r(0.55, 1.1) * (1 - t * 0.35)
            let m = P(s.x + cos(ang) * L * 0.5 + rng.r(-3, 3), s.y + sin(ang) * L * 0.5 + rng.r(-3, 3))
            let f = P(s.x + cos(ang - side * 0.22) * L, s.y + sin(ang - side * 0.22) * L)
            g.curve(s, m, f, c, max(0.9, width * 0.30 * (1 - t * 0.5)))
            pts.append(f); pts.append(m)
            let ang2 = ang + side * 0.7
            let f2 = P(m.x + cos(ang2) * L * 0.42, m.y + sin(ang2) * L * 0.42)
            g.line(m, f2, c, max(0.7, width * 0.18)); pts.append(f2)
            if k % 2 == 0 { pts.append(s) }
        }
        pts.append(b)
        return pts
    }

    static func lantern(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: NSColor, char: String? = nil) {   // s = 灯身宽；中心在 x,y
        let gold = Art.gold
        let p = CGPath(ellipseIn: CGRect(x: x - s / 2, y: y - s * 0.40, width: s, height: s * 0.80), transform: nil)
        g.clipped(p) {
            g.radial(x, y, s * 0.6, [c.mix(C(1, 0.86, 0.46), 0.62), c, c.mix(.black, 0.26)], [0, 0.55, 1])
            for k in [0.28, 0.62] as [CGFloat] { g.addEllipse(in: CGRect(x: x - s * k / 2, y: y - s * 0.4, width: s * k, height: s * 0.8)) }
            g.setStrokeColor(gold.a(0.55).cgColor); g.setLineWidth(max(0.35, s * 0.022)); g.strokePath()
        }
        g.box(x, y + s * 0.41, s * 0.46, s * 0.10, s * 0.03, gold); g.box(x, y - s * 0.41, s * 0.46, s * 0.10, s * 0.03, gold)
        for k in [-0.12, -0.04, 0.04, 0.12] as [CGFloat] { g.line(P(x + s * k, y - s * 0.46), P(x + s * k * 1.25, y - s * 0.80), c.mix(gold, 0.3), max(0.5, s * 0.045)) }
        g.oval(x, y - s * 0.50, s * 0.12, s * 0.10, gold)
        if let ch = char { g.text(ch, x, y, s * 0.46, C(1, 0.90, 0.52)) }
    }

    static func cloud(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: NSColor, _ line: NSColor) {   // 祥云
        for (dx, dy, r) in [(-0.62, -0.02, 0.26), (-0.30, 0.10, 0.36), (0.08, 0.16, 0.42), (0.44, 0.04, 0.32), (0.74, -0.06, 0.2)] as [(CGFloat, CGFloat, CGFloat)] {
            g.oval(x + dx * s, y + dy * s, r * 2 * s * 0.78, r * 1.5 * s * 0.78, c)
        }
        g.box(x + s * 0.02, y - s * 0.12, s * 1.72, s * 0.22, s * 0.11, c)
        for (dx, dy, r) in [(-0.30, 0.06, 0.16), (0.10, 0.12, 0.20), (0.46, 0.0, 0.13)] as [(CGFloat, CGFloat, CGFloat)] {
            let p = CGMutablePath()
            p.addArc(center: P(x + dx * s, y + dy * s), radius: r * s, startAngle: -0.4, endAngle: 3.9, clockwise: false)
            p.addArc(center: P(x + dx * s - r * s * 0.20, y + dy * s), radius: r * s * 0.5, startAngle: 3.6, endAngle: 0.6, clockwise: true)
            g.stroke(p, line, max(0.6, s * 0.03))
        }
    }

    // MARK: 飘落物纹理

    static func fallTextures(_ s: Season) -> [SKTexture] {
        switch s.base {
        case .spring:
            return [C(1.0, 0.70, 0.79), C(1.0, 0.84, 0.89), C(0.96, 0.52, 0.66)].enumerated().map { i, c in
                tex("petal\(i)", 32, 32, scale: 2) { g in
                    g.at(16, 3, rot: [0, 0.1, -0.1][i]) {
                        let p = petalPath(24, 26)
                        g.clipped(p) { g.linear(.zero, P(0, 26), [C(0.90, 0.34, 0.52), c, c.mix(.white, 0.5)], [0, 0.4, 1]) }
                        g.curve(P(0, 3), P(2, 12), P(0, 20), .white.a(0.4), 0.7)
                    }
                }
            }
        case .summer:
            return [C(0.98, 0.56, 0.72), C(1.0, 0.80, 0.86)].enumerated().map { i, c in
                tex("lpetal\(i)", 32, 32, scale: 2) { g in
                    g.at(16, 2) {
                        let p = lotusPetalPath(26, 28)
                        g.clipped(p) { g.linear(.zero, P(0, 28), [C(1, 0.97, 0.92), c.mix(.white, 0.35), c], [0, 0.5, 1]) }
                        for k in [-3, 0, 3] as [CGFloat] { g.curve(P(0, 3), P(k * 1.6, 14), P(k * 0.4, 25), c.mix(C(0.8, 0.2, 0.4), 0.2).a(0.35), 0.5) }
                    }
                }
            } + [tex("duck", 32, 32, scale: 2) { leaf($0, 3, 16, 26, 11, rot: 0, C(0.48, 0.74, 0.36)) }]
        case .autumn:
            return [C(0.88, 0.24, 0.12), C(0.96, 0.50, 0.14), C(0.80, 0.34, 0.12)].enumerated().map { i, c in
                tex("maple\(i)", 32, 32, scale: 2) { maple($0, 16, 16.5, 15, rot: 0, c) }
            } + [tex("ginkgo", 32, 32, scale: 2) { ginkgo($0, 16, 16, 15, rot: 0, C(0.98, 0.80, 0.24)) }]
        default: return []
        }
    }

    static func sparkTextures(_ s: Season) -> [SKTexture] {
        switch s.base {
        case .spring:
            return [tex("bloomA", 48, 48, scale: 2) { blossom($0, 24, 24, 22, outer: C(1.0, 0.78, 0.85), inner: C(0.92, 0.36, 0.54)) },
                    tex("bloomB", 48, 48, scale: 2) { blossom($0, 24, 24, 22, rot: 0.4, outer: C(1.0, 0.93, 0.95), inner: C(0.96, 0.56, 0.68)) }]
        case .autumn:
            return [tex("osman", 32, 32, scale: 2) { g in
                for i in 0..<4 { g.at(16, 16, rot: CGFloat(i) * .pi / 2) { g.oval(0, 7.5, 10, 13, C(1.0, 0.80, 0.26)); g.oval(0, 7, 4, 8, C(1.0, 0.92, 0.56)) } }
                g.oval(16, 16, 5, 5, C(0.94, 0.56, 0.12))
            }]
        case .winter:
            return [tex("plumPetal", 32, 32, scale: 2) { g in
                g.oval(16, 16, 24, 22, C(0.90, 0.20, 0.30)); g.oval(14, 19, 14, 11, C(1.0, 0.46, 0.50)); g.oval(16, 8, 8, 5, C(0.64, 0.08, 0.18))
            }]
        default: return []
        }
    }

    static var fireflyTexture: SKTexture {
        tex("firefly", 48, 48, scale: 2) { g in
            g.radial(24, 24, 24, [C(0.98, 1.0, 0.72), C(0.86, 1.0, 0.36, 0.62), C(0.66, 0.96, 0.24, 0.18), C(0.6, 0.9, 0.2, 0)], [0, 0.16, 0.45, 1])
            g.oval(24, 24, 7, 7, C(1, 1, 0.90))
        }
    }
    static var rainTexture: SKTexture {
        tex("rain", 6, 48, scale: 2) { g in
            let p = CGPath(roundedRect: CGRect(x: 2, y: 1, width: 2, height: 46), cornerWidth: 1, cornerHeight: 1, transform: nil)
            g.clipped(p) { g.linear(P(3, 0), P(3, 48), [C(0.80, 0.95, 1.0, 0.95), C(0.66, 0.88, 1.0, 0.1)]) }
        }
    }

    // MARK: 滚球（body 不转，specks 随滚动旋转）

    static func ballTextures(_ s: Season) -> (SKTexture, SKTexture)? {
        func sphere(_ key: String, _ hi: NSColor, _ mid: NSColor, _ lo: NSColor) -> SKTexture {
            tex(key, 64, 64, scale: 2) { g in
                g.clipped(CGPath(ellipseIn: CGRect(x: 0.5, y: 0.5, width: 63, height: 63), transform: nil)) { g.radial(25, 41, 46, [hi, mid, lo], [0, 0.5, 1]) }
            }
        }
        let clip = CGPath(ellipseIn: CGRect(x: 1, y: 1, width: 62, height: 62), transform: nil)
        switch s.base {
        case .spring:
            return (sphere("ballSp", C(1, 0.92, 0.94), C(0.98, 0.70, 0.79), C(0.80, 0.36, 0.52)), tex("speckSp", 64, 64, scale: 2) { g in
                var r = Seeded(7)
                g.clipped(clip) {
                    for i in 0..<30 {
                        let a = r.r(0, 6.28), d = 30 * sqrt(r.next()), k = i % 3
                        blossom(g, 32 + cos(a) * d, 32 + sin(a) * d, r.r(5, 8), rot: r.r(0, 6), outer: [C(1, 0.80, 0.87), C(1, 0.93, 0.95), C(0.98, 0.60, 0.73)][k], inner: C(0.90, 0.36, 0.54))
                    }
                    for _ in 0..<7 { leaf(g, r.r(8, 56), r.r(8, 56), 8, 4, rot: r.r(0, 6), C(0.52, 0.74, 0.38)) }
                }
            })
        case .summer:
            return (sphere("ballSu", C(0.62, 0.86, 0.46), C(0.34, 0.68, 0.34), C(0.12, 0.38, 0.22)), tex("speckSu", 64, 64, scale: 2) { g in
                g.clipped(clip) {
                    for k in -3...3 {
                        let p = CGMutablePath(); let cx = 32 + CGFloat(k) * 10.5
                        p.move(to: P(32 + CGFloat(k) * 3, 66))
                        for j in 0...16 { let t = CGFloat(j) / 16; let bul = sin(t * .pi); p.addLine(to: P(32 + (cx - 32) * (0.28 + 0.72 * bul) + (j % 2 == 0 ? 1.5 : -1.5), 64 - t * 64)) }
                        g.stroke(p, C(0.07, 0.30, 0.16, 0.85), 3.4)
                    }
                    g.oval(32, 61, 9, 4, C(0.74, 0.80, 0.42))
                }
            })
        case .autumn:
            return (sphere("ballAu", C(1.0, 0.84, 0.44), C(0.92, 0.56, 0.18), C(0.56, 0.24, 0.08)), tex("speckAu", 64, 64, scale: 2) { g in
                var r = Seeded(21)
                g.clipped(clip) {
                    for i in 0..<26 {
                        let a = r.r(0, 6.28), d = 29 * sqrt(r.next()), x = 32 + cos(a) * d, y = 32 + sin(a) * d
                        if i % 4 == 0 { ginkgo(g, x, y, r.r(7, 9), rot: r.r(0, 6), C(0.99, 0.82, 0.28)) }
                        else { maple(g, x, y, r.r(7, 10), rot: r.r(0, 6), [C(0.86, 0.24, 0.12), C(0.95, 0.48, 0.14), C(0.76, 0.36, 0.12)][i % 3]) }
                    }
                }
            })
        default: return nil
        }
    }

    // MARK: 顶部挂饰

    static func ornament(_ s: Season, _ c: NSColor, idx: Int) -> SKTexture {
        let key = "orn\(s.rawValue)-\(c.description)-\(idx % 4)"
        return tex(key, 18, 28, scale: 3) { g in     // 挂点在 (9, 27)
            g.line(P(9, 28), P(9, 22), C(0.5, 0.36, 0.2), 0.7)
            switch s.base {
            case .spring:
                if idx % 4 == 3 {                    // 垂柳叶
                    for (k, a) in [-1.9, -1.57, -1.24].enumerated() { leaf(g, 9, 24, 13 + CGFloat(k % 2) * 4, 4, rot: CGFloat(a), C(0.56, 0.78, 0.38)) }
                } else {
                    leaf(g, 9, 21, 8, 4, rot: -0.5, C(0.52, 0.74, 0.36)); leaf(g, 9, 21, 8, 4, rot: .pi + 0.5, C(0.46, 0.68, 0.32))
                    blossom(g, 9, 15, 7.6, rot: CGFloat(idx) * 0.6, outer: c.mix(.white, 0.30), inner: c.mix(C(0.8, 0.12, 0.3), 0.3))
                    g.line(P(9, 8), P(9, 3), c.mix(.white, 0.2), 0.8); g.oval(9, 2.6, 2.6, 2.6, gold)
                }
            case .summer:
                lotusLeaf(g, 9, 9.5, 15, 5.5); lotus(g, 9, 9, 10.5, c)
                g.oval(9, 13.5, 3.4, 4.2, C(1, 0.96, 0.66)); g.line(P(9, 7), P(9, 2.5), C(0.46, 0.72, 0.42), 0.8)
            case .autumn:
                if idx % 2 == 0 { lantern(g, 9, 15.5, 14, c) } else {   // 六角宫灯
                    let p = CGMutablePath(); p.move(to: P(5, 21)); p.addLine(to: P(13, 21)); p.addLine(to: P(16, 15)); p.addLine(to: P(13, 9)); p.addLine(to: P(5, 9)); p.addLine(to: P(2, 15)); p.closeSubpath()
                    g.clipped(p) { g.radial(9, 15, 8, [C(1, 0.94, 0.66), c.mix(C(1, 0.9, 0.6), 0.2)]) }
                    g.stroke(p, C(0.52, 0.16, 0.08), 1.0); g.line(P(6.6, 9), P(6.6, 21), C(0.52, 0.16, 0.08), 0.6); g.line(P(11.4, 9), P(11.4, 21), C(0.52, 0.16, 0.08), 0.6)
                    for k in [5.0, 9, 13] as [CGFloat] { g.line(P(k, 9), P(k, 4), red, 0.8) }
                }
            default:
                if idx % 4 == 3 {                    // 小鞭炮
                    for k in 0..<4 { let y = 20 - CGFloat(k) * 4.6
                        g.at(7, y, rot: 0.5) { g.box(0, 0, 3, 5.4, 0.8, red); g.box(0, 2.2, 3, 1, 0.3, gold) }
                        g.at(11.4, y - 1.6, rot: -0.5) { g.box(0, 0, 3, 5.4, 0.8, red); g.box(0, 2.2, 3, 1, 0.3, gold) } }
                } else { lantern(g, 9, 15.5, 14.5, c) }
            }
        }
    }

    // MARK: 树（根在底边中点，约 56×78）

    static func tree(_ s: Season, phase: Double) -> SKNode {
        let root = SKNode()
        let spr: SKSpriteNode
        switch s.base {
        case .spring:
            spr = sprite("treeSp", 84, 92, scale: 4, anchor: P(0.5, 0), z: 0.5) { g in
                let bark = C(0.40, 0.24, 0.18); var r = Seeded(3)
                g.oval(42, 3, 44, 6, C(0.46, 0.66, 0.34, 0.9))
                for k in 0..<9 { g.line(P(24 + CGFloat(k) * 4.4, 3), P(22 + CGFloat(k) * 4.8, 8 + CGFloat(k % 3) * 2), C(0.50, 0.74, 0.36), 1.1) }
                let tr = CGMutablePath(); tr.move(to: P(37, 2)); tr.addCurve(to: P(39, 42), control1: P(40, 14), control2: P(33, 28)); tr.addLine(to: P(45, 42)); tr.addCurve(to: P(48, 2), control1: P(41, 28), control2: P(47, 14)); tr.closeSubpath()
                g.fill(tr, bark); g.curve(P(40, 6), P(41, 20), P(39, 36), bark.mix(.white, 0.25), 1)
                for (q, e, w) in [(P(30, 46), P(17, 52), 3.4), (P(52, 46), P(67, 54), 3.4), (P(40, 56), P(34, 72), 3), (P(46, 54), P(54, 72), 2.8)] as [(CGPoint, CGPoint, CGFloat)] { g.curve(P(42, 38), q, e, bark, w) }
                for (cx, cy, w, h) in [(20, 52, 34, 24), (64, 53, 34, 25), (42, 58, 44, 30), (32, 72, 30, 22), (54, 72, 32, 24), (43, 80, 24, 16)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                    g.oval(cx, cy - 2, w, h, C(0.90, 0.46, 0.60, 0.75)); g.oval(cx, cy + 1, w * 0.92, h * 0.86, C(0.99, 0.68, 0.78, 0.9))
                }
                for i in 0..<86 {
                    let l = [(20, 52, 17, 12), (64, 53, 17, 12), (42, 60, 22, 16), (32, 72, 15, 11), (54, 72, 16, 12), (43, 80, 12, 8)][i % 6] as (CGFloat, CGFloat, CGFloat, CGFloat)
                    let a = r.r(0, 6.28), d = sqrt(r.next())
                    let k = r.next()
                    blossom(g, l.0 + cos(a) * d * l.2, l.1 + sin(a) * d * l.3, r.r(2.6, 4.4), rot: a, outer: k < 0.4 ? C(1, 0.94, 0.96) : (k < 0.8 ? C(1, 0.80, 0.87) : C(0.98, 0.58, 0.71)), inner: C(0.90, 0.32, 0.50))
                }
                for _ in 0..<9 { leaf(g, r.r(12, 70), r.r(48, 82), 5, 2.6, rot: r.r(0, 6), C(0.60, 0.80, 0.40)) }
            }
        case .summer:
            spr = sprite("treeSu", 84, 92, scale: 4, anchor: P(0.5, 0), z: 0.5) { g in
                let st = C(0.34, 0.58, 0.32)
                g.oval(42, 4, 78, 9, C(0.42, 0.76, 0.82, 0.55)); g.oval(42, 4.6, 56, 5, C(0.78, 0.95, 0.98, 0.5))
                for (q, e) in [(P(34, 24), P(22, 36)), (P(48, 26), P(64, 44)), (P(42, 36), P(44, 62)), (P(36, 34), P(28, 60)), (P(52, 26), P(58, 24))] as [(CGPoint, CGPoint)] { g.curve(P(42, 4), q, e, st, 1.9) }
                lotusLeaf(g, 60, 24, 34, 15, C(0.22, 0.54, 0.34), tilt: -0.08); lotusLeaf(g, 20, 36, 38, 17, C(0.28, 0.62, 0.38), tilt: 0.12)
                lotusLeaf(g, 64, 46, 34, 15, C(0.34, 0.68, 0.40), tilt: -0.14); lotusLeaf(g, 24, 12, 34, 11, C(0.24, 0.58, 0.36)); lotusLeaf(g, 58, 8, 36, 10, C(0.28, 0.62, 0.38))
                lotus(g, 44, 60, 22); lotus(g, 40, 12, 15, C(0.99, 0.70, 0.80))
                g.curve(P(27, 50), P(27, 58), P(28, 64), st, 1.8)                         // 花苞
                g.at(28, 62) { let p = lotusPetalPath(11, 17); g.clipped(p) { g.linear(.zero, P(0, 17), [C(0.86, 0.94, 0.76), C(0.98, 0.52, 0.68)]) } }
                g.curve(P(64, 50), P(67, 62), P(66, 68), st, 1.8)                         // 莲蓬
                let pod = CGMutablePath(); pod.move(to: P(59, 74)); pod.addQuadCurve(to: P(66, 65), control: P(61, 66)); pod.addQuadCurve(to: P(73, 74), control: P(71, 66)); pod.closeSubpath()
                g.fill(pod, C(0.56, 0.74, 0.36)); g.oval(66, 74, 14, 5, C(0.70, 0.84, 0.46)); for k in [-4, -1.3, 1.6, 4.2] as [CGFloat] { g.oval(66 + k, 74 + (abs(k) < 2 ? 1 : 0), 1.8, 1.3, C(0.32, 0.46, 0.20)) }
            }
        case .autumn:
            spr = sprite("treeAu", 84, 92, scale: 4, anchor: P(0.5, 0), z: 0.5) { g in
                let bark = C(0.36, 0.22, 0.15); var r = Seeded(11)
                g.oval(42, 3, 50, 6, C(0.82, 0.50, 0.20, 0.85))
                let tr = CGMutablePath(); tr.move(to: P(36, 2)); tr.addCurve(to: P(40, 44), control1: P(41, 14), control2: P(38, 28)); tr.addLine(to: P(45, 44)); tr.addCurve(to: P(49, 2), control1: P(45, 28), control2: P(44, 14)); tr.closeSubpath()
                g.fill(tr, bark)
                for (q, e) in [(P(32, 44), P(19, 50)), (P(52, 46), P(66, 52)), (P(40, 56), P(34, 72)), (P(46, 54), P(54, 70))] as [(CGPoint, CGPoint)] { g.curve(P(42, 36), q, e, bark, 3) }
                let blobs: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(20, 50, 17, 12), (64, 52, 17, 13), (42, 58, 23, 16), (30, 70, 16, 12), (54, 71, 17, 12), (42, 80, 13, 8)]
                for b in blobs { g.oval(b.0, b.1 - 2, b.2 * 2, b.3 * 2, C(0.62, 0.22, 0.10, 0.9)); g.oval(b.0 + 1, b.1 + 1, b.2 * 1.8, b.3 * 1.7, C(0.90, 0.46, 0.14)) }
                let cols = [C(0.84, 0.22, 0.12), C(0.95, 0.46, 0.14), C(0.99, 0.70, 0.22), C(0.90, 0.34, 0.12)]
                for i in 0..<170 { let b = blobs[i % 6], a = r.r(0, 6.28), d = sqrt(r.next()); maple(g, b.0 + cos(a) * d * b.2, b.1 + sin(a) * d * b.3, r.r(3.2, 5.2), rot: r.r(-2, 2), cols[Int(r.next() * 3.99)]) }
                for (x, y, w) in [(18, 8, 17), (64, 7, 14)] as [(CGFloat, CGFloat, CGFloat)] {       // 南瓜
                    for k in [-0.28, 0.28, -0.12, 0.12, 0] as [CGFloat] { g.oval(x + w * k, y, w * 0.5, w * 0.72, C(0.95, 0.52 + abs(k) * -0.3, 0.14)) }
                    g.box(x + 0.6, y + w * 0.42, 2.2, 4, 1, C(0.40, 0.50, 0.22))
                }
                for _ in 0..<6 { maple(g, r.r(16, 68), r.r(2, 5), 3.4, rot: r.r(0, 6), cols[Int(r.next() * 3.99)]) }
            }
        default:
            let snowy = !s.theme.noSnow
            spr = sprite(snowy ? "treeWi" : "treeWiL", 84, 92, scale: 4, anchor: P(0.5, 0), z: 0.5) { g in
                let bark = C(0.28, 0.18, 0.17); var r = Seeded(9)
                if snowy { g.oval(42, 4, 56, 9, .white); g.oval(42, 2.6, 52, 5, C(0.80, 0.86, 0.96)) } else {        // 元宵：树下一堆彩纸
                    g.oval(42, 4, 56, 9, s.theme.pileBody.a(1)); g.oval(42, 2.6, 52, 5, s.theme.pileShade.a(1)); var q = Seeded(4)
                    for i in 0..<26 { g.at(q.r(18, 66), q.r(2, 8), rot: q.r(0, 6)) { g.box(0, 0, 2.2, 3.4, 0.4, [C(1, 0.82, 0.26), C(0.30, 0.72, 0.50), C(1, 0.96, 0.90), C(0.36, 0.56, 0.96)][i % 4]) } }
                }
                g.saveGState(); g.setStrokeColor(bark.cgColor)
                let t = CGMutablePath(); t.move(to: P(38, 4)); t.addCurve(to: P(36, 48), control1: P(50, 20), control2: P(24, 30)); t.addLine(to: P(42, 49)); t.addCurve(to: P(49, 4), control1: P(33, 32), control2: P(58, 20)); t.closeSubpath()
                g.fill(t, bark); g.restoreGState()
                g.translateBy(x: 5, y: 2); g.scaleBy(x: 0.88, y: 0.88)
                var pts: [CGPoint] = []
                pts += branch(g, from: P(38, 44), ctrl: P(30, 66), to: P(12, 66), width: 5, bark, seed: 5, twigs: 5, twigLen: 14)
                pts += branch(g, from: P(39, 42), ctrl: P(50, 56), to: P(74, 58), width: 5, bark, seed: 8, twigs: 6, twigLen: 14)
                pts += branch(g, from: P(38, 46), ctrl: P(42, 70), to: P(52, 84), width: 4.4, bark, seed: 13, twigs: 5, twigLen: 13)
                for (a, q, b) in [(P(32, 60), P(24, 68), P(13, 68)), (P(44, 51), P(56, 58), P(72, 60)), (P(40, 62), P(43, 74), P(50, 83))] as [(CGPoint, CGPoint, CGPoint)] where snowy { g.curve(a, q, b, .white.a(0.92), 2) }
                for p in pts { for _ in 0..<2 { blossom(g, p.x + r.r(-3, 3), p.y + r.r(-3, 3), r.r(2.8, 4.4), rot: r.r(0, 6), outer: r.next() < 0.75 ? C(0.93, 0.22, 0.30) : C(1, 0.60, 0.64), inner: C(0.66, 0.06, 0.16), core: C(1, 0.86, 0.40)) } }
                lantern(g, 66, 42, 13, red, char: "福"); g.line(P(66, 48), P(66, 57), gold, 0.8)
                lantern(g, 16, 50, 11, red); g.line(P(16, 55), P(16, 65), gold, 0.8)
                g.box(54, 9, 12, 9, 1.5, red); g.box(54, 9, 2, 9, 0, gold); g.box(54, 10, 12, 1.8, 0, gold)
            }
            for p in [P(24, 42), P(-26, 50)] {
                let gl = glow(30, C(1, 0.5, 0.26), 0.35, at: p, z: 0.6); root.addChild(gl)
                gl.run(.repeatForever(.sequence([.fadeAlpha(to: 0.16, duration: 1.2 + phase * 0.1), .fadeAlpha(to: 0.46, duration: 1.2)])))
            }
        }
        root.addChild(spr)
        spr.run(.sequence([.wait(forDuration: phase), .repeatForever(.sequence([.rotate(toAngle: 0.016, duration: 2.1), .rotate(toAngle: -0.016, duration: 2.1)]))]))
        return root
    }

    // MARK: 礼物（香囊 / 粽子 / 月饼 / 福袋红包），返回节点与半高

    static func gift(_ s: Season, style: Int) -> (SKNode, CGFloat) {
        let k = style % 4, n = SKNode()
        let spr = sprite("gift\(s.rawValue)-\(k)", 28, 28, scale: 4) { g in
            switch s.base {
            case .spring:
                let c = [C(0.94, 0.42, 0.56), C(0.46, 0.70, 0.44), C(0.98, 0.76, 0.34), C(0.58, 0.52, 0.86)][k]
                g.line(P(14, 22), P(14, 28), gold, 0.9)
                let p = CGMutablePath(); p.move(to: P(11, 21)); p.addCurve(to: P(14, 5), control1: P(0, 15), control2: P(4, 5)); p.addCurve(to: P(17, 21), control1: P(24, 5), control2: P(28, 15)); p.closeSubpath()
                g.clipped(p) { g.radial(11, 15, 15, [c.mix(.white, 0.35), c, c.mix(.black, 0.2)]) }
                g.box(14, 21, 10, 2.2, 1, gold); g.at(14, 23) { g.oval(-3, 1.4, 6, 4, c.mix(.white, 0.3), rot: 0.5); g.oval(3, 1.4, 6, 4, c.mix(.white, 0.3), rot: -0.5) }
                blossom(g, 14, 12.6, 5, outer: .white, inner: c); for x in [12.0, 14, 16] as [CGFloat] { g.line(P(x, 5), P(x, 1), gold, 0.9) }
            case .summer:
                let c = [C(0.34, 0.58, 0.28), C(0.44, 0.66, 0.32), C(0.28, 0.50, 0.32), C(0.50, 0.62, 0.26)][k]
                let p = CGMutablePath(); p.move(to: P(14, 24)); p.addQuadCurve(to: P(25, 6), control: P(21, 15)); p.addQuadCurve(to: P(3, 6), control: P(14, 2)); p.addQuadCurve(to: P(14, 24), control: P(7, 15)); p.closeSubpath()
                g.clipped(p) { g.linear(P(2, 4), P(26, 22), [c.mix(.black, 0.2), c, c.mix(.white, 0.28)]); for i in 0..<7 { g.line(P(14, 25), P(2 + CGFloat(i) * 4, 3), c.mix(.black, 0.25).a(0.5), 0.6) } }
                let q = CGMutablePath(); q.move(to: P(14, 24)); q.addLine(to: P(17, 4.4)); q.addLine(to: P(25, 6)); q.addQuadCurve(to: P(14, 24), control: P(21, 15)); g.fill(q, c.mix(.black, 0.18).a(0.6))
                let t = [red, gold, C(0.98, 0.96, 0.9), C(0.95, 0.45, 0.6)][k]
                g.curve(P(6.4, 12), P(14, 9), P(21.6, 12), t, 1.4); g.line(P(9, 16.6), P(16.6, 4.6), t, 1.2)
                g.oval(11, 12.6, 5, 3, t, rot: 0.6); g.oval(16, 12.6, 5, 3, t, rot: -0.6); g.oval(13.6, 11.6, 2.4, 2.4, t.mix(.black, 0.2))
            case .autumn:
                let c = [C(0.86, 0.55, 0.22), C(0.78, 0.44, 0.18), C(0.92, 0.66, 0.32), C(0.96, 0.82, 0.70)][k]
                let p = CGMutablePath(); for i in 0...48 { let a = CGFloat(i) / 48 * .pi * 2; let r = 11.6 + 0.9 * cos(a * 12); let q = P(14 + cos(a) * r, 14 + sin(a) * r); if i == 0 { p.move(to: q) } else { p.addLine(to: q) } }; p.closeSubpath()
                g.saveGState(); g.translateBy(x: 0, y: -1.4); g.fill(p, c.mix(.black, 0.35)); g.restoreGState()
                g.clipped(p) { g.radial(11, 17, 17, [c.mix(.white, 0.35), c, c.mix(.black, 0.18)]) }
                g.addEllipse(in: CGRect(x: 5.6, y: 5.6, width: 16.8, height: 16.8)); g.setStrokeColor(c.mix(.black, 0.38).cgColor); g.setLineWidth(0.9); g.strokePath()
                g.text(["月", "桂", "圆", "福"][k], 14, 14.2, 11, c.mix(.black, 0.5))
            default:
                if k % 2 == 0 {                                   // 红包
                    g.box(14, 14, 16, 22, 2, k == 0 ? red : C(0.76, 0.10, 0.16)); g.oval(14, 25, 20, 9, (k == 0 ? red : C(0.76, 0.10, 0.16)).mix(.black, 0.18))
                    g.box(14, 1, 28, 4, 0, .clear); g.oval(14, 20.6, 6, 6, gold); g.text("福", 14, 11, 10, gold)
                    g.addPath(CGPath(roundedRect: CGRect(x: 7, y: 4, width: 14, height: 20), cornerWidth: 1.4, cornerHeight: 1.4, transform: nil)); g.setStrokeColor(gold.a(0.6).cgColor); g.setLineWidth(0.6); g.strokePath()
                } else {                                          // 福袋
                    let c = k == 1 ? red : C(0.96, 0.72, 0.24), t = k == 1 ? gold : red
                    let p = CGMutablePath(); p.move(to: P(10, 20)); p.addCurve(to: P(14, 2.5), control1: P(-2, 12), control2: P(2, 2.5)); p.addCurve(to: P(18, 20), control1: P(26, 2.5), control2: P(30, 12)); p.closeSubpath()
                    g.clipped(p) { g.radial(11, 13, 16, [c.mix(.white, 0.28), c, c.mix(.black, 0.2)]) }
                    let m = CGMutablePath(); m.move(to: P(10, 20)); m.addLine(to: P(7, 26)); m.addLine(to: P(11, 24.6)); m.addLine(to: P(14, 27)); m.addLine(to: P(17, 24.6)); m.addLine(to: P(21, 26)); m.addLine(to: P(18, 20)); m.closeSubpath(); g.fill(m, c)
                    g.box(14, 20.2, 10, 2.2, 1, t); g.text("福", 14, 11, 11, t)
                }
            }
        }
        n.addChild(spr)
        return (n, s.base == .autumn ? 11.5 : 12)
    }
}
