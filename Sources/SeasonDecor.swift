import Cocoa
import SpriteKit

// MARK: - 四季景致：屏幕四角的花枝 / 荷塘 / 圆月 / 灯笼。被窗口挡住时自动淡出，不打扰工作

extension SnowScene {
    /// rect 为场景坐标里的占用范围，用于判断是否被窗口遮住
    func addDecor(_ n: SKNode, _ rect: CGRect, name: String = "scenery") {
        n.name = name
        n.userData = ["rect": NSValue(rect: rect)]
        n.alpha = 0
        decorRoot.addChild(n)
    }

    func rebuildDecor() {
        decorRoot.removeAllChildren()
        decorCheckAcc = 1
        guard size.width > 400 else { return }
        if Cfg.decorEnabled { buildScenery(); buildFestivalScenery() }
    }

    func stepDecor(_ dt: CGFloat) {
        decorCheckAcc += dt
        guard decorCheckAcc >= 0.35 else { return }
        decorCheckAcc = 0
        decorRoot.alpha = 1
        for n in decorRoot.children {
            guard let r = (n.userData?["rect"] as? NSValue)?.rectValue else { continue }
            var show = !hasFullscreenApp
            if show && !Cfg.decorAboveWindows {
                for o in frontOccluders {
                    let i = o.rect.intersection(r)
                    if !i.isNull, i.width * i.height > r.width * r.height * 0.06 { show = false; break }
                }
            }
            let target: CGFloat = show ? 1 : 0
            let known = n.userData?["show"] as? Bool
            if known != show {
                n.userData?["show"] = show
                n.run(.fadeAlpha(to: target, duration: show ? 0.8 : 0.3), withKey: "vis")
            }
        }
    }

    private func swing(_ n: SKNode, _ a: CGFloat, _ d: Double, _ base: CGFloat = 0) {
        let l = SKAction.rotate(toAngle: base + a, duration: d), r = SKAction.rotate(toAngle: base - a, duration: d)
        l.timingMode = .easeInEaseOut; r.timingMode = .easeInEaseOut
        n.run(.repeatForever(.sequence([l, r])))
    }

    func buildScenery() {
        let W = size.width, H = size.height
        let k = min(1.15, max(0.7, W / 1920))
        let top = decorTop ?? min(H - 24, menuBarBottom)
        let s = Season.current

        func corner(_ key: String, _ w: CGFloat, _ h: CGFloat, left: Bool, up: Bool, swingA: CGFloat = 0.008, _ draw: (CGContext) -> Void) {
            let n = SKNode()
            let sp = Art.sprite(key, w, h, scale: 2, anchor: CGPoint(x: left ? 0 : 1, y: up ? 1 : 0), draw)
            sp.setScale(k)
            n.addChild(sp)
            n.position = CGPoint(x: left ? 0 : W, y: up ? top : 0)
            swing(sp, swingA, 3.4)
            addDecor(n, CGRect(x: left ? 0 : W - w * k, y: up ? top - h * k : 0, width: w * k, height: h * k))
        }

        switch s.base {
        case .spring:
            corner("dSp1", 430, 250, left: true, up: true) { g in
                let bark = C(0.36, 0.22, 0.17); var r = Seeded(17)
                let pts = Art.branch(g, from: P(-6, 226), ctrl: P(170, 236), to: P(380, 120), width: 13, bark, seed: 31, twigs: 11, twigLen: 62, down: 0.4)
                    + Art.branch(g, from: P(90, 226), ctrl: P(150, 160), to: P(176, 62), width: 8, bark, seed: 12, twigs: 7, twigLen: 42)
                for p in pts {
                    if r.next() < 0.5 { Art.leaf(g, p.x, p.y, r.r(12, 20), 7, rot: r.r(-2.4, 0.4), C(0.60, 0.78, 0.38)) }
                    for _ in 0..<2 { let q = r.next(); Art.blossom(g, p.x + r.r(-9, 9), p.y + r.r(-9, 9), r.r(7, 13.5), rot: r.r(0, 6), outer: q < 0.4 ? C(1, 0.92, 0.95) : (q < 0.8 ? C(1, 0.76, 0.84) : C(0.98, 0.60, 0.72)), inner: C(0.90, 0.34, 0.52), squash: r.r(0.78, 1)) }
                    if r.next() < 0.35 { g.oval(p.x + r.r(-14, 14), p.y - 12, 6, 8, C(0.96, 0.46, 0.60)) }
                }
            }
            let will = SKNode(); will.position = CGPoint(x: W, y: top)
            for i in 0..<11 {
                let L = (120 + CGFloat((i * 53) % 130)) * k, x = -CGFloat(i) * 23 * k - 10
                let st = Art.sprite("wil\(i % 4)", 36, 250, scale: 2, anchor: CGPoint(x: 0.5, y: 1), at: CGPoint(x: x, y: 4)) { g in
                    let c = [C(0.55, 0.76, 0.36), C(0.64, 0.82, 0.42), C(0.48, 0.70, 0.34), C(0.70, 0.84, 0.48)][i % 4]
                    g.curve(P(18, 250), P(26, 130), P(17, 6), c.mix(C(0.5, 0.36, 0.2), 0.3), 1.6)
                    for j in 0..<24 { let y = 240 - CGFloat(j) * 9.8; Art.leaf(g, 20 + 3 * sin(CGFloat(j) * 0.3), y, 18, 5, rot: j % 2 == 0 ? -1.05 : -2.1, c.mix(.white, CGFloat(j % 3) * 0.08)) }
                }
                st.size = CGSize(width: 36 * k, height: L); will.addChild(st); swing(st, 0.05 + CGFloat(i % 3) * 0.012, 2.2 + Double(i % 4) * 0.35)
            }
            addDecor(will, CGRect(x: W - 270 * k, y: top - 250 * k, width: 270 * k, height: 250 * k))
            corner("dSp2", 300, 120, left: false, up: false, swingA: 0.002) { g in meadow(g, tulip: true) }
        case .summer:
            corner("dSu1", 400, 260, left: true, up: false, swingA: 0.004) { g in pond(g) }
            corner("dSu2", 380, 230, left: false, up: true) { g in
                var r = Seeded(5)
                for (a, q, b) in [(P(392, 214), P(250, 224), P(70, 150)), (P(392, 190), P(300, 150), P(190, 46)), (P(392, 226), P(220, 232), P(20, 216))] as [(CGPoint, CGPoint, CGPoint)] {
                    g.curve(a, q, b, C(0.40, 0.62, 0.30), 4.4); g.curve(a, q, b, C(0.62, 0.80, 0.44), 1.4)
                    for i in 1..<11 { let t = CGFloat(i) / 10.5; let x = (1 - t) * (1 - t) * a.x + 2 * (1 - t) * t * q.x + t * t * b.x, y = (1 - t) * (1 - t) * a.y + 2 * (1 - t) * t * q.y + t * t * b.y
                        for _ in 0..<3 { Art.leaf(g, x, y, r.r(34, 62), r.r(8, 12), rot: .pi + r.r(-0.2, 1.3), [C(0.36, 0.66, 0.34), C(0.50, 0.76, 0.40), C(0.28, 0.56, 0.34)][Int(r.next() * 2.99)]) } }
                }
            }
            corner("dSu3", 240, 130, left: false, up: false, swingA: 0.003) { g in
                g.oval(120, 8, 236, 20, C(0.42, 0.76, 0.82, 0.4)); for (x, y, w, h) in [(70, 34, 100, 38), (170, 46, 110, 42), (120, 16, 130, 26)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] { g.curve(P(x, 0), P(x + 4, y * 0.5), P(x, y), C(0.30, 0.54, 0.30), 3); Art.lotusLeaf(g, x, y, w, h, C(0.28, 0.62, 0.38)) }; g.curve(P(116, 10), P(108, 50), P(114, 84), C(0.34, 0.58, 0.32), 3); Art.lotus(g, 114, 82, 34)
            }
        case .autumn:
            let m = SKNode(), d = 150 * k; m.position = CGPoint(x: W * 0.80, y: top - 150 * k)
            m.addChild(Art.glow(d * 2.7, C(1, 0.82, 0.46), 0.55, z: -1)); let mo = SKSpriteNode(texture: Art.moonTexture); mo.size = CGSize(width: d, height: d); m.addChild(mo)
            for (i, dy) in [(-46), (34)].enumerated() { let c = Art.sprite("mc\(i)", 190, 64, scale: 2, at: CGPoint(x: i == 0 ? -54 : 66, y: CGFloat(dy) * k), z: 1) { g in Art.cloud(g, 95, 30, 56, C(1, 0.96, 0.88, 0.88), C(0.86, 0.62, 0.40, 0.8)) }; c.setScale(k * 0.9); m.addChild(c); let mv = SKAction.moveBy(x: 36, y: 0, duration: 9); mv.timingMode = .easeInEaseOut; c.run(.repeatForever(.sequence([mv, mv.reversed()]))) }
            addDecor(m, CGRect(x: W * 0.80 - d * 0.6, y: top - 150 * k - d * 0.6, width: d * 1.2, height: d * 1.2))
            corner("dAu1", 420, 250, left: true, up: true) { g in
                let bark = C(0.34, 0.20, 0.14); var r = Seeded(23)
                let pts = Art.branch(g, from: P(-6, 220), ctrl: P(180, 236), to: P(372, 116), width: 12, bark, seed: 44, twigs: 11, twigLen: 60, down: 0.3) + Art.branch(g, from: P(80, 222), ctrl: P(136, 150), to: P(150, 60), width: 7, bark, seed: 9, twigs: 6, twigLen: 40)
                let cs = [C(0.88, 0.24, 0.12), C(0.96, 0.48, 0.14), C(0.99, 0.70, 0.22), C(0.78, 0.22, 0.14)]
                for p in pts { for _ in 0..<2 { Art.maple(g, p.x + r.r(-13, 13), p.y + r.r(-13, 9), r.r(10, 19), rot: r.r(1.8, 4.4), cs[Int(r.next() * 3.99)]) }; if r.next() < 0.4 { let x = p.x + r.r(-10, 10), y = p.y - 8; for _ in 0..<7 { let q = P(x + r.r(-8, 8), y + r.r(-7, 7)); for j in 0..<4 { g.at(q.x, q.y, rot: CGFloat(j) * .pi / 2) { g.oval(0, 1.8, 2.6, 3.2, C(1, 0.82, 0.30)) } } } } }
            }
            corner("dAu2", 300, 140, left: false, up: false, swingA: 0.003) { g in chrysanth(g) }
        case .winter:
            corner("dWi1", 430, 250, left: true, up: true) { g in
                let bark = C(0.24, 0.15, 0.15); var r = Seeded(3)
                let pts = Art.branch(g, from: P(-6, 222), ctrl: P(180, 240), to: P(384, 120), width: 13, bark, seed: 71, twigs: 11, twigLen: 58, down: 0.2) + Art.branch(g, from: P(90, 226), ctrl: P(160, 160), to: P(170, 60), width: 8, bark, seed: 8, twigs: 7, twigLen: 44)
                for i in 0..<20 { let t = CGFloat(i) / 20, x = (1 - t) * (1 - t) * -6 + 2 * (1 - t) * t * 180 + t * t * 384, y = (1 - t) * (1 - t) * 222 + 2 * (1 - t) * t * 240 + t * t * 120; g.oval(x, y + 6 - t * 3, 26, 8 - t * 3, .white.a(0.95), rot: -t * 0.6) }
                for p in pts { g.oval(p.x, p.y + 3, 13, 5, .white.a(0.9)); for _ in 0..<2 { let q = r.next(); Art.blossom(g, p.x + r.r(-8, 8), p.y + r.r(-8, 6), r.r(6, 11.5), rot: r.r(0, 6), outer: q < 0.8 ? C(0.93, 0.22, 0.30) : C(1, 0.58, 0.62), inner: C(0.64, 0.05, 0.15), core: C(1, 0.88, 0.42), squash: r.r(0.8, 1)) }; if r.next() < 0.5 { g.oval(p.x + r.r(-12, 12), p.y + r.r(-12, 8), 5.4, 5.4, C(0.84, 0.12, 0.22)) } }
            }
            for (i, (x, d, L)) in [(70, 74, 46), (164, 58, 26)].enumerated() as EnumeratedSequence<[(CGFloat, CGFloat, CGFloat)]> {
                let n = SKNode(); n.position = CGPoint(x: W - x * k, y: top); let h = (L + d * 1.75) * k, w = d * 1.7 * k
                n.addChild(Art.glow(d * 2.6 * k, C(1, 0.40, 0.20), 0.5, at: CGPoint(x: 0, y: -(L + d * 0.62) * k), z: -1))
                n.addChild(Art.sprite("bigL\(i)", d * 1.2, L + d * 1.75, scale: 3, anchor: CGPoint(x: 0.5, y: 1)) { g in
                    let H = L + d * 1.75, c = d * 0.6, y = H - L - d * 0.55; g.line(P(c, H), P(c, y), Art.gold, 2); g.fill(Chibi.poly([P(c, y + d * 0.80), P(c - 11, y + d * 0.63), P(c, y + d * 0.46), P(c + 11, y + d * 0.63)]), Art.red); Art.lantern(g, c, y, d, Art.red, char: i == 0 ? "福" : "春")
                    for q in -3...3 { g.line(P(c + CGFloat(q) * d * 0.045, y - d * 0.5), P(c + CGFloat(q) * d * 0.06, y - d * 1.0), q % 2 == 0 ? Art.gold : Art.red, 1.6) }
                }); n.children.last?.setScale(k); swing(n, 0.035, 2.3 + Double(i) * 0.4)
                addDecor(n, CGRect(x: W - x * k - w / 2, y: top - h, width: w, height: h))
            }
            let cr = SKNode(); cr.position = CGPoint(x: W - 236 * k, y: top)      // 一挂鞭炮
            let cs = Art.sprite("cracker", 50, 190, scale: 3, anchor: CGPoint(x: 0.5, y: 1)) { g in
                g.line(P(25, 190), P(25, 20), Art.gold, 1.6); for i in 0..<11 { for s in [-1.0, 1.0] as [CGFloat] { g.at(25 + s * 9, 168 - CGFloat(i) * 13, rot: -s * 0.62) { g.clipped(CGPath(roundedRect: CGRect(x: -4, y: -9, width: 8, height: 18), cornerWidth: 2, cornerHeight: 2, transform: nil)) { g.linear(P(-4, 0), P(4, 0), [C(0.96, 0.34, 0.28), Art.red, C(0.60, 0.06, 0.08)]) }; g.box(0, 7.4, 8, 3, 0.6, Art.gold); g.box(0, -7.4, 8, 3, 0.6, Art.gold) } } }; for q in -2...2 { g.line(P(25 + CGFloat(q) * 2, 22), P(25 + CGFloat(q) * 3.4, 2), Art.gold, 1.4) }
            }; cs.setScale(k); cr.addChild(cs); swing(cr, 0.04, 1.9); addDecor(cr, CGRect(x: W - 262 * k, y: top - 190 * k, width: 52 * k, height: 190 * k))
        case .christmas:
            for left in [true, false] { corner("dXm\(left)", 230, 130, left: left, up: true) { g in
                if !left { g.translateBy(x: 230, y: 0); g.scaleBy(x: -1, y: 1) }
                var r = Seeded(4); for i in 0..<120 { let t = CGFloat(i) / 120, b = i % 3 == 0, x = b ? r.r(0, 26) : t * 205, y = b ? 128 - t * 110 : 122 - t * 16; Art.leaf(g, x, y, r.r(16, 28), 4.4, rot: r.r(-2.9, -0.2), C(0.10 + r.next() * 0.1, 0.36 + r.next() * 0.2, 0.22)) }
                for (x, y, w) in [(44, 92, 30), (74, 100, 24)] as [(CGFloat, CGFloat, CGFloat)] { let p = CGMutablePath(); p.move(to: P(x - w / 2, y - w * 0.5)); p.addCurve(to: P(x, y + w * 0.6), control1: P(x - w * 0.36, y), control2: P(x - w * 0.36, y + w * 0.6)); p.addCurve(to: P(x + w / 2, y - w * 0.5), control1: P(x + w * 0.36, y + w * 0.6), control2: P(x + w * 0.36, y)); p.closeSubpath(); g.oval(x, y - w * 0.56, 8, 8, Art.gold.mix(.black, 0.3)); g.clipped(p) { g.linear(P(x - w / 2, 0), P(x + w / 2, 0), [Art.gold.mix(.white, 0.45), Art.gold, Art.gold.mix(.black, 0.25)]) } }
                g.oval(44, 116, 26, 15, Art.red, rot: 0.45); g.oval(72, 116, 26, 15, Art.red, rot: -0.45); g.oval(58, 115, 11, 11, Art.red.mix(.black, 0.2)); for (x, y) in [(14, 104), (22, 96), (12, 94), (120, 108), (130, 102), (170, 106)] as [(CGFloat, CGFloat)] { Chibi.sphere(g, x, y, 10, 10, Art.red) }
            } }
        }

        func meadow(_ g: CGContext, tulip: Bool) {
            var r = Seeded(6)
            for i in 0..<70 { let x = r.r(0, 300); g.curve(P(x, 0), P(x + r.r(-6, 6), 18), P(x + r.r(-16, 16), r.r(16, 44) * (0.4 + x / 420)), [C(0.46, 0.70, 0.34), C(0.60, 0.80, 0.42), C(0.36, 0.60, 0.32)][i % 3], 2.2) }
            for (i, x) in [86, 128, 166, 206, 244, 280].enumerated() { let X = CGFloat(x), h = 46 + CGFloat((i * 37) % 34); g.curve(P(X, 0), P(X + 4, h / 2), P(X, h), C(0.42, 0.66, 0.34), 2.8); Art.leaf(g, X, 4, 40, 11, rot: 1.1, C(0.48, 0.72, 0.38)); g.at(X, h) { let c = [C(0.96, 0.36, 0.46), C(1, 0.80, 0.32), C(0.98, 0.60, 0.76), C(0.74, 0.50, 0.92)][i % 4], p = Art.lotusPetalPath(20, 27); g.at(-5, 0, rot: 0.26) { g.fill(p, c.mix(.black, 0.10)) }; g.at(5, 0, rot: -0.26) { g.fill(p, c.mix(.black, 0.16)) }; g.clipped(p) { g.linear(.zero, P(0, 27), [c, c.mix(.white, 0.35)]) } } }
        }
        func pond(_ g: CGContext) {
            g.oval(180, 8, 390, 30, C(0.40, 0.74, 0.80, 0.42)); let st = C(0.32, 0.56, 0.31)
            for (x, y, w, h, t) in [(70, 120, 150, 58, 0.1), (214, 92, 160, 60, -0.1), (318, 52, 130, 46, -0.12), (40, 46, 130, 46, 0.06), (150, 34, 170, 46, 0), (268, 22, 150, 34, 0)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] { g.curve(P(x + 20, 0), P(x + 12, y * 0.6), P(x, y), st, 5); Art.lotusLeaf(g, x, y, w, h, C(0.24 + (w - 130) * 0.002, 0.58, 0.37), tilt: t) }
            for (x, y, r, c) in [(132, 176, 54, C(0.98, 0.52, 0.68)), (276, 126, 42, C(0.99, 0.70, 0.80)), (84, 62, 32, C(1, 0.82, 0.88))] as [(CGFloat, CGFloat, CGFloat, NSColor)] { g.curve(P(x + 14, 10), P(x + 10, y * 0.5), P(x, y + 4), st, 4.6); Art.lotus(g, x, y, r, c) }
            g.curve(P(196, 20), P(206, 120), P(200, 180), st, 4); g.at(200, 176, rot: -0.1) { let p = Art.lotusPetalPath(25, 42); g.clipped(p) { g.linear(.zero, P(0, 42), [C(0.86, 0.94, 0.76), C(0.98, 0.52, 0.68)]) } }
            g.curve(P(340, 20), P(352, 70), P(344, 112), st, 3.6); g.fill(Chibi.poly([P(324, 130), P(332, 108), P(356, 108), P(364, 130)]), C(0.54, 0.72, 0.34)); g.oval(344, 130, 40, 13, C(0.68, 0.84, 0.46)); for q in [-12.0, -4, 4, 12] as [CGFloat] { g.oval(344 + q, 130 + (abs(q) < 6 ? 3 : 0), 4.6, 3.2, C(0.32, 0.46, 0.20)) }
            for (x, y, c) in [(64, 12, C(0.97, 0.40, 0.18)), (236, 8, C(1, 0.96, 0.92))] as [(CGFloat, CGFloat, NSColor)] { g.fill(Chibi.poly([P(x - 14, y), P(x - 28, y + 8), P(x - 24, y), P(x - 28, y - 7)]), c.mix(.white, 0.3)); Chibi.sphere(g, x, y, 36, 12, c); g.oval(x - 2, y + 2, 12, 5, c.mix(Art.red, 0.7)); g.oval(x + 12, y + 2, 2.4, 2.4, Chibi.ink) }
        }
        func chrysanth(_ g: CGContext) {
            var r = Seeded(8); for _ in 0..<46 { Art.leaf(g, r.r(20, 290), r.r(0, 40), r.r(20, 36), 13, rot: r.r(0.3, 2.8), [C(0.30, 0.46, 0.22), C(0.42, 0.56, 0.26)][Int(r.next() * 1.99)]) }
            for (x, y, R, c) in [(90, 46, 25, C(1, 0.84, 0.34)), (142, 78, 33, C(0.99, 0.68, 0.18)), (206, 62, 31, C(0.90, 0.36, 0.20)), (258, 88, 30, C(1, 0.88, 0.46)), (180, 26, 22, C(0.96, 0.94, 0.88)), (266, 36, 25, C(0.76, 0.42, 0.66))] as [(CGFloat, CGFloat, CGFloat, NSColor)] {
                g.curve(P(x, 0), P(x + 5, y / 2), P(x, y), C(0.36, 0.50, 0.24), 3)
                for ring in 0..<4 { let n = 22 - ring * 4, L = R * (1 - CGFloat(ring) * 0.21); for i in 0..<n { g.at(x, y, rot: CGFloat(i) / CGFloat(n) * .pi * 2 + CGFloat(ring) * 0.2) { g.oval(L * 0.56, 0, L * 0.92, R * 0.16, c.mix(.black, 0.16 - CGFloat(ring) * 0.05)); g.oval(L * 0.62, 0.5, L * 0.7, R * 0.08, c.mix(.white, 0.3)) } } }
            }
            for (x, w) in [(40, 48)] as [(CGFloat, CGFloat)] { for q in [-0.30, 0.30, -0.15, 0.15, 0] as [CGFloat] { Chibi.sphere(g, x + w * q, 17, w * 0.5, w * 0.68, C(0.95, 0.54 - abs(q) * 0.4, 0.15)) }; g.box(x + 1, 36, 6, 10, 2, C(0.40, 0.50, 0.22)) }
        }
    }
}
