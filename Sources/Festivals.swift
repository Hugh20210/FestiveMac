import Cocoa
import SpriteKit

// MARK: - 节日专属元素：飘落的节日小物、角落景物、节日飞行彩蛋
// 节日主题借用所属季节的整套美术（见 Season.base），这里只画节日独有的部分。

extension Art {
    nonisolated static func starPath(_ x: CGFloat, _ y: CGFloat, _ R: CGFloat, _ r: CGFloat, rot: CGFloat = 0) -> CGPath {
        let p = CGMutablePath()
        for i in 0..<10 {
            let a = CGFloat.pi / 2 + rot + CGFloat(i) * .pi / 5, d = i % 2 == 0 ? R : r
            let q = P(x + cos(a) * d, y + sin(a) * d)
            i == 0 ? p.move(to: q) : p.addLine(to: q)
        }
        p.closeSubpath(); return p
    }

    // MARK: 节日小物件（各自绘制，供飘落物与面板卡片使用）

    static func hongbao(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        g.box(x, y, s * 0.72, s, s * 0.08, C(0.88, 0.12, 0.12))
        let f = CGMutablePath(); f.move(to: P(x - s * 0.36, y + s * 0.5)); f.addQuadCurve(to: P(x + s * 0.36, y + s * 0.5), control: P(x, y + s * 0.02)); f.closeSubpath()
        g.fill(f, C(0.74, 0.06, 0.08)); g.oval(x, y + s * 0.18, s * 0.26, s * 0.26, gold); g.text("福", x, y - s * 0.20, s * 0.34, gold)
    }
    static func fuDiamond(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, upside: Bool = true) {
        g.at(x, y, rot: .pi / 4) { g.box(0, 0, s * 0.72, s * 0.72, s * 0.04, C(0.86, 0.10, 0.12)); g.box(0, 0, s * 0.62, s * 0.62, s * 0.02, C(0.80, 0.08, 0.10)) }
        g.at(x, y, rot: upside ? .pi : 0) { g.text("福", 0, -s * 0.02, s * 0.50, gold) }
    }
    static func yuanbao(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        let p = CGMutablePath(); p.move(to: P(x - s * 0.5, y + s * 0.10)); p.addQuadCurve(to: P(x + s * 0.5, y + s * 0.10), control: P(x, y - s * 0.62)); p.addQuadCurve(to: P(x - s * 0.5, y + s * 0.10), control: P(x, y - s * 0.02)); p.closeSubpath()
        g.clipped(p) { g.linear(P(x, y - s * 0.4), P(x, y + s * 0.1), [C(0.86, 0.56, 0.10), C(1, 0.84, 0.30)]) }
        Chibi.sphere(g, x, y + s * 0.10, s * 0.46, s * 0.36, C(1, 0.82, 0.30))
    }
    static func firecracker(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        for (dx, a) in [(-0.16, 0.25), (0.16, -0.25)] as [(CGFloat, CGFloat)] {
            g.at(x + dx * s, y, rot: a) {
                g.clipped(CGPath(roundedRect: CGRect(x: -s * 0.13, y: -s * 0.38, width: s * 0.26, height: s * 0.76), cornerWidth: 2, cornerHeight: 2, transform: nil)) { g.linear(P(-s * 0.13, 0), P(s * 0.13, 0), [C(0.98, 0.36, 0.28), red, C(0.58, 0.06, 0.08)]) }
                g.box(0, s * 0.30, s * 0.26, s * 0.08, 0.5, gold); g.box(0, -s * 0.30, s * 0.26, s * 0.08, 0.5, gold); g.line(P(0, s * 0.38), P(s * 0.06, s * 0.52), C(0.30, 0.20, 0.10), 1)
            }
        }
    }
    static func tangyuan(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ tint: NSColor = C(1, 0.98, 0.95)) {
        Chibi.sphere(g, x, y, s, s * 0.9, tint); g.oval(x + s * 0.12, y + s * 0.18, s * 0.18, s * 0.12, .white.a(0.9))
    }
    static func dumpling(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        let p = CGMutablePath(); p.move(to: P(x - s * 0.5, y - s * 0.12)); p.addQuadCurve(to: P(x + s * 0.5, y - s * 0.12), control: P(x, y - s * 0.42)); p.addQuadCurve(to: P(x - s * 0.5, y - s * 0.12), control: P(x, y + s * 0.62)); p.closeSubpath()
        g.clipped(p) { g.linear(P(x, y - s * 0.3), P(x, y + s * 0.3), [C(0.94, 0.90, 0.80), C(1, 0.99, 0.95)]) }
        for k in -2...2 { let q = CGFloat(k) * s * 0.13; g.curve(P(x + q, y + s * 0.15 - abs(q) * 0.3), P(x + q + s * 0.04, y + s * 0.05), P(x + q, y - s * 0.02), C(0.80, 0.74, 0.62), 0.9) }
    }
    static func zongzi(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        let p = Chibi.poly([P(x, y + s * 0.5), P(x - s * 0.45, y - s * 0.36), P(x + s * 0.45, y - s * 0.36)])
        g.clipped(p) { g.linear(P(x - s * 0.4, y), P(x + s * 0.4, y), [C(0.30, 0.56, 0.28), C(0.50, 0.74, 0.36), C(0.26, 0.48, 0.24)]); for k in -3...3 { g.line(P(x + CGFloat(k) * s * 0.12, y - s * 0.4), P(x, y + s * 0.5), C(0.20, 0.40, 0.18, 0.5), 0.7) } }
        g.line(P(x - s * 0.30, y - s * 0.06), P(x + s * 0.30, y - s * 0.06), C(0.86, 0.20, 0.18), 1.6); g.line(P(x - s * 0.2, y + s * 0.16), P(x + s * 0.2, y + s * 0.16), C(0.86, 0.20, 0.18), 1.2)
    }
    static func mooncake(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        for i in 0..<12 { let a = CGFloat(i) / 12 * .pi * 2; g.oval(x + cos(a) * s * 0.42, y + sin(a) * s * 0.42, s * 0.24, s * 0.24, C(0.80, 0.50, 0.20)) }
        g.oval(x, y, s * 0.88, s * 0.88, C(0.86, 0.56, 0.22)); g.oval(x, y, s * 0.62, s * 0.62, C(0.94, 0.66, 0.28))
        g.text("月", x, y - s * 0.02, s * 0.38, C(0.66, 0.36, 0.12))
    }
    static func chrysanthemum(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ R: CGFloat, _ c: NSColor) {
        for ring in 0..<3 { let n = 16 - ring * 4, L = R * (1 - CGFloat(ring) * 0.26)
            for i in 0..<n { g.at(x, y, rot: CGFloat(i) / CGFloat(n) * .pi * 2 + CGFloat(ring) * 0.3) { g.oval(L * 0.55, 0, L * 0.9, R * 0.2, c.mix(.black, 0.14 - CGFloat(ring) * 0.06)) } } }
        g.oval(x, y, R * 0.36, R * 0.36, c.mix(C(0.8, 0.4, 0.1), 0.4))
    }
    static func zhuyu(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        leaf(g, x - s * 0.05, y + s * 0.05, s * 0.55, s * 0.22, rot: 2.2, C(0.36, 0.56, 0.28)); leaf(g, x + s * 0.05, y + s * 0.05, s * 0.5, s * 0.2, rot: 0.8, C(0.44, 0.62, 0.30))
        for (dx, dy) in [(-0.14, -0.10), (0.06, -0.16), (0.18, -0.02), (-0.04, 0.04), (0.0, -0.30), (-0.22, -0.26)] as [(CGFloat, CGFloat)] { Chibi.sphere(g, x + dx * s, y + dy * s, s * 0.2, s * 0.2, C(0.88, 0.14, 0.14)) }
    }
    static func ribbon(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: NSColor) {
        let p = CGMutablePath(); p.move(to: P(x - s * 0.45, y - s * 0.3)); p.addCurve(to: P(x + s * 0.45, y + s * 0.3), control1: P(x - s * 0.05, y + s * 0.7), control2: P(x + s * 0.05, y - s * 0.7))
        g.stroke(p, c, s * 0.16)
    }

    /// 节日专属飘落小物：混在当季飘落物里，比例见 SnowScene.dressSeasonFlake
    static func tokenTextures(_ s: Season) -> [SKTexture] {
        func t(_ k: String, _ draw: @escaping (CGContext) -> Void) -> SKTexture { tex("tok-" + k, 32, 32, scale: 2, draw) }
        let star: (CGContext) -> Void = { g in g.fill(starPath(16, 15, 14, 6), C(1, 0.84, 0.30)); g.fill(starPath(16, 15, 8, 3.4), C(1, 0.94, 0.60)) }
        switch s {
        case .springFestival:
            return [t("hb") { hongbao($0, 16, 16, 26) }, t("fu") { fuDiamond($0, 16, 16, 30) }, t("yb") { yuanbao($0, 16, 16, 26) }, t("fc") { firecracker($0, 16, 16, 28) }]
        case .lantern:
            let spark: (NSColor) -> (CGContext) -> Void = { c in { g in g.radial(16, 16, 15, [C(1, 1, 0.9), c, c.a(0)], [0, 0.25, 1]); g.fill(starPath(16, 16, 9, 2.2, rot: 0.3), C(1, 0.98, 0.86)) } }
            return [t("ln") { lantern($0, 16, 15, 20, red) }, t("ln2") { lantern($0, 16, 15, 20, C(1, 0.62, 0.20)) }, t("ln3") { lantern($0, 16, 15, 18, C(1, 0.46, 0.62)) },
                    t("ty") { tangyuan($0, 16, 16, 20) }, t("ty2") { tangyuan($0, 16, 16, 20, C(1, 0.84, 0.88)) },
                    t("spk1", spark(C(1, 0.76, 0.26))), t("spk2", spark(C(1, 0.46, 0.30))), t("spk3", spark(C(1, 0.86, 0.46))),
                    t("conf") { g in for (i, c) in [C(0.95, 0.20, 0.18), C(1, 0.80, 0.24), C(0.30, 0.70, 0.50)].enumerated() { g.at(10 + CGFloat(i) * 6, 12 + CGFloat(i % 2) * 8, rot: CGFloat(i)) { g.box(0, 0, 5, 9, 1, c) } } }]
        case .laba:
            return [t("jujube") { g in g.oval(16, 16, 16, 22, C(0.66, 0.10, 0.10)); g.oval(13, 20, 4, 7, .white.a(0.4)); g.line(P(16, 27), P(17, 30), C(0.4, 0.3, 0.1), 1.2) },
                    t("peanut") { g in g.oval(16, 21, 13, 13, C(0.88, 0.70, 0.44)); g.oval(16, 11, 12, 12, C(0.88, 0.70, 0.44)); for y in [11.0, 21] as [CGFloat] { g.oval(16, y, 7, 7, C(0.80, 0.60, 0.36)) } },
                    t("lotusSeed") { g in Chibi.sphere(g, 16, 16, 16, 16, C(0.98, 0.92, 0.76)); g.oval(16, 22, 3, 3, C(0.70, 0.56, 0.30)) }]
        case .dongzhi:
            return [t("dump") { dumpling($0, 16, 16, 28) }, t("ty") { tangyuan($0, 16, 16, 20) }]
        case .qingming:
            return [t("willow") { leaf($0, 4, 16, 26, 6, rot: 0.3, C(0.56, 0.78, 0.36)) }, t("willow2") { leaf($0, 4, 18, 24, 5, rot: -0.2, C(0.66, 0.84, 0.44)) },
                    t("qingtuan") { g in Chibi.sphere(g, 16, 16, 20, 18, C(0.40, 0.62, 0.30)); g.oval(20, 21, 4, 3, .white.a(0.4)) }]
        case .dragonBoat:
            return [t("zz") { zongzi($0, 16, 16, 26) }, t("ai") { leaf($0, 4, 16, 26, 9, rot: 0.2, C(0.46, 0.60, 0.40)) },
                    t("thread") { g in for (i, c) in [C(0.95, 0.24, 0.20), C(1, 0.82, 0.26), C(0.24, 0.70, 0.40), C(0.36, 0.56, 0.96), .white].enumerated() { g.curve(P(4, 10 + CGFloat(i) * 2.6), P(16, 26 + CGFloat(i) * 2), P(28, 10 + CGFloat(i) * 2.6), c, 1.6) } }]
        case .qixi:
            return [t("star", star), t("feather") { g in leaf(g, 4, 16, 26, 9, rot: 0.25, C(0.10, 0.18, 0.34)); leaf(g, 10, 17.4, 12, 4, rot: 0.25, .white.a(0.9)) },
                    t("heart") { g in let p = CGMutablePath(); p.move(to: P(16, 6)); p.addCurve(to: P(16, 24), control1: P(-2, 18), control2: P(8, 30)); p.addCurve(to: P(16, 6), control1: P(24, 30), control2: P(34, 18)); g.fill(p, C(1, 0.42, 0.58)) }]
        case .midAutumn:
            return [t("mc") { mooncake($0, 16, 16, 24) }, t("ln") { lantern($0, 16, 15, 18, C(1, 0.66, 0.20)) }]
        case .national:
            return [t("star", star), t("rib") { ribbon($0, 16, 16, 28, C(0.92, 0.12, 0.12)) }, t("rib2") { ribbon($0, 16, 16, 28, C(1, 0.80, 0.24)) }, t("ln") { lantern($0, 16, 15, 20, red) }]
        case .xiazhi:
            return [t("melon") { g in let p = CGMutablePath(); p.move(to: P(3, 20)); p.addArc(center: P(16, 20), radius: 13, startAngle: .pi, endAngle: 0, clockwise: true); p.closeSubpath()
                        g.fill(p, C(0.22, 0.56, 0.26)); g.clipped(p) { g.oval(16, 20, 22, 22, C(0.96, 0.30, 0.32)) }; for x in [10.0, 16, 22] as [CGFloat] { g.oval(x, 14 + abs(x - 16) * 0.3, 2, 3, Chibi.ink) } },
                    t("fan") { g in g.line(P(16, 2), P(16, 14), C(0.56, 0.40, 0.22), 2.2); g.oval(16, 21, 22, 20, C(0.90, 0.80, 0.52)); for k in -3...3 { g.line(P(16, 12), P(16 + CGFloat(k) * 3.4, 30), C(0.72, 0.58, 0.32), 0.7) } }]
        case .doubleNinth:
            return [t("chry") { chrysanthemum($0, 16, 16, 13, C(1, 0.82, 0.24)) }, t("chry2") { chrysanthemum($0, 16, 16, 12, C(0.98, 0.62, 0.18)) }, t("zy") { zhuyu($0, 16, 18, 28) }]
        default: return []
        }
    }
}

extension Art {
    /// 不下雪的节日：滚球也换成节日的样子
    static func festivalBallTextures(_ s: Season) -> (SKTexture, SKTexture)? {
        guard s.theme.noSnow else { return nil }
        let clip = CGPath(ellipseIn: CGRect(x: 1, y: 1, width: 62, height: 62), transform: nil)
        return (tex("ballFe\(s.rawValue)", 64, 64, scale: 2) { g in g.clipped(CGPath(ellipseIn: CGRect(x: 0.5, y: 0.5, width: 63, height: 63), transform: nil)) { g.radial(25, 41, 46, [C(1, 0.80, 0.70), s.theme.pileBody.a(1), s.theme.pileShade.a(1)], [0, 0.5, 1]) } },
                tex("speckFe\(s.rawValue)", 64, 64, scale: 2) { g in var r = Seeded(5); g.clipped(clip) { for i in 0..<34 { g.at(r.r(4, 60), r.r(4, 60), rot: r.r(0, 6)) { g.box(0, 0, 5, 8, 1, [C(1, 0.82, 0.26), C(0.30, 0.72, 0.50), C(1, 0.96, 0.90), C(0.36, 0.56, 0.96)][i % 4]) } } } })
    }
}

extension SnowScene {
    /// 节日小物在飘落物中的占比与大小
    func dressFestivalToken(_ f: Flake, burst: Bool) -> Bool {
        let s = Season.current
        let share: CGFloat = s.theme.noSnow ? 1 : s == .springFestival ? 0.40 : (burst ? 0.40 : 0.34)
        guard s.isFestival, !festTexs.isEmpty, CGFloat.random(in: 0...1) < share else { return false }
        f.leafy = true
        f.node.texture = festTexs.randomElement()
        f.node.zRotation = rnd(-0.5, 0.5)
        f.spin = rnd(0.3, 1.2) * (Bool.random() ? 1 : -1)
        f.baseVisualSize = f.size * (s.base == .winter ? 4.2 : 3.0)
        f.vel.dy *= s.base == .winter && !s.theme.noSnow ? 0.62 : s.theme.fallScale
        f.swayAmp *= 1.5
        f.swayFreq = rnd(0.6, 1.3)
        f.baseAlpha = min(1, f.baseAlpha + 0.3)
        return true
    }

    // MARK: 节日角落景物（放在所属季节景致没占用的角落）

    func buildFestivalScenery() {
        let s = Season.current
        guard s.isFestival else { return }
        let W = size.width, H = size.height, k = min(1.15, max(0.7, W / 1920))
        let top = decorTop ?? min(H - 24, menuBarBottom)
        func place(_ key: String, _ w: CGFloat, _ h: CGFloat, left: Bool, up: Bool, x: CGFloat = 0, _ draw: @escaping (CGContext) -> Void) {
            let n = SKNode(), sp = Art.sprite(key, w, h, scale: 2, anchor: CGPoint(x: left ? 0 : 1, y: up ? 1 : 0), draw)
            sp.setScale(k); n.addChild(sp)
            let px = left ? x * k : W - x * k
            n.position = CGPoint(x: px, y: up ? top : 0)
            let l = SKAction.rotate(toAngle: up ? 0.03 : 0.004, duration: 2.6), r = SKAction.rotate(toAngle: up ? -0.03 : -0.004, duration: 2.6)
            l.timingMode = .easeInEaseOut; r.timingMode = .easeInEaseOut; sp.run(.repeatForever(.sequence([l, r])))
            addDecor(n, CGRect(x: left ? px : px - w * k, y: up ? top - h * k : 0, width: w * k, height: h * k))
        }
        let red = Art.red, gold = Art.gold
        func plate(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ c: NSColor = C(0.96, 0.96, 0.98)) {
            g.oval(x, y - 3, w + 6, w * 0.26, .black.a(0.18)); g.oval(x, y, w, w * 0.24, c); g.oval(x, y + 1.6, w * 0.78, w * 0.16, c.mix(C(0.6, 0.7, 0.9), 0.12))
            g.stroke(CGPath(ellipseIn: CGRect(x: x - w * 0.47, y: y - w * 0.11, width: w * 0.94, height: w * 0.22), transform: nil), C(0.24, 0.40, 0.72, 0.7), 1.4)
        }
        func bowl(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ soup: NSColor) {
            let b = CGMutablePath(); b.move(to: P(x - w / 2, y)); b.addQuadCurve(to: P(x + w / 2, y), control: P(x, y - w * 0.9)); b.closeSubpath()
            g.oval(x, y - w * 0.42, w * 0.9, w * 0.12, .black.a(0.18))
            g.clipped(b) { g.linear(P(x - w / 2, 0), P(x + w / 2, 0), [C(0.88, 0.92, 0.98), .white, C(0.80, 0.86, 0.94)]) }
            for i in 0..<5 { g.curve(P(x - w * 0.32 + CGFloat(i) * w * 0.16, y - w * 0.12), P(x - w * 0.28 + CGFloat(i) * w * 0.16, y - w * 0.22), P(x - w * 0.24 + CGFloat(i) * w * 0.16, y - w * 0.12), C(0.22, 0.40, 0.74, 0.7), 1.2) }
            g.oval(x, y, w, w * 0.2, soup); g.stroke(CGPath(ellipseIn: CGRect(x: x - w / 2, y: y - w * 0.1, width: w, height: w * 0.2), transform: nil), C(0.84, 0.88, 0.94), 2)
        }
        func steam(_ g: CGContext, _ x: CGFloat, _ y: CGFloat) { for i in 0..<3 { let dx = CGFloat(i - 1) * 12; g.curve(P(x + dx, y), P(x + dx - 8, y + 18), P(x + dx + 2, y + 34), .white.a(0.45), 2.2) } }

        switch s {
        case .springFestival:
            place("fSF", 320, 170, left: true, up: false, x: 10) { g in
                Art.fuDiamond(g, 70, 98, 124)
                for (x, y, r) in [(190, 26, 34), (232, 24, 32), (212, 52, 32)] as [(CGFloat, CGFloat, CGFloat)] { Chibi.sphere(g, x, y, r, r * 0.92, C(1, 0.56, 0.12)); g.oval(x, y + r * 0.42, 4, 3, C(0.34, 0.50, 0.20)); Art.leaf(g, x + 2, y + r * 0.44, 14, 6, rot: 0.6, C(0.30, 0.56, 0.28)) }
                Art.yuanbao(g, 276, 22, 40); Art.hongbao(g, 150, 30, 40)
            }
        case .lantern:
            place("fLT", 320, 190, left: true, up: false, x: 10) { g in
                // 兔子灯
                g.line(P(92, 190), P(92, 128), C(0.40, 0.26, 0.14), 2.6); g.line(P(92, 128), P(96, 112), C(0.40, 0.26, 0.14), 1.4)
                Chibi.sphere(g, 96, 80, 110, 70, C(1, 0.97, 0.94)); g.oval(96, 80, 120, 80, C(1, 0.5, 0.4, 0.12))
                for x in [126.0, 138] as [CGFloat] { g.oval(x, 120, 12, 36, C(1, 0.96, 0.94), rot: -0.3); g.oval(x, 120, 6, 26, C(0.96, 0.40, 0.46), rot: -0.3) }
                g.oval(134, 90, 8, 8, C(0.86, 0.14, 0.16)); for x in [60.0, 132] as [CGFloat] { g.oval(x, 40, 22, 22, C(0.30, 0.22, 0.20)); g.oval(x, 40, 10, 10, gold) }
                for k in 0..<4 { g.curve(P(60 + CGFloat(k) * 18, 70), P(68 + CGFloat(k) * 18, 84), P(76 + CGFloat(k) * 18, 70), C(0.96, 0.30, 0.36), 2) }
                bowl(g, 240, 52, 96, C(1, 0.98, 0.94)); for (x, y) in [(220, 54), (244, 58), (262, 52), (232, 48)] as [(CGFloat, CGFloat)] { Art.tangyuan(g, CGFloat(x), CGFloat(y), 16) }; steam(g, 240, 66)
            }
        case .laba:
            place("fLB", 300, 160, left: true, up: false, x: 10) { g in
                bowl(g, 110, 66, 140, C(0.62, 0.30, 0.24)); var r = Seeded(4)
                for _ in 0..<26 { let x = r.r(60, 160), y = r.r(60, 72); [{ g.oval(x, y, 9, 6, C(0.66, 0.10, 0.10)) }, { g.oval(x, y, 7, 6, C(0.98, 0.92, 0.76)) }, { g.oval(x, y, 8, 5, C(0.86, 0.66, 0.40)) }][Int(r.next() * 2.99)]() }
                steam(g, 110, 82)
                g.box(240, 56, 70, 100, 16, C(0.80, 0.92, 0.88, 0.55)); for i in 0..<9 { Chibi.sphere(g, 220 + CGFloat(i % 3) * 20, 26 + CGFloat(i / 3) * 22, 18, 20, C(0.52, 0.80, 0.56)) }
                g.box(240, 110, 76, 12, 4, C(0.70, 0.12, 0.12)); g.text("腊八蒜", 240, 74, 14, C(0.70, 0.12, 0.12))
            }
        case .dongzhi:
            place("fDZ", 340, 190, left: true, up: false, x: 10) { g in
                // 九九消寒图：一枝素梅，九朵九瓣，染红的瓣数随冬至后的日子增加
                g.box(70, 110, 120, 160, 4, C(0.98, 0.95, 0.88)); g.stroke(CGPath(rect: CGRect(x: 16, y: 36, width: 108, height: 148), transform: nil), C(0.56, 0.40, 0.24), 1.4)
                g.box(70, 188, 130, 8, 3, C(0.40, 0.24, 0.14)); g.box(70, 31, 130, 8, 3, C(0.40, 0.24, 0.14))
                g.curve(P(30, 50), P(70, 110), P(112, 160), C(0.30, 0.22, 0.18), 3)
                let done = max(0, min(81, (Calendar.current.dateComponents([.day], from: Almanac.termDates(year: Calendar.current.component(.year, from: Date())).first { $0.name == "冬至" }?.date ?? Date(), to: Date()).day ?? 0) + 1))
                var n = 0
                for i in 0..<9 { let t = CGFloat(i) / 8, x = 30 + t * 82 + (i % 2 == 0 ? -10 : 10), y = 50 + t * 110
                    for j in 0..<9 { g.at(x, y, rot: CGFloat(j) / 9 * .pi * 2) { g.oval(0, 4.6, 5, 7, n < done ? C(0.88, 0.16, 0.22) : .white); g.oval(0, 4.6, 5, 7, .clear) }; n += 1 }
                    g.oval(x, y, 4, 4, gold) }
                plate(g, 250, 26, 150); for (x, y) in [(210, 40), (246, 46), (282, 40), (228, 30), (266, 30)] as [(CGFloat, CGFloat)] { Art.dumpling(g, CGFloat(x), CGFloat(y), 40) }
                g.oval(316, 18, 34, 12, C(0.30, 0.16, 0.10)); steam(g, 248, 58)
            }
        case .qingming:
            place("fQM", 300, 150, left: true, up: false, x: 10) { g in
                plate(g, 100, 30, 150); for (x, y) in [(70, 46), (104, 52), (138, 46), (88, 38), (122, 38)] as [(CGFloat, CGFloat)] { Chibi.sphere(g, CGFloat(x), CGFloat(y), 34, 30, C(0.40, 0.62, 0.30)); g.oval(CGFloat(x) + 6, CGFloat(y) + 7, 8, 5, .white.a(0.35)) }
                for i in 0..<34 { let a = CGFloat(i) / 34 * .pi * 2; Art.leaf(g, 236 + cos(a) * 44, 70 + sin(a) * 44, 18, 5, rot: a + 1.9, [C(0.56, 0.78, 0.36), C(0.66, 0.84, 0.44)][i % 2]) }
                for i in 0..<5 { let a = CGFloat(i) * 1.2; Art.blossom(g, 236 + cos(a) * 44, 70 + sin(a) * 44, 7, outer: C(1, 0.94, 0.96), inner: C(0.94, 0.56, 0.66)) }
            }
        case .dragonBoat:
            place("fDB", 230, 280, left: true, up: true, x: 60) { g in
                g.line(P(70, 280), P(70, 214), C(0.86, 0.20, 0.18), 2)
                for i in 0..<9 { let a = -0.5 + CGFloat(i) * 0.12; g.at(70, 210, rot: a - .pi / 2) { Art.leaf(g, 0, 0, i % 2 == 0 ? 120 : 90, i % 2 == 0 ? 16 : 7, rot: 0, i % 2 == 0 ? C(0.44, 0.58, 0.38) : C(0.30, 0.56, 0.30)) } }
                g.box(70, 206, 30, 14, 4, C(0.86, 0.20, 0.18)); g.box(70, 206, 30, 3, 1, gold)
                g.line(P(170, 280), P(170, 170), gold, 1.4)
                let bag = CGMutablePath(); bag.move(to: P(150, 168)); bag.addQuadCurve(to: P(190, 168), control: P(198, 120)); bag.addQuadCurve(to: P(150, 168), control: P(142, 120)); g.fill(bag, C(0.86, 0.16, 0.30))
                g.text("安", 170, 146, 18, gold); for q in -3...3 { g.line(P(170 + CGFloat(q) * 2, 128), P(170 + CGFloat(q) * 3, 96), q % 2 == 0 ? gold : C(0.86, 0.16, 0.30), 1.4) }
                g.line(P(120, 280), P(120, 100), C(0.40, 0.30, 0.18), 1); for (i, y) in [86.0, 54].enumerated() { Art.zongzi(g, 120, CGFloat(y), 36); if i == 0 { g.line(P(120, 68), P(120, 72), C(0.4, 0.3, 0.18), 1) } }
            }
        case .xiazhi:                                                       // 屋檐下的风铃与蒲扇
            place("fXZ", 260, 260, left: true, up: true, x: 70) { g in
                g.line(P(60, 260), P(60, 196), C(0.40, 0.30, 0.20), 1.4)
                let cup = CGMutablePath(); cup.move(to: P(36, 196)); cup.addQuadCurve(to: P(84, 196), control: P(60, 236)); cup.closeSubpath()
                g.clipped(cup) { g.linear(P(36, 196), P(84, 230), [C(0.70, 0.90, 1, 0.85), C(0.94, 0.98, 1, 0.9)]) }
                g.curve(P(44, 204), P(52, 214), P(60, 206), C(0.90, 0.30, 0.36), 2); g.oval(60, 220, 6, 4, C(0.40, 0.70, 0.40))
                g.line(P(60, 196), P(60, 150), C(0.40, 0.30, 0.20), 1); g.box(60, 118, 22, 64, 2, C(0.98, 0.94, 0.80)); g.text("夏至", 60, 118, 12, C(0.70, 0.16, 0.14))
                g.line(P(170, 260), P(170, 214), C(0.40, 0.30, 0.20), 1.2)
                g.at(170, 160, rot: 0.15) { g.line(P(0, 54), P(0, 10), C(0.56, 0.40, 0.22), 4); g.oval(0, -30, 92, 86, C(0.88, 0.76, 0.48)); for k in -6...6 { g.line(P(0, 10), P(CGFloat(k) * 7, -72), C(0.70, 0.56, 0.30), 1) }
                    g.stroke(CGPath(ellipseIn: CGRect(x: -46, y: -73, width: 92, height: 86), transform: nil), C(0.56, 0.40, 0.22), 2.4); g.box(0, 12, 12, 8, 2, C(0.86, 0.20, 0.18)) }
            }
        case .qixi:
            place("fQX", 460, 240, left: true, up: true, x: 0) { g in
                var r = Seeded(77)
                for _ in 0..<520 { let t = r.next(), w = r.r(-1, 1) * r.r(0, 1) * 46; let x = t * 460, y = 236 - t * 200 + w; let d = r.r(0.8, 2.6); g.oval(x, y, d, d, [C(1, 1, 1), C(0.86, 0.80, 1), C(1, 0.90, 0.96)][Int(r.next() * 2.99)].a(r.r(0.25, 0.9))) }
                g.radial(150, 150, 30, [C(0.80, 0.86, 1, 0.9), C(0.80, 0.86, 1, 0)]); g.fill(Art.starPath(150, 150, 9, 3.4), .white)
                g.radial(320, 80, 30, [C(1, 0.86, 0.80, 0.9), C(1, 0.86, 0.80, 0)]); g.fill(Art.starPath(320, 80, 9, 3.4), .white)
                for (x, y) in [(304, 70), (336, 92)] as [(CGFloat, CGFloat)] { g.fill(Art.starPath(x, y, 4, 1.6), .white.a(0.8)) }
                for i in 0..<15 { let t = CGFloat(i) / 14, x = 150 + t * 170, y = 150 - t * 70 + sin(t * .pi) * 40
                    g.oval(x, y, 9, 5, C(0.10, 0.16, 0.30)); g.oval(x + 3, y + 1, 4, 3, .white.a(0.9)); g.fill(Chibi.poly([P(x - 4, y), P(x - 12, y + 6), P(x - 2, y + 3)]), C(0.10, 0.16, 0.30)) }
            }
        case .midAutumn:
            place("fMA", 320, 160, left: true, up: false, x: 10) { g in
                plate(g, 96, 24, 160, C(0.98, 0.95, 0.88)); for (x, y, s) in [(70, 40, 56), (122, 40, 56), (96, 58, 58)] as [(CGFloat, CGFloat, CGFloat)] { g.oval(x, y - 4, s * 0.9, s * 0.3, C(0.62, 0.36, 0.14)); Art.mooncake(g, x, y + 4, s) }
                // 茶壶与茶盏
                Chibi.sphere(g, 230, 46, 70, 56, C(0.52, 0.30, 0.22)); g.box(230, 76, 26, 8, 3, C(0.42, 0.24, 0.18)); g.oval(230, 84, 10, 8, C(0.42, 0.24, 0.18))
                g.curve(P(262, 50), P(286, 66), P(290, 80), C(0.52, 0.30, 0.22), 6); g.curve(P(198, 60), P(184, 50), P(198, 34), C(0.42, 0.24, 0.18), 4)
                g.box(290, 18, 30, 20, 6, C(0.92, 0.94, 0.90)); g.oval(290, 28, 30, 6, C(0.70, 0.60, 0.30)); steam(g, 290, 34)
            }
        case .national:
            place("fNA", 320, 200, left: true, up: false, x: 10) { g in
                func flag(_ x: CGFloat, _ y: CGFloat, _ rot: CGFloat) {
                    g.at(x, y, rot: rot) {
                        g.line(P(0, -130), P(0, 8), C(0.86, 0.80, 0.70), 3); g.oval(0, 10, 6, 6, gold)
                        let w: CGFloat = 96, h: CGFloat = 64
                        let p = CGMutablePath(); p.move(to: P(0, 0)); p.addCurve(to: P(w, 0), control1: P(w * 0.3, 6), control2: P(w * 0.6, -6)); p.addLine(to: P(w, -h)); p.addCurve(to: P(0, -h), control1: P(w * 0.6, -h - 6), control2: P(w * 0.3, -h + 6)); p.closeSubpath()
                        g.clipped(p) { g.linear(P(0, 0), P(w, 0), [C(0.90, 0.08, 0.10), C(0.84, 0.06, 0.08), C(0.92, 0.12, 0.12)]) }
                        let u = h / 20; g.fill(Art.starPath(u * 5, -u * 5, u * 3, u * 1.15), C(1, 0.86, 0.08))
                        for (sx, sy) in [(10.0, 2.0), (12, 4), (12, 7), (10, 9)] as [(CGFloat, CGFloat)] { g.fill(Art.starPath(u * sx, -u * sy, u, u * 0.38, rot: atan2(-u * sy + u * 5, u * sx - u * 5) - .pi / 2), C(1, 0.86, 0.08)) }
                    }
                }
                Chibi.sphere(g, 78, 30, 70, 56, C(0.30, 0.46, 0.72)); g.box(78, 56, 54, 8, 3, C(0.24, 0.38, 0.62))
                flag(66, 186, 0.10)
                // 中国结
                g.line(P(220, 200), P(220, 168), red, 2)
                g.at(220, 132, rot: .pi / 4) { g.box(0, 0, 48, 48, 6, red); for k in -2...2 { g.line(P(CGFloat(k) * 8, -22), P(CGFloat(k) * 8, 22), C(0.66, 0.06, 0.08), 1.6); g.line(P(-22, CGFloat(k) * 8), P(22, CGFloat(k) * 8), C(0.66, 0.06, 0.08), 1.6) } }
                for a in [0.0, 1.57, 3.14] as [CGFloat] { g.oval(220 + cos(a) * 42, 132 + sin(a) * 42 + (a > 3 ? 0 : 0), 16, 16, red) }
                for q in -4...4 { g.line(P(220 + CGFloat(q) * 2, 96), P(220 + CGFloat(q) * 3.4, 40), q % 3 == 0 ? gold : red, 1.6) }
                g.box(220, 98, 12, 8, 2, gold)
                Art.lantern(g, 290, 90, 46, red, char: "庆"); g.line(P(290, 200), P(290, 120), gold, 1.4)
            }
        case .doubleNinth:
            place("fDN", 320, 170, left: true, up: false, x: 10) { g in
                // 菊花酒坛
                Chibi.sphere(g, 70, 52, 96, 100, C(0.46, 0.30, 0.20)); g.box(70, 106, 44, 14, 4, C(0.40, 0.26, 0.18)); g.oval(70, 118, 50, 14, C(0.90, 0.80, 0.60))
                g.at(70, 56, rot: .pi / 4) { g.box(0, 0, 42, 42, 2, C(0.86, 0.16, 0.14)) }; g.text("酒", 70, 50, 24, C(0.16, 0.10, 0.08))
                // 重阳糕
                for (i, c) in [C(0.96, 0.90, 0.76), C(0.70, 0.36, 0.20), C(0.98, 0.92, 0.80), C(0.62, 0.30, 0.18), C(0.98, 0.94, 0.84)].enumerated() { g.box(180, 12 + CGFloat(i) * 9, 80, 10, 2, c) }
                for (x, c) in [(160.0, C(0.95, 0.20, 0.16)), (184, C(1, 0.80, 0.20)), (206, C(0.30, 0.66, 0.40))] as [(CGFloat, NSColor)] { g.line(P(x, 56), P(x, 86), C(0.5, 0.36, 0.2), 1.2); g.fill(Chibi.poly([P(x, 86), P(x + 14, 80), P(x, 74)]), c) }
                Art.zhuyu(g, 280, 90, 70); Art.chrysanthemum(g, 280, 40, 26, C(1, 0.82, 0.24)); Art.chrysanthemum(g, 250, 26, 20, C(0.98, 0.62, 0.18))
            }
        default: break
        }
    }
}

// MARK: - 节日飞行彩蛋（朝右绘制，引擎按方向镜像）

extension SnowScene {
    private static func fwave(_ node: SKNode, _ period: Double, _ body: @escaping (CGFloat) -> Void) {
        node.run(.repeatForever(.customAction(withDuration: period) { _, e in body(e / CGFloat(period) * .pi * 2) }))
    }

    /// 节日有自己的飞行彩蛋时返回；否则沿用所属季节的
    static func makeFestivalFlyer(_ s: Season, grand: Bool) -> SKNode? {
        if !grand {
            guard s == .qixi || s == .national else { return nil }
            let n = SKNode()
            for (i, p) in [(46, 6, 1.0), (-14, 34, 0.86), (-30, -22, 0.92), (-92, 10, 0.78), (-60, 44, 0.7)].enumerated() as EnumeratedSequence<[(CGFloat, CGFloat, CGFloat)]> {
                let b = s == .qixi ? makeBird(.magpie, phase: Double(i) * 0.09) : makeDove(phase: Double(i) * 0.1)
                b.position = CGPoint(x: p.0, y: p.1); b.setScale(p.2 * 0.95); n.addChild(b)
                b.run(.repeatForever(.sequence([.moveBy(x: 5, y: 7, duration: 0.7 + Double(i) * 0.07), .moveBy(x: -5, y: -7, duration: 0.7 + Double(i) * 0.07)])))
            }
            return n
        }
        let n = SKNode()
        switch s {
        case .qingming: buildKite(n)
        case .xiazhi: return makeSeasonFlyer(.spring, grand: true)        // 火凤迎夏
        case .qixi: buildMagpieBridge(n)
        case .national: buildDoveRibbon(n)
        case .doubleNinth, .dongzhi: buildCranes(n)                            // 重阳登高望鹤；冬至松鹤迎阳
        case .laba:                                                             // 腊八前后正是小寒「雁北乡」
            let cnt = 9
            for i in 0..<cnt {
                let j = CGFloat(i - cnt / 2), b = makeBird(.goose, phase: Double(i) * 0.09)
                b.position = CGPoint(x: -abs(j) * 40, y: j * 24)
                b.setScale(0.9); n.addChild(b)
                b.run(.repeatForever(.sequence([.moveBy(x: 4, y: 6, duration: 0.8 + Double(i) * 0.05), .moveBy(x: -4, y: -6, duration: 0.8 + Double(i) * 0.05)])))
            }
        default: return nil
        }
        return n
    }

    static func makeDove(phase: Double) -> SKNode {
        let n = SKNode()
        n.addChild(Art.sprite("doveB", 60, 30, scale: 3, z: 1) { g in
            Chibi.sphere(g, 28, 14, 40, 18, C(0.98, 0.98, 1)); Chibi.sphere(g, 48, 18, 16, 14, .white)
            g.fill(Chibi.poly([P(55, 18), P(61, 16.4), P(55, 15.4)]), C(1, 0.66, 0.36)); g.oval(50, 20, 2.6, 2.6, Chibi.ink)
            g.fill(Chibi.poly([P(10, 14), P(0, 20), P(0, 8)]), C(0.92, 0.94, 0.98))
        })
        for (z, dx, a) in [(2, 0, 1), (0, 5, 0.85)] as [(CGFloat, CGFloat, CGFloat)] {
            let w = Art.sprite("doveW", 50, 44, scale: 3, anchor: CGPoint(x: 0.5, y: 4 / 44), at: CGPoint(x: dx - 2, y: 2), z: z) { g in
                let p = CGMutablePath(); p.move(to: P(34, 4)); p.addQuadCurve(to: P(8, 42), control: P(36, 30)); p.addQuadCurve(to: P(14, 4), control: P(12, 22)); p.closeSubpath()
                g.clipped(p) { g.linear(P(0, 4), P(0, 42), [C(0.90, 0.92, 0.98), .white]) }
                for i in 0..<4 { g.line(P(26 - CGFloat(i) * 3, 6), P(12 - CGFloat(i) * 2, 40 - CGFloat(i) * 4), C(0.76, 0.80, 0.90, 0.6), 0.7) }
            }
            w.alpha = a; n.addChild(w)
            let up = SKAction.scaleY(to: 1, duration: 0.24), dn = SKAction.scaleY(to: -0.6, duration: 0.24); up.timingMode = .easeInEaseOut; dn.timingMode = .easeInEaseOut
            w.run(.sequence([.wait(forDuration: phase), .repeatForever(.sequence([dn, up]))]))
        }
        return n
    }

    private static func buildKite(_ n: SKNode) {          // 沙燕风筝 + 两只小蝴蝶风筝
        n.addChild(Art.glow(260, C(1, 0.96, 0.80), 0.3, z: -2))
        let line = Art.sprite("kiteLine", 300, 200, scale: 2, anchor: CGPoint(x: 1, y: 1), at: CGPoint(x: -6, y: -20), z: -1) { g in g.curve(P(300, 200), P(180, 60), P(0, 0), C(0.94, 0.94, 0.94, 0.7), 1) }
        n.addChild(line)
        let kite = Art.sprite("kiteSY", 160, 150, scale: 3, z: 1) { g in
            g.translateBy(x: 80, y: 70)
            let ink = C(0.10, 0.10, 0.12), red = Art.red, blue = C(0.18, 0.40, 0.78)
            let wing = CGMutablePath(); wing.move(to: P(0, 20)); wing.addCurve(to: P(-76, 34), control1: P(-30, 40), control2: P(-60, 44)); wing.addCurve(to: P(-14, -6), control1: P(-66, 14), control2: P(-36, 0)); wing.closeSubpath()
            for sx in [1.0, -1.0] as [CGFloat] { g.saveGState(); g.scaleBy(x: sx, y: 1); g.fill(wing, .white); g.stroke(wing, ink, 2); g.curve(P(-20, 16), P(-44, 30), P(-66, 30), red, 4); g.oval(-40, 18, 14, 10, blue); g.restoreGState() }
            let body = CGMutablePath(); body.move(to: P(0, 46)); body.addCurve(to: P(0, -30), control1: P(22, 30), control2: P(16, -10)); body.addCurve(to: P(0, 46), control1: P(-16, -10), control2: P(-22, 30)); body.closeSubpath()
            g.fill(body, .white); g.stroke(body, ink, 2); g.oval(0, 30, 20, 18, ink); g.oval(-5, 32, 6, 6, .white); g.oval(5, 32, 6, 6, .white); g.oval(0, 6, 14, 22, red)
            for sx in [1.0, -1.0] as [CGFloat] { let t = CGMutablePath(); t.move(to: P(sx * 4, -26)); t.addLine(to: P(sx * 26, -68)); t.addLine(to: P(sx * 10, -30)); t.closeSubpath(); g.fill(t, ink) }
        }
        n.addChild(kite)
        for i in 0..<3 { let tail = Art.sprite("kiteT", 14, 70, scale: 2, anchor: CGPoint(x: 0.5, y: 1), at: CGPoint(x: CGFloat(i - 1) * 10, y: -40), z: 0) { g in g.curve(P(7, 70), P(14, 36), P(7, 0), [C(0.95, 0.24, 0.2), C(0.18, 0.40, 0.78), C(1, 0.80, 0.26)][i % 3], 3) }
            n.addChild(tail); fwave(tail, 1.4) { tail.zRotation = 0.25 * sin($0 + CGFloat(i)) } }
        fwave(kite, 3) { kite.zRotation = 0.08 * sin($0); kite.position.y = 10 * sin($0 * 2) }
    }

    private static func buildMagpieBridge(_ n: SKNode) {    // 鹊桥：喜鹊搭成拱桥，两颗星在桥两端相望
        n.addChild(Art.glow(380, C(0.80, 0.70, 1), 0.3, z: -2))
        for i in 0..<15 {
            let t = CGFloat(i) / 14, b = makeBird(.magpie, phase: Double(i) * 0.06)
            b.position = CGPoint(x: -150 + t * 300, y: sin(t * .pi) * 70 - 20); b.setScale(0.78); n.addChild(b)
        }
        for (x, c) in [(-178.0, C(0.80, 0.86, 1)), (178, C(1, 0.84, 0.90))] as [(CGFloat, NSColor)] {
            let st = SKNode(); st.position = CGPoint(x: x, y: -24); st.addChild(Art.glow(90, c, 0.9))
            st.addChild(Art.sprite("qxStar", 26, 26, z: 1) { g in g.fill(Art.starPath(13, 13, 12, 4.6), .white) }); n.addChild(st)
            st.run(.repeatForever(.sequence([.scale(to: 1.25, duration: 0.9), .scale(to: 0.9, duration: 0.9)])))
        }
        let heart = Art.glow(70, C(1, 0.50, 0.66), 0.7, at: CGPoint(x: 0, y: 80), z: 1); n.addChild(heart)
        heart.run(.repeatForever(.sequence([.fadeAlpha(to: 0.3, duration: 0.8), .fadeAlpha(to: 0.9, duration: 0.8)])))
    }

    private static func buildDoveRibbon(_ n: SKNode) {      // 白鸽衔着红绸飞过，绸上写「国庆」
        n.addChild(Art.glow(360, C(1, 0.80, 0.40), 0.3, z: -2))
        let rib = Art.sprite("natRibbon", 320, 70, scale: 3, anchor: CGPoint(x: 1, y: 0.5), at: CGPoint(x: 30, y: -6), z: 0) { g in
            let p = CGMutablePath(); p.move(to: P(320, 44)); p.addCurve(to: P(0, 40), control1: P(220, 70), control2: P(100, 10)); p.addLine(to: P(0, 22)); p.addCurve(to: P(320, 26), control1: P(100, -8), control2: P(220, 52)); p.closeSubpath()
            g.clipped(p) { g.linear(P(0, 0), P(320, 0), [C(0.70, 0.04, 0.06), C(0.92, 0.10, 0.12), C(1, 0.30, 0.24)]) }; g.stroke(p, Art.gold, 1.6)
            g.text("国 庆", 160, 32, 22, Art.gold)
        }
        n.addChild(rib); fwave(rib, 2.2) { rib.yScale = 1 + 0.25 * sin($0); rib.zRotation = 0.05 * sin($0 + 1) }
        for (i, p) in [(52, 4, 1.15), (28, 30, 0.9), (20, -26, 0.95), (-200, 34, 0.8), (-230, -14, 0.85)].enumerated() as EnumeratedSequence<[(CGFloat, CGFloat, CGFloat)]> {
            let d = makeDove(phase: Double(i) * 0.12); d.position = CGPoint(x: p.0, y: p.1); d.setScale(p.2); d.zPosition = 1; n.addChild(d)
        }
        for i in 0..<8 { let s = Art.sprite("natStar", 16, 16, z: 2) { g in g.fill(Art.starPath(8, 8, 7, 2.8), C(1, 0.86, 0.24)) }
            s.position = CGPoint(x: -260 + CGFloat(i) * 40, y: CGFloat((i * 37) % 60) - 40); n.addChild(s)
            s.run(.repeatForever(.sequence([.fadeAlpha(to: 0.2, duration: 0.5 + Double(i) * 0.07), .fadeAlpha(to: 1, duration: 0.5)]))) }
    }

    private static func buildCranes(_ n: SKNode) {          // 仙鹤祝寿：三只仙鹤伴着「寿」字祥云
        n.addChild(Art.glow(320, C(1, 0.90, 0.60), 0.3, z: -2))
        let cloud = Art.sprite("shouC", 240, 90, scale: 2, at: CGPoint(x: -40, y: -40), z: 0) { g in
            Art.cloud(g, 70, 40, 60, C(1, 0.97, 0.90, 0.92), C(0.86, 0.62, 0.30, 0.8)); Art.cloud(g, 170, 30, 50, C(1, 0.97, 0.90, 0.92), C(0.86, 0.62, 0.30, 0.8))
            g.oval(120, 54, 46, 46, Art.gold); g.oval(120, 54, 40, 40, C(0.86, 0.16, 0.14)); g.text("寿", 120, 52, 28, Art.gold)
        }
        n.addChild(cloud); fwave(cloud, 3) { cloud.position.y = -40 + 6 * sin($0) }
        for (i, p) in [(70, 30, 1.6), (-10, 60, 1.25), (-60, 0, 1.3)].enumerated() as EnumeratedSequence<[(CGFloat, CGFloat, CGFloat)]> {
            let b = makeBird(.crane, phase: Double(i) * 0.2); b.position = CGPoint(x: p.0, y: p.1); b.setScale(p.2); b.zPosition = 1; n.addChild(b)
            b.run(.repeatForever(.sequence([.moveBy(x: 4, y: 8, duration: 0.9 + Double(i) * 0.1), .moveBy(x: -4, y: -8, duration: 0.9 + Double(i) * 0.1)])))
        }
    }
}
