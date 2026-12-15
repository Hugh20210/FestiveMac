import Cocoa
import SpriteKit

// MARK: - 四季专属的粒子手感、人偶、飞行彩蛋与小奇遇

extension Art {
    static var ballSheen: SKTexture {
        tex("sheen", 64, 64, scale: 2) { g in
            g.clipped(CGPath(ellipseIn: CGRect(x: 0.5, y: 0.5, width: 63, height: 63), transform: nil)) {
                g.radial(24, 42, 48, [.white.a(0.34), .white.a(0), C(0.12, 0.04, 0.10, 0.12), C(0.12, 0.04, 0.10, 0.46)], [0, 0.34, 0.66, 1])
            }
        }
    }

    static func litterTextures(_ s: Season) -> [SKTexture] {
        switch s.base {
        case .spring: return fallTextures(s) + fallTextures(s) + [sparkTextures(s)[1]]
        case .summer:
            let weed = (0..<3).map { i in
                tex("weed\(i)", 24, 24, scale: 2) { g in
                    for k in 0..<(i + 2) {
                        let a = CGFloat(k) * 2.2 + CGFloat(i)
                        g.oval(12 + cos(a) * 4.6, 12 + sin(a) * 4.6, 10, 9, [C(0.46, 0.74, 0.34), C(0.62, 0.84, 0.42), C(0.34, 0.62, 0.36)][(k + i) % 3])
                        g.oval(11 + cos(a) * 4.6, 13.4 + sin(a) * 4.6, 4, 3, .white.a(0.35))
                    }
                }
            }
            return weed + weed + [fallTextures(s)[1]]
        case .autumn: return fallTextures(s) + [fallTextures(s)[3], sparkTextures(s)[0]]
        case .winter: return sparkTextures(s)
        case .christmas: return []
        }
    }

    /// 叠球人偶左手（约 (-53, 20)，身半径 30 的单位）上的节日物件
    static func figureFestivalItem(_ g: CGContext, _ s: Season) {
        let x: CGFloat = -53, y: CGFloat = 22, brown = C(0.56, 0.38, 0.22)
        switch s {
        case .springFestival: hongbao(g, x, y, 20)
        case .qingming:
            g.curve(P(x, y - 6), P(x + 2, y + 8), P(x - 4, y + 20), C(0.50, 0.40, 0.24), 1.4)                 // 清明插柳：一枝新柳
            for i in 0..<7 { let t = CGFloat(i) / 6; leaf(g, x + 1 - t * 5, y - 2 + t * 22, 9, 3, rot: -1.6 - t * 0.5 + (i % 2 == 0 ? 0.5 : -0.5), C(0.52, 0.76, 0.36)) }
        case .dragonBoat: zongzi(g, x, y, 20)
        case .xiazhi:
            g.line(P(x, y - 6), P(x, y + 6), brown, 2); g.oval(x, y + 16, 20, 22, C(0.94, 0.82, 0.50))
            for a in -3...3 { g.line(P(x, y + 6), P(x + CGFloat(a) * 3, y + 26), C(0.78, 0.62, 0.32), 0.7) }
        case .qixi: g.radial(x, y + 4, 18, [C(1, 0.86, 0.5, 0.6), C(1, 0.7, 0.4, 0)]); lotus(g, x, y + 2, 12, C(0.99, 0.62, 0.76))
        case .midAutumn: mooncake(g, x, y, 20)
        case .national:
            g.line(P(x, y - 8), P(x, y + 26), C(0.80, 0.78, 0.74), 1.4); g.box(x - 9, y + 20, 18, 12, 1, C(0.90, 0.12, 0.12))
            g.fill(starPath(x - 13.5, y + 22.5, 2.8, 1.1), C(1, 0.86, 0.2))
        case .doubleNinth: g.line(P(x, y - 8), P(x, y + 12), C(0.36, 0.54, 0.30), 1.4); chrysanthemum(g, x, y + 16, 10, C(1, 0.80, 0.20))
        case .dongzhi: dumpling(g, x, y, 22)
        case .laba:
            g.oval(x, y + 6, 24, 7, C(0.72, 0.46, 0.36))
            for (dx, c) in [(-6.0, C(0.66, 0.16, 0.18)), (0, C(0.96, 0.90, 0.78)), (6, C(0.98, 0.80, 0.30))] as [(CGFloat, NSColor)] { g.oval(x + dx, y + 7, 3.4, 2.6, c) }
            g.clipped(CGPath(rect: CGRect(x: x - 14, y: y - 8, width: 28, height: 14), transform: nil)) { Chibi.sphere(g, x, y + 6, 24, 20, C(0.96, 0.96, 0.98)) }
            g.line(P(x - 10, y + 1), P(x + 10, y + 1), C(0.30, 0.46, 0.80), 1.2)
        default: break                                                        // 元宵（花灯娃另有装扮）与圣诞不加
        }
    }

    /// 三球叠起后的装扮：头饰 + 五官 / 衣带 + 手臂
    static func figureDecor(_ s: Season, head R: CGFloat, body B: CGFloat) -> (SKNode, SKNode) {
        let hn = SKNode(), bn = SKNode(); hn.zPosition = 0.5; bn.zPosition = 0.5
        let h = sprite("figH\(s.rawValue)", 120, 120, scale: 3) { g in       // 单位：头半径 = 30，圆心 (60,50)
            g.translateBy(x: 60, y: 50)
            func eyes(_ c: NSColor = Chibi.ink, r: CGFloat = 5) { for x in [-10.0, 10] as [CGFloat] { g.oval(x, 5, r, r * 1.25, c); g.oval(x + 1.2, 6.8, r * 0.36, r * 0.36, .white) } }
            func blush() { for x in [-17.0, 17] as [CGFloat] { g.oval(x, -4, 9, 5.4, Chibi.cheek) } }
            func grin(_ c: NSColor = C(0.62, 0.12, 0.16)) { g.curve(P(-7, -7), P(0, -14), P(7, -7), c, 2) }
            switch s.base {
            case .spring:
                for x in [-10.0, 10] as [CGFloat] { g.oval(x, 4, 13, 14, .white.a(0.82)) }; g.oval(0, -8, 22, 13, .white.a(0.6)); eyes(r: 6.4); blush(); grin()
                for i in 0..<9 { let a = 0.28 + CGFloat(i) / 8 * 2.58; leaf(g, cos(a) * 30, sin(a) * 28 + 2, 12, 6, rot: a + 0.9, Chibi.leaf); blossom(g, cos(a) * 30, sin(a) * 28 + 3, i % 2 == 0 ? 8.6 : 6.4, rot: a, outer: [C(1, 0.72, 0.80), C(1, 0.95, 0.96), C(1, 0.88, 0.50)][i % 3], inner: C(0.90, 0.34, 0.48)) }
            case .summer:
                for x in [-10.0, 10] as [CGFloat] { g.oval(x, 5, 13, 14, .white) }; eyes(r: 7); blush(); grin(C(0.92, 0.20, 0.24))
                lotusLeaf(g, 0, 27, 72, 24); g.curve(P(0, 30), P(-2, 38), P(5, 44), C(0.30, 0.58, 0.32), 3); lotus(g, 20, 27, 12)
            case .autumn:
                g.oval(0, -2, 44, 40, C(0.95, 0.80, 0.52)); for k in -4...4 { g.line(P(CGFloat(k) * 5, -20), P(CGFloat(k) * 5.4, 16), C(0.78, 0.58, 0.30, 0.35), 0.7) }
                eyes(r: 6); g.oval(0, -2, 6, 5, C(0.92, 0.46, 0.16)); blush(); g.curve(P(-11, -8), P(0, -18), P(11, -8), C(0.42, 0.20, 0.12), 1.6)
                for k in -2...2 { let x = CGFloat(k) * 4.4; g.line(P(x, -15 + abs(x) * 0.3), P(x, -10 + abs(x) * 0.34), C(0.42, 0.20, 0.12), 1.2) }
                g.scaleBy(x: 2.7, y: 2.7); Chibi.strawHat(g, 7.6, band: C(0.80, 0.26, 0.14)); maple(g, 8, 11.6, 4, rot: -0.4, C(0.88, 0.24, 0.12))
            case .winter where s.theme.noSnow:                                   // 元宵「花灯娃」：灯笼脑袋，金顶红穗，不用胡萝卜鼻子
                let rib = C(0.62, 0.08, 0.10).a(0.55)
                for k in -2...2 { let x = CGFloat(k) * 11; g.curve(P(x * 0.55, 29), P(x * 1.35, 0), P(x * 0.55, -29), rib, 1.4) }
                g.box(0, 30, 30, 7, 2.5, gold); g.box(0, 36, 6, 6, 1.5, gold.mix(.black, 0.2)); g.line(P(0, 39), P(0, 50), gold.mix(.black, 0.3), 1.4)
                g.box(0, -29, 26, 6, 2.5, gold)
                for (x, c) in [(-17.0, C(1, 0.86, 0.30)), (17, C(1, 0.86, 0.30))] as [(CGFloat, NSColor)] { g.radial(x, 34, 8, [c, c.a(0)]) }
                for x in [-10.0, 10] as [CGFloat] { g.oval(x, 5, 13, 14, C(1, 0.94, 0.86)) }
                eyes(r: 5.6); blush(); grin(C(0.70, 0.10, 0.16)); g.oval(0, -2, 5, 4, C(1, 0.62, 0.40))
            default:
                eyes(r: 5.4); blush(); grin(); g.fill(Chibi.poly([P(1, 1), P(20, -3), P(1, -5)]), C(0.97, 0.54, 0.14))
                g.box(1, -27, 52, 10, 5, red); g.at(13, -36, rot: -0.14) { g.box(0, -3, 10, 22, 2, red); g.text("福", 0, -3, 8, gold); g.line(P(-5, -12), P(5, -12), gold, 1.2) }
                let hat = CGMutablePath(); hat.move(to: P(-25, 20)); hat.addQuadCurve(to: P(25, 20), control: P(0, 72)); hat.closeSubpath(); g.fill(hat, red)   // 瓜皮帽
                for k in -2...2 { g.curve(P(0, 45), P(CGFloat(k) * 8, 36), P(CGFloat(k) * 11, 20), red.mix(.black, 0.28), 1.1) }
                g.box(0, 21, 52, 8, 3, C(0.14, 0.12, 0.14)); g.oval(0, 21, 8, 8, C(0.40, 0.78, 0.60)); g.oval(0, 47, 8, 8, gold)
            }
        }
        h.size = CGSize(width: 4 * R, height: 4 * R); h.position = CGPoint(x: 0, y: R * 10 / 30); hn.addChild(h)
        let b = sprite("figB\(s.rawValue)", 140, 90, scale: 3) { g in       // 单位：身半径 = 30，圆心 (70,45)
            g.translateBy(x: 70, y: 45)
            func arms(_ c: NSColor, _ w: CGFloat) { for k in [-1.0, 1.0] as [CGFloat] { g.curve(P(k * 25, 4), P(k * 42, 8), P(k * 52, 20), c, w); g.line(P(k * 45, 13), P(k * 46, 26), c, w * 0.8) } }
            switch s.base {
            case .spring:
                arms(C(0.46, 0.30, 0.20), 3.2); blossom(g, 53, 23, 7, outer: C(1, 0.76, 0.84), inner: C(0.9, 0.34, 0.5)); blossom(g, -53, 23, 7, outer: C(1, 0.94, 0.96), inner: C(0.94, 0.5, 0.6))
                g.oval(-9, 21, 20, 13, C(0.48, 0.72, 0.44), rot: 0.4); g.oval(9, 21, 20, 13, C(0.48, 0.72, 0.44), rot: -0.4); g.oval(0, 21, 8, 8, gold)
            case .summer:
                arms(C(0.30, 0.56, 0.30), 3.2); g.fill(Chibi.poly([P(-17, 25), P(17, 25), P(24, 0), P(0, -23), P(-24, 0)]), red); g.stroke(Chibi.poly([P(-17, 25), P(17, 25), P(24, 0), P(0, -23), P(-24, 0)]), gold, 2); g.text(s.bibChar, 0, 2, 24, gold)
            case .autumn:
                g.box(0, 10, 122, 4.6, 2, C(0.56, 0.36, 0.20)); for k in [-1.0, 1.0] as [CGFloat] { for a in -3...3 { g.line(P(k * 54, 10), P(k * 69, 10 + CGFloat(a) * 4), Chibi.straw, 1.4) }; g.box(k * 37, 9, 32, 17, 4, C(0.28, 0.42, 0.60)); g.box(k * 43, 4, 8, 7, 1, C(0.90, 0.60, 0.28)) }
                let v = Chibi.poly([P(-25, 24), P(25, 24), P(27, -18), P(-27, -18)]); g.fill(v, C(0.28, 0.42, 0.60)); g.line(P(0, 24), P(0, -18), C(0.18, 0.28, 0.44), 1.4); g.box(-12, -4, 12, 11, 1.5, C(0.90, 0.60, 0.28)); g.box(13, 7, 10, 9, 1.5, C(0.80, 0.30, 0.20)); g.box(0, -14, 54, 4, 1, Chibi.straw)
            case .winter where s.theme.noSnow:                                   // 灯娃身子：金箍、中国结扣子，一手提兔子灯
                arms(C(0.86, 0.66, 0.24), 3)
                for y in [18.0, -18] as [CGFloat] { g.box(0, y, 48 - abs(y) * 0.5, 4, 2, gold) }
                for y in [7.0, -5] as [CGFloat] { g.at(0, y, rot: .pi / 4) { g.box(0, 0, 6, 6, 1, gold) } }
                for x in [-4.0, 0, 4] as [CGFloat] { g.line(P(x, -30), P(x * 1.3, -42), C(0.86, 0.14, 0.16), 1.4) }
                g.radial(53, 6, 18, [C(1, 0.8, 0.4, 0.6), C(1, 0.7, 0.4, 0)]); g.oval(53, 4, 20, 14, C(1, 0.97, 0.94)); g.line(P(44, 4), P(62, 4), C(0.92, 0.26, 0.24), 2)
                for e in [-2.5, 2.5] as [CGFloat] { g.oval(59 + e, 14, 4, 11, C(1, 0.97, 0.94)) }; g.line(P(50, 22), P(53, 11), gold, 1)
            default:
                arms(C(0.40, 0.26, 0.16), 3); for y in [13.0, 1, -11] as [CGFloat] { g.oval(0, y, 5, 5, C(0.16, 0.12, 0.14)); g.curve(P(-9, y), P(0, y + 2.4), P(9, y), red, 1.8) }
                lantern(g, 53, 2, 20, red, char: "福"); g.line(P(50, 18), P(53, 10), gold, 1)
            }
            figureFestivalItem(g, s)                                          // 左手拿着本节日的物件，同季节的节日也能分清
        }
        b.size = CGSize(width: B * 140 / 30, height: B * 3); bn.addChild(b)
        return (hn, bn)
    }
}

extension SnowScene {
    // MARK: 当季飘落物

    func dressSeasonFlake(_ f: Flake, layer li: Int, burst: Bool) {
        let s = Season.current, th = s.theme
        guard !s.isChristmas else { return }
        if dressFestivalToken(f, burst: burst) { return }
        func leafy(_ tx: SKTexture?, _ k: CGFloat) {
            f.leafy = true
            f.node.texture = tx
            f.node.zRotation = rnd(0, 6.28)
            f.spin = rnd(0.5, 1.9) * (Bool.random() ? 1 : -1)
            f.baseVisualSize = f.size * k
            f.vel.dy *= th.fallScale
            f.swayAmp *= th.swayScale
            f.swayFreq = rnd(0.7, 1.5)
            f.baseAlpha = min(1, f.baseAlpha + 0.18)
        }
        switch s.base {
        case .spring:
            f.sparkle = CGFloat.random(in: 0...1) < 0.15
            f.sparkle ? leafy(sparkTexs.randomElement(), 2.9) : leafy(fallTexs.randomElement(), 2.7)
        case .autumn:
            f.sparkle = CGFloat.random(in: 0...1) < 0.30
            f.sparkle ? leafy(sparkTexs.randomElement(), 1.7) : leafy(fallTexs.randomElement(), 3.2)
            if burst { f.vel.dx = 0; f.swayAmp *= 1.5; f.spin *= 2.4 }
        case .summer:
            f.sparkle = false
            if burst {
                f.rain = true
                f.node.texture = Art.rainTexture
                f.node.zRotation = -0.06
                f.baseVisualSize = rnd(26, 46); f.baseAlpha = rnd(0.5, 0.85)
                f.vel.dy = -rnd(760, 1050); f.swayAmp = 0; f.windFactor = 0.4
            } else if CGFloat.random(in: 0...1) < 0.42 {
                f.firefly = true
                f.node.texture = Art.fireflyTexture
                f.node.zRotation = 0; f.node.zPosition = 7.5
                f.baseVisualSize = rnd(10, 22); f.life = rnd(7, 16)
                f.node.size = CGSize(width: f.baseVisualSize, height: f.baseVisualSize); f.node.alpha = 0
                f.vel = CGVector(dx: rnd(-26, 26), dy: rnd(-12, 16))
            } else { leafy(fallTexs.randomElement(), 2.9) }
        case .winter:
            if li == 2 && CGFloat.random(in: 0...1) < 0.13 { f.sparkle = false; leafy(sparkTexs.first, 1.7); f.vel.dy *= 0.7; f.swayAmp *= 1.6 }
        case .christmas: break
        }
        if f.firefly { f.node.position = CGPoint(x: rnd(0, size.width), y: rnd(size.height * 0.04, size.height * 0.62)) }
    }

    /// 萤火：随性游走、一明一灭；光标靠近时会慢慢聚拢过来
    func stepFirefly(_ f: Flake, _ dt: CGFloat) -> Bool {
        f.life -= dt
        guard f.life > 0 else { return false }
        var p = f.node.position
        f.vel.dx += (cos(t * f.swayFreq + f.phase) * 34 - f.vel.dx * 0.5) * dt
        f.vel.dy += (sin(t * f.swayFreq * 1.3 + f.phase * 2) * 26 - f.vel.dy * 0.6) * dt
        let dx = lastGarlandMouse.x - p.x, dy = lastGarlandMouse.y - p.y, d = hypot(dx, dy)
        if d < 190, d > 26 { f.vel.dx += dx / d * 70 * dt; f.vel.dy += dy / d * 70 * dt }
        p.x += (f.vel.dx + Cfg.windBias * 24) * dt; p.y += f.vel.dy * dt
        if p.y < 22 { f.vel.dy = abs(f.vel.dy) + 4 } else if p.y > size.height * 0.72 { f.vel.dy -= 30 * dt }
        if p.x < -30 { p.x = size.width + 20 } else if p.x > size.width + 30 { p.x = -20 }
        f.node.position = p
        let pulse = 0.28 + 0.72 * pow(max(0, 0.5 + 0.5 * sin(t * (1.6 + f.swayFreq) + f.phase * 3)), 1.6)
        f.node.alpha = pulse * min(1, f.life / 1.4)
        return true
    }

    func spawnSplash(at p: CGPoint) {
        guard activeGlints < 60 else { return }
        activeGlints += 1
        let r = SKSpriteNode(texture: Art.tex("ring", 32, 14, scale: 2) { g in
            g.addEllipse(in: CGRect(x: 2, y: 2, width: 28, height: 10)); g.setStrokeColor(C(0.82, 0.95, 1, 0.9).cgColor); g.setLineWidth(1.6); g.strokePath()
        })
        r.size = CGSize(width: 16, height: 7); r.position = p; r.zPosition = 6; r.setScale(0.3); world.addChild(r)
        r.run(.sequence([.group([.scale(to: 1.5, duration: 0.34), .fadeOut(withDuration: 0.34)]), .removeFromParent()])) { [weak self] in self?.activeGlints -= 1 }
    }

    /// 太阳雨里的彩虹
    func showRainbow() {
        let w = min(size.width * 0.62, 1100)
        let n = Art.sprite("rainbow", 600, 300, scale: 2, anchor: CGPoint(x: 0.5, y: 0), at: CGPoint(x: size.width * 0.56, y: size.height * 0.30), z: -1) { g in
            let cols = [C(0.98, 0.36, 0.36), C(1, 0.62, 0.28), C(1, 0.90, 0.40), C(0.46, 0.86, 0.50), C(0.36, 0.72, 0.98), C(0.50, 0.50, 0.94), C(0.78, 0.50, 0.92)]
            for (i, c) in cols.enumerated() { g.addArc(center: P(300, 0), radius: 290 - CGFloat(i) * 8, startAngle: 0, endAngle: .pi, clockwise: false); g.setStrokeColor(c.a(0.5).cgColor); g.setLineWidth(8.6); g.strokePath() }
            g.setBlendMode(.destinationOut); g.clip(to: CGRect(x: 0, y: 0, width: 600, height: 130)); g.linear(P(0, 0), P(0, 130), [.black, .black.a(0)])
        }
        n.size = CGSize(width: w, height: w / 2); n.alpha = 0; world.addChild(n)
        n.run(.sequence([.wait(forDuration: 0.8), .fadeAlpha(to: 0.85, duration: 1.4), .wait(forDuration: 3.4), .fadeOut(withDuration: 2), .removeFromParent()]))
    }

    // MARK: 飞鸟

    enum Bird: Sendable { case swallow, crane, goose, magpie }

    static func makeBird(_ b: Bird, phase: Double) -> SKNode {
        let n = SKNode()
        let navy = C(0.14, 0.18, 0.34), k = "bird\(b)"
        n.addChild(Art.sprite(k, 120, 60, scale: 3, z: 1) { g in
            g.translateBy(x: 60, y: 30)
            @MainActor func body(_ w: CGFloat, _ h: CGFloat, _ c: NSColor) { Chibi.sphere(g, 0, 0, w, h, c) }
            switch b {
            case .swallow:
                for s in [2.4, -2.4] as [CGFloat] { g.fill(Chibi.poly([P(-8, 2), P(-34, s * 3.4), P(-9, -2.6)]), navy) }
                body(30, 12, navy); g.oval(3, -3, 20, 6, .white); Chibi.sphere(g, 14, 2, 11, 10, navy); g.oval(16.6, -1, 5.4, 4, C(0.90, 0.40, 0.22)); g.fill(Chibi.poly([P(18.4, 3.4), P(24, 1.6), P(18.4, 0.6)]), Chibi.ink); g.oval(16, 3.4, 1.7, 1.7, .white); g.oval(16.3, 3.4, 1, 1, Chibi.ink)
            case .crane:
                for y in [-2.0, -4] as [CGFloat] { g.line(P(-14, y), P(-52, y * 1.6 + 1), Chibi.ink, 1.3) }
                g.curve(P(12, 1), P(26, -5), P(38, 7), .white, 5); g.curve(P(24, -0.6), P(32, 2), P(38, 7), C(0.20, 0.18, 0.22), 3.4); body(36, 13, .white); g.fill(Chibi.poly([P(-12, 4), P(-27, 1), P(-12, -4)]), C(0.16, 0.15, 0.18))
                g.oval(39, 8, 8, 6.4, .white); g.oval(39.6, 10.4, 5, 2.6, Art.red); g.fill(Chibi.poly([P(42, 9), P(55, 7), P(42, 6.4)]), C(0.46, 0.46, 0.38)); g.oval(40.6, 8, 1.4, 1.4, Chibi.ink)
            case .goose:
                let c = C(0.56, 0.45, 0.36); g.curve(P(10, 1), P(22, 0), P(32, 4), C(0.36, 0.28, 0.23), 4.6); body(36, 14, c); g.oval(0, -3.4, 26, 7, C(0.90, 0.85, 0.78)); g.fill(Chibi.poly([P(-12, 4), P(-28, 1), P(-12, -3)]), C(0.28, 0.22, 0.20))
                g.oval(33, 4.6, 9, 7, C(0.36, 0.28, 0.23)); g.oval(31.6, 2.8, 4, 3, .white); g.fill(Chibi.poly([P(36.6, 6), P(44, 4), P(36.6, 2.6)]), C(0.95, 0.60, 0.22)); g.oval(34.6, 5.6, 1.4, 1.4, .white)
            case .magpie:
                g.fill(Chibi.poly([P(-8, 3), P(-46, 4), P(-48, 0), P(-10, -3)]), C(0.10, 0.22, 0.36)); body(30, 13, C(0.10, 0.10, 0.14)); g.oval(-1, -3, 22, 7, .white); Chibi.sphere(g, 14, 3, 12, 11, C(0.10, 0.10, 0.14)); g.fill(Chibi.poly([P(19, 4.4), P(27, 2.6), P(19, 1)]), Chibi.ink); g.oval(16.4, 4.4, 1.8, 1.8, .white)
                g.line(P(22, 2), P(26, 8), C(0.34, 0.22, 0.18), 0.9); for (x, y) in [(26, 8), (24.6, 5.4), (27.6, 10)] as [(CGFloat, CGFloat)] { Art.blossom(g, x, y, 2.6, outer: C(0.94, 0.26, 0.34), inner: C(0.7, 0.06, 0.16)) }
            }
        })
        let wing: @MainActor (CGContext) -> Void = { g in       // 翼根在 (30,4)，向上展开
            func w(_ pts: [(CGPoint, CGPoint)], _ a: NSColor, _ c: NSColor) { let p = CGMutablePath(); p.move(to: P(40, 4)); for q in pts { p.addQuadCurve(to: q.1, control: q.0) }; p.closeSubpath(); g.clipped(p) { g.linear(P(0, 4), P(0, 54), [a, a, c], [0, 0.5, 1]); for i in 0..<6 { g.line(P(34 - CGFloat(i) * 2, 4), P(26 - CGFloat(i) * 5, 56), c.a(0.35), 0.8) } } }
            switch b {
            case .swallow: w([(P(40, 30), P(8, 54)), (P(16, 24), P(20, 4))], navy, navy.mix(.white, 0.18))
            case .crane: w([(P(46, 36), P(26, 56)), (P(12, 50), P(6, 38)), (P(16, 24), P(16, 4))], .white, C(0.14, 0.13, 0.17))
            case .goose: w([(P(44, 34), P(22, 56)), (P(12, 40), P(14, 26)), (P(18, 16), P(18, 4))], C(0.56, 0.45, 0.36), C(0.26, 0.20, 0.18))
            case .magpie: w([(P(44, 30), P(22, 46)), (P(10, 36), P(14, 22)), (P(18, 14), P(20, 4))], C(0.12, 0.24, 0.42), C(0.94, 0.95, 1))
            }
        }
        for (z, dx, a) in [(2, 0, 1), (0, 5, 0.82)] as [(CGFloat, CGFloat, CGFloat)] {
            let s = Art.sprite(k + "w", 60, 58, scale: 3, anchor: CGPoint(x: 0.5, y: 4 / 58), at: CGPoint(x: dx - 1, y: 2), z: z, wing)
            s.alpha = a; n.addChild(s)
            let d: Double = b == .crane || b == .goose ? 0.42 : 0.20
            let up = SKAction.scaleY(to: 1, duration: d), dn = SKAction.scaleY(to: -0.62, duration: d); up.timingMode = .easeInEaseOut; dn.timingMode = .easeInEaseOut
            s.run(.sequence([.wait(forDuration: phase), .repeatForever(.sequence([dn, up] + (b == .swallow ? [.wait(forDuration: 0.12)] : [])))]))
        }
        return n
    }

    // MARK: 飞行彩蛋（朝右绘制，引擎按方向镜像）

    static func makeSeasonFlyer(_ s: Season, grand: Bool) -> SKNode {
        if let f = makeFestivalFlyer(s, grand: grand) { return f }
        let n = SKNode()
        guard grand else {
            let (b, spots, k): (Bird, [(CGFloat, CGFloat, CGFloat)], CGFloat) = {
                switch s.base {
                case .spring: return (.swallow, [(50, 0, 1), (0, 30, 0.82), (-14, -26, 0.9), (-66, 8, 0.74), (-96, 40, 0.66)], 0.92)
                case .summer: return (.crane, [(60, 0, 1), (-30, 34, 0.84), (-84, -20, 0.76)], 1.05)
                case .autumn: return (.goose, [(80, 0, 1), (36, 24, 0.92), (36, -24, 0.92), (-8, 48, 0.84), (-8, -48, 0.84), (-52, 72, 0.76), (-52, -72, 0.76)], 0.72)
                default: return (.magpie, [(46, 6, 1), (-14, 34, 0.86), (-30, -22, 0.92), (-92, 10, 0.78)], 0.95)
                }
            }()
            for (i, p) in spots.enumerated() {
                let bird = makeBird(b, phase: Double(i) * 0.09); bird.position = CGPoint(x: p.0, y: p.1); bird.setScale(p.2 * k); n.addChild(bird)
                bird.run(.repeatForever(.sequence([.moveBy(x: 5, y: 7, duration: 0.7 + Double(i) * 0.07), .moveBy(x: -5, y: -7, duration: 0.7 + Double(i) * 0.07)])))
            }
            return n
        }
        switch s.base {
        case .spring: buildPhoenix(n)
        case .summer: buildDragonBoat(n)
        case .autumn: buildMoonFairy(n)
        default: buildDragon(n)
        }
        return n
    }

    private static func wave(_ node: SKNode, _ period: Double, _ body: @escaping (CGFloat) -> Void) {
        node.run(.repeatForever(.customAction(withDuration: period) { _, e in body(e / CGFloat(period) * .pi * 2) }))
    }

    private static func buildPhoenix(_ n: SKNode) {
        n.addChild(Art.glow(330, C(1, 0.66, 0.26), 0.42, z: -2))
        let cols = [C(0.96, 0.34, 0.24), C(1, 0.66, 0.22), C(0.98, 0.46, 0.56), C(1, 0.82, 0.36), C(0.38, 0.74, 0.66)]
        for i in 0..<7 {                                    // 飘带状尾羽
            let L: CGFloat = 170 - abs(CGFloat(i) - 3) * 16, c = cols[i % 5]
            let f = Art.sprite("phxT\(i)", L, 40, scale: 3, anchor: CGPoint(x: 1, y: 0.5), at: CGPoint(x: -26, y: (CGFloat(i) - 3) * 2.4), z: -1) { g in
                let p = CGMutablePath(); p.move(to: P(L, 20)); p.addCurve(to: P(20, 22), control1: P(L * 0.66, 38), control2: P(L * 0.34, 4)); p.addCurve(to: P(L, 18), control1: P(L * 0.36, -2), control2: P(L * 0.64, 30)); p.closeSubpath()
                g.clipped(p) { g.linear(P(L, 0), P(0, 0), [C(1, 0.84, 0.40), c, c]) }; g.stroke(p, c.a(0.8), 1.4)
                Art.leaf(g, 34, 21, -30, 18, rot: 0, c); g.oval(17, 21, 13, 12, gold_); g.oval(16, 21, 8, 7.4, C(0.20, 0.56, 0.62)); g.oval(15.4, 21, 3.6, 3.4, C(0.12, 0.16, 0.38))
            }
            n.addChild(f)
            let base = (CGFloat(i) - 3) * 0.115
            wave(f, 2.4) { f.zRotation = base + 0.09 * sin($0 + CGFloat(i) * 0.6); f.yScale = 1 + 0.35 * sin($0 + CGFloat(i)) }
        }
        n.addChild(Art.sprite("phxB", 150, 100, scale: 3, z: 1) { g in
            g.translateBy(x: 65, y: 42)
            let p = CGMutablePath(); p.move(to: P(-40, 2)); p.addCurve(to: P(38, 26), control1: P(-18, -24), control2: P(28, -20)); p.addQuadCurve(to: P(30, 30), control: P(38, 30)); p.addCurve(to: P(-40, 2), control1: P(20, 8), control2: P(-10, 22)); p.closeSubpath()
            g.clipped(p) { g.linear(P(-10, 20), P(20, -16), [C(0.95, 0.34, 0.22), C(1, 0.60, 0.24), C(1, 0.86, 0.46)]); for i in 0..<16 { let x = -26 + CGFloat(i % 8) * 7, y = -6 + CGFloat(i / 8) * 8; g.addArc(center: P(x + CGFloat(i / 8) * 4, y), radius: 4, startAngle: 2.4, endAngle: 5.4, clockwise: false); g.setStrokeColor(C(0.70, 0.18, 0.12, 0.55).cgColor); g.setLineWidth(0.9); g.strokePath() } }
            for (i, a) in [2.4, 2.05, 1.7].enumerated() { g.curve(P(36, 36), P(36 + cos(a) * 14, 36 + sin(a) * 18), P(36 + cos(a + 0.3) * 26, 34 + sin(a + 0.3) * 24), cols[i], 2); g.oval(36 + cos(a + 0.3) * 26, 34 + sin(a + 0.3) * 24, 5, 5, gold_) }
            Chibi.sphere(g, 38, 31, 19, 17, C(0.97, 0.46, 0.24)); g.fill(Chibi.poly([P(46, 34), P(61, 29), P(45, 27.4)]), C(1, 0.80, 0.26)); g.curve(P(38, 33), P(42, 36), P(45, 33), .white, 2.6); g.oval(42, 33, 3.6, 4, Chibi.ink); g.oval(42.8, 34, 1.3, 1.3, .white); g.fill(Chibi.poly([P(41, 25), P(46, 25), P(43, 17)]), Art.red)
        })
        for (z, sc) in [(2.0, 1.0), (-0.5, 0.86)] as [(CGFloat, CGFloat)] {
            let w = Art.sprite("phxW", 130, 120, scale: 3, anchor: CGPoint(x: 0.72, y: 0.06), at: CGPoint(x: 6, y: 4), z: z) { g in
                for i in 0..<9 { let a = 1.50 + CGFloat(i) * 0.145, L = 112 - abs(CGFloat(i) - 2) * 8; g.at(94, 8, rot: a) { Art.leaf(g, 0, 0, L, 22, rot: 0, [C(0.94, 0.30, 0.22), C(1, 0.56, 0.22), C(0.96, 0.40, 0.46)][i % 3]); g.oval(L * 0.80, 0, 10, 7, gold_); g.oval(L * 0.80, 0, 5, 4, C(0.20, 0.56, 0.62)) } }
                for i in 0..<7 { g.at(94, 8, rot: 1.55 + CGFloat(i) * 0.17) { Art.leaf(g, 0, 0, 58, 15, rot: 0, i % 2 == 0 ? C(1, 0.78, 0.32) : C(0.98, 0.50, 0.24)) } }
            }
            w.setScale(sc); n.addChild(w)
            wave(w, 1.3) { w.yScale = sc * (0.30 + 0.72 * cos($0)); w.zRotation = 0.10 * sin($0) }
        }
    }
    private static var gold_: NSColor { C(1, 0.82, 0.32) }

    private static func buildDragonBoat(_ n: SKNode) {
        n.addChild(Art.glow(340, C(0.50, 0.96, 0.82), 0.28, z: -2))
        let cloud = Art.sprite("boatC", 330, 60, scale: 2, at: CGPoint(x: 0, y: -42), z: 3) { g in
            for i in 0..<3 { Art.cloud(g, 62 + CGFloat(i) * 104, 26, 54, C(0.90, 0.99, 0.98, 0.94), C(0.30, 0.66, 0.70, 0.8)) }
        }
        n.addChild(cloud); wave(cloud, 2.6) { cloud.position.x = 8 * sin($0) }
        for i in 0..<4 {                                   // 桨手：当季伙伴
            let m = SKNode(); m.position = CGPoint(x: -72 + CGFloat(i) * 40, y: -4); m.zPosition = 0.5
            let k = [0, 3, 2, 1][i]
            m.addChild(Art.sprite("bud1\(k)b", 34, 26, scale: 4, anchor: CGPoint(x: 0.5, y: 2 / 26), z: 1) { g in g.at(17, 2) { Chibi.torso(g, .summer, k) } })
            m.addChild(Art.sprite("bud1\(k)h", 36, 42, scale: 4, anchor: CGPoint(x: 0.5, y: 15 / 42), at: CGPoint(x: 2.4, y: 24), z: 2) { g in g.at(18, 15) { Chibi.head(g, .summer, k) } })
            n.addChild(m); wave(m, 0.9) { m.zRotation = -0.10 + 0.10 * sin($0) }
            let oar = Art.sprite("oar", 10, 66, scale: 3, anchor: CGPoint(x: 0.5, y: 0.8), at: CGPoint(x: -58 + CGFloat(i) * 40, y: 12), z: 4) { g in g.line(P(5, 18), P(5, 64), C(0.66, 0.42, 0.22), 2.4); g.box(5, 11, 8, 20, 3.4, Art.red); g.box(5, 12, 5, 3, 1, gold_) }
            n.addChild(oar); wave(oar, 0.9) { oar.zRotation = 0.55 * cos($0) }
        }
        n.addChild(Art.sprite("boatH", 330, 130, scale: 3, z: 2) { g in
            g.translateBy(x: 165, y: 56)
            g.curve(P(92, 6), P(112, 6), P(122, 26), C(0.22, 0.70, 0.58), 17); g.curve(P(98, 2), P(118, 4), P(127, 22), C(0.98, 0.90, 0.58), 5)
            let teal = C(0.16, 0.60, 0.52)
            let h = CGMutablePath(); h.move(to: P(-128, 22)); h.addCurve(to: P(104, 10), control1: P(-92, -44), control2: P(70, -44)); h.addLine(to: P(96, 2)); h.addCurve(to: P(-118, 8), control1: P(50, -6), control2: P(-60, -8)); h.closeSubpath()
            let hull = CGMutablePath(); hull.move(to: P(-128, 24)); hull.addCurve(to: P(112, 16), control1: P(-96, -46), control2: P(76, -46)); hull.addQuadCurve(to: P(-128, 24), control: P(-4, -16)); hull.closeSubpath()
            g.clipped(hull) {
                g.linear(P(0, 10), P(0, -30), [C(0.34, 0.82, 0.66), teal, C(0.08, 0.34, 0.36)])
                for r in 0..<5 { for c in 0..<26 { g.addArc(center: P(-122 + CGFloat(c) * 10 + CGFloat(r % 2) * 5, 6 - CGFloat(r) * 7), radius: 5.6, startAngle: .pi, endAngle: 0, clockwise: false); g.setStrokeColor(C(0.98, 0.86, 0.42, 0.6).cgColor); g.setLineWidth(0.9); g.strokePath() } }
            }
            g.curve(P(-128, 24), P(-4, -16), P(112, 16), gold_, 4); g.curve(P(-128, 24), P(-4, -18), P(112, 16), Art.red, 1.4)
            for i in 0..<5 { g.at(-126, 22, rot: 1.5 + CGFloat(i) * 0.28) { Art.leaf(g, 0, 0, 30 - CGFloat(i) * 2, 10, rot: 0, i % 2 == 0 ? Art.red : gold_) } }
            g.at(124, 26, scale: 0.95) { dragonHead(g, C(0.22, 0.70, 0.58), C(0.98, 0.50, 0.22)) }
            g.line(P(-96, 8), P(-96, 58), C(0.60, 0.38, 0.20), 2.4); g.fill(Chibi.poly([P(-96, 58), P(-128, 50), P(-96, 38)]), Art.red); g.oval(-106, 49, 8, 8, gold_)
            g.box(92, 14, 15, 15, 3, Art.red); g.oval(92, 22, 15, 5, C(1, 0.94, 0.80))
        })
    }

    /// 龙头：颈根在原点，朝右
    static func dragonHead(_ g: CGContext, _ c: NSColor, _ mane: NSColor) {
        for i in 0..<8 { g.at(-4, 6, rot: 1.5 + CGFloat(i) * 0.24) { Art.leaf(g, 0, 0, 30 - abs(CGFloat(i) - 3) * 2, 10, rot: 0, i % 2 == 0 ? mane : gold_) } }
        for d in [0.0, 7] as [CGFloat] { g.curve(P(-2 + d, 14), P(-4 + d, 28), P(-16 + d, 34), gold_, 3.2); g.curve(P(-5 + d, 24), P(d, 29), P(d + 1, 34), gold_, 2.2) }
        g.fill(Chibi.poly([P(4, -2), P(26, -9), P(30, -5), P(10, 2)]), c.mix(.black, 0.15)); g.fill(Chibi.poly([P(8, 0), P(27, -5), P(29, 1), P(10, 4)]), C(0.80, 0.14, 0.16))
        Chibi.sphere(g, 1, 5, 28, 24, c); Chibi.sphere(g, 18, 6, 26, 14, c); Chibi.sphere(g, 28, 8, 11, 11, c.mix(.white, 0.12)); g.oval(30, 9, 3, 2.2, c.mix(.black, 0.5))
        for x in [14.0, 19, 24] as [CGFloat] { g.fill(Chibi.poly([P(x, 0.6), P(x + 3.4, 0.2), P(x + 1.6, -4)]), .white) }
        g.curve(P(1, 15), P(8, 20), P(14, 14), mane, 3.4); g.oval(8, 10, 10, 10, .white); g.oval(9.4, 10, 6, 7, Chibi.ink); g.oval(10.8, 12, 2.2, 2.2, .white)
        g.curve(P(28, 4), P(40, 6), P(44, -6), gold_, 1.7); g.curve(P(26, 2), P(34, -8), P(28, -18), gold_, 1.5)
        for i in 0..<4 { g.at(4 + CGFloat(i) * 4, -5, rot: -1.9 + CGFloat(i) * 0.14) { Art.leaf(g, 0, 0, 13, 5, rot: 0, mane) } }
    }

    private static func buildMoonFairy(_ n: SKNode) {
        let moon = SKSpriteNode(texture: Art.moonTexture); moon.size = CGSize(width: 150, height: 150); moon.position = CGPoint(x: -18, y: 24); moon.zPosition = -1; moon.alpha = 0.96
        n.addChild(Art.glow(380, C(1, 0.88, 0.56), 0.5, at: CGPoint(x: -18, y: 24), z: -2)); n.addChild(moon)
        for (i, c) in [C(1, 0.82, 0.42), C(0.86, 0.80, 1)].enumerated() {
            let r = Art.sprite("ribbon\(i)", 170, 50, scale: 3, anchor: CGPoint(x: 1, y: 0.5), at: CGPoint(x: -10, y: 22 + CGFloat(i) * 8), z: CGFloat(i) * 2 + 0.4) { g in
                let p = CGMutablePath(); p.move(to: P(170, 25)); p.addCurve(to: P(4, 30), control1: P(120, 60), control2: P(60, -14)); p.addCurve(to: P(170, 20), control1: P(62, -4), control2: P(118, 50)); p.closeSubpath(); g.clipped(p) { g.linear(P(170, 0), P(0, 0), [c, c.a(0.5)]) }; g.stroke(p, c.a(0.8), 1.6)
            }
            n.addChild(r); wave(r, 2.8) { r.zRotation = 0.12 * sin($0 + CGFloat(i) * 1.6) - 0.04 + CGFloat(i) * 0.1; r.yScale = 1 + 0.4 * cos($0 + CGFloat(i)) }
        }
        for (k, x, sc) in [(5, 14, 1.55), (0, 62, 0.98)] as [(Int, CGFloat, CGFloat)] {
            let m = SKNode(); m.position = CGPoint(x: x, y: -26); m.setScale(sc); m.zPosition = 1
            m.addChild(Art.sprite("bud2\(k)b", 34, 26, scale: 6, anchor: CGPoint(x: 0.5, y: 2 / 26), z: 1) { g in g.at(17, 2) { Chibi.torso(g, .autumn, k) } })
            m.addChild(Art.sprite("bud2\(k)h", 36, 42, scale: 6, anchor: CGPoint(x: 0.5, y: 15 / 42), at: CGPoint(x: 2.4, y: 24), z: 2) { g in g.at(18, 15) { Chibi.head(g, .autumn, k) } })
            let p = Art.sprite("bud2\(k)p", 34, 40, scale: 6, anchor: CGPoint(x: 12.0 / 34, y: 12.0 / 40), at: CGPoint(x: 7, y: 11), z: 3) { Chibi.paw($0, .autumn, k) }
            m.addChild(p); wave(p, 2) { p.zRotation = 0.16 * sin($0) }
            n.addChild(m)
        }
        let cl = Art.sprite("fairyC", 220, 80, scale: 3, at: CGPoint(x: 22, y: -42), z: 5) { g in Art.cloud(g, 62, 36, 50, C(1, 0.97, 0.90, 0.97), C(0.86, 0.62, 0.36, 0.9)); Art.cloud(g, 150, 40, 56, C(1, 0.98, 0.93, 0.98), C(0.86, 0.62, 0.36, 0.9)); Art.cloud(g, 104, 26, 50, C(1, 0.95, 0.86, 0.98), C(0.86, 0.62, 0.36, 0.9)) }
        n.addChild(cl); wave(cl, 3) { cl.position.x = 22 + 4 * sin($0) }
    }

    private static func buildDragon(_ n: SKNode) {
        n.addChild(Art.glow(420, C(1, 0.74, 0.26), 0.34, at: CGPoint(x: -40, y: 0), z: -3))
        let gold = C(0.98, 0.74, 0.22), seg = 26
        var segs: [SKSpriteNode] = []
        for i in 0..<seg {
            let f = CGFloat(i) / CGFloat(seg - 1), d = 30 * (1 - 0.72 * f * f) * (i < 2 ? 0.92 : 1)
            let s = Art.sprite("drgS", 40, 52, scale: 3, anchor: CGPoint(x: 0.5, y: 20 / 52), z: -0.02 * CGFloat(i)) { g in
                g.fill(Chibi.poly([P(8, 34), P(16, 51), P(22, 38), P(30, 49), P(32, 33)]), Art.red)
                Chibi.sphere(g, 20, 20, 39, 39, gold); g.clipped(CGPath(ellipseIn: CGRect(x: 0.5, y: 0.5, width: 39, height: 39), transform: nil)) {
                    g.oval(20, 1, 36, 16, C(1, 0.93, 0.66)); for r in 0..<3 { for c in 0..<5 { g.addArc(center: P(2 + CGFloat(c) * 9 + CGFloat(r % 2) * 4.5, 16 + CGFloat(r) * 7), radius: 5, startAngle: .pi * 0.5, endAngle: .pi * 1.5, clockwise: false); g.setStrokeColor(C(0.82, 0.42, 0.10, 0.7).cgColor); g.setLineWidth(1.2); g.strokePath() } }
                }
            }
            s.size = CGSize(width: d, height: d * 1.3); n.addChild(s); segs.append(s)
        }
        let legs = [5, 15].flatMap { i in [-1.0, 1.0].map { (i, CGFloat($0)) } }.map { item -> (Int, SKSpriteNode) in
            let l = Art.sprite("drgL", 26, 34, scale: 3, anchor: CGPoint(x: 0.4, y: 1), z: item.1 > 0 ? 0.2 : -1) { g in g.curve(P(10, 34), P(4, 20), P(14, 12), gold, 7); for a in [-0.5, 0.1, 0.7] as [CGFloat] { g.at(14, 11, rot: a) { g.curve(.zero, P(7, 0), P(9, -6), C(1, 0.95, 0.80), 2.4) } } }
            n.addChild(l); return (item.0, l)
        }
        let tail = Art.sprite("drgT", 60, 50, scale: 3, anchor: CGPoint(x: 1, y: 0.5), z: -0.6) { g in for i in 0..<5 { g.at(58, 25, rot: .pi - 0.6 + CGFloat(i) * 0.3) { Art.leaf(g, 0, 0, 52 - abs(CGFloat(i) - 2) * 6, 14, rot: 0, i % 2 == 0 ? Art.red : gold) } } }
        n.addChild(tail)
        let head = Art.sprite("drgH", 110, 80, scale: 4, anchor: CGPoint(x: 0.4, y: 0.45), z: 1) { g in g.at(44, 34, scale: 1.1) { dragonHead(g, gold, Art.red) } }
        n.addChild(head)
        let pearl = SKNode(); pearl.addChild(Art.glow(64, C(1, 0.88, 0.56), 0.95)); pearl.addChild(Art.sprite("pearl", 22, 22, z: 1) { Chibi.sphere($0, 11, 11, 20, 20, C(1, 0.94, 0.82)) }); n.addChild(pearl)
        func place(_ ph: CGFloat) {
            func pos(_ u: CGFloat) -> CGPoint { CGPoint(x: 96 - u * 11, y: 24 * sin(ph - u * 0.46) * min(1, 0.45 + u * 0.06)) }
            for (i, s) in segs.enumerated() { let a = pos(CGFloat(i)), b = pos(CGFloat(i) + 1); s.position = a; s.zRotation = atan2(a.y - b.y, a.x - b.x) }
            for (i, l) in legs { l.position = CGPoint(x: segs[i].position.x, y: segs[i].position.y - 6); l.zRotation = 0.3 * sin(ph + CGFloat(i)) + segs[i].zRotation }
            tail.position = segs[seg - 1].position; tail.zRotation = segs[seg - 1].zRotation + 0.14 * sin(ph * 2)
            head.position = pos(-1); head.zRotation = segs[0].zRotation * 0.5
            pearl.position = CGPoint(x: 178 + 5 * cos(ph), y: 8 + 13 * sin(ph - 0.9))
        }
        place(0); wave(n, 2.6) { place($0) }
    }

    // MARK: 小奇遇（替代流星）：蝶群 / 蜻蜓与流星 / 孔明灯 / 烟花

    func spawnSeasonWonder() {
        let s = Season.current, W = size.width, H = size.height
        if spawnFestivalWonder(s, W, H) { return }
        switch s == .lantern ? Look.autumn : (s == .national || s == .springFestival) ? Look.winter : s.base {   // 元宵放孔明灯，春节与国庆放烟花
        case .spring:
            let ltr = Bool.random(), y0 = rnd(H * 0.30, H * 0.75)
            for i in 0..<4 {
                let n = SKNode(); let c = [C(1, 0.70, 0.30), C(0.62, 0.74, 1), C(1, 0.58, 0.74), C(0.96, 0.92, 0.60)][i]
                for (sx, z) in [(1.0, 1.0), (-1.0, 0.0)] as [(CGFloat, CGFloat)] {
                    let w = Art.sprite("bfly\(i)", 20, 28, anchor: CGPoint(x: 0, y: 0.5), z: z) { g in
                        for (y, a, L, wd) in [(16, 0.75, 19, 14), (12, -0.75, 14, 11)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] { g.at(0.5, y, rot: a) { g.oval(L * 0.5, 0, L, wd, C(0.24, 0.14, 0.16)); g.oval(L * 0.5, 0, L * 0.86, wd * 0.78, c); g.oval(L * 0.68, 0, L * 0.24, wd * 0.3, .white.a(0.85)) } }
                    }
                    w.xScale = sx; n.addChild(w)
                    w.run(.repeatForever(.sequence([.scaleX(to: sx * 0.2, duration: 0.13), .scaleX(to: sx, duration: 0.13)])))
                }
                n.addChild(Art.sprite("bflyB", 4, 20, z: 2) { g in g.oval(2, 9, 2.6, 13, C(0.24, 0.14, 0.16)); g.line(P(2, 15), P(0.4, 19.6), C(0.24, 0.14, 0.16), 0.6); g.line(P(2, 15), P(3.6, 19.6), C(0.24, 0.14, 0.16), 0.6) })
                n.zPosition = 18; n.setScale(rnd(0.8, 1.15)); world.addChild(n)
                let x0: CGFloat = ltr ? -40 : W + 40, dur = Double(rnd(11, 15)), ph = rnd(0, 6), amp = rnd(26, 60), oy = y0 + CGFloat(i) * 26, off = CGFloat(i) * 46
                n.run(.sequence([.customAction(withDuration: dur) { nd, e in
                    let u = e / CGFloat(dur), y = oy + amp * sin(u * 15 + ph) + 18 * sin(u * 41 + ph)
                    nd.position = CGPoint(x: x0 + (ltr ? 1 : -1) * (u * (W + 260) - off), y: y); nd.zRotation = (ltr ? -0.5 : 0.5) + 0.25 * cos(u * 15 + ph)
                }, .removeFromParent()]))
            }
        case .summer:
            let n = SKNode(), ltr = Bool.random()
            n.addChild(Art.sprite("dfly", 60, 14, z: 1) { g in g.line(P(4, 7), P(40, 7), C(0.86, 0.26, 0.22), 2.6); for i in 0..<5 { g.line(P(8 + CGFloat(i) * 6, 5.6), P(8 + CGFloat(i) * 6, 8.4), C(0.50, 0.10, 0.12), 0.8) }; Chibi.sphere(g, 44, 7, 14, 8, C(0.92, 0.34, 0.24)); Chibi.sphere(g, 53, 7, 9, 9, C(0.28, 0.60, 0.46)) })
            for (x, a) in [(14, 0.2), (20, -0.1)] as [(CGFloat, CGFloat)] { for sy in [1.0, -0.55] as [CGFloat] {
                let w = Art.sprite("dflyW", 14, 44, anchor: CGPoint(x: 0.5, y: 0), at: CGPoint(x: x, y: 0), z: sy > 0 ? 2 : 0) { g in g.oval(7, 22, 10, 42, C(0.80, 0.97, 1, 0.55)); g.line(P(7, 1), P(7, 42), C(0.46, 0.66, 0.72, 0.8), 0.6); for i in 1..<7 { g.line(P(3, CGFloat(i) * 6), P(11, CGFloat(i) * 6 + 2), C(0.46, 0.66, 0.72, 0.5), 0.4) }; g.oval(8, 40, 3, 2, C(0.30, 0.20, 0.20)) }
                w.zRotation = a; n.addChild(w); w.run(.repeatForever(.sequence([.scaleY(to: sy * 0.5, duration: 0.05), .scaleY(to: sy, duration: 0.05)])))
            } }
            n.zPosition = 18; n.xScale = ltr ? 1 : -1; n.position = CGPoint(x: ltr ? -60 : W + 60, y: rnd(H * 0.2, H * 0.55)); world.addChild(n)
            var acts: [SKAction] = []; var x = n.position.x, y = n.position.y
            for _ in 0..<6 { x += (ltr ? 1 : -1) * (W + 160) / 6; y = max(60, min(H * 0.7, y + rnd(-130, 130))); let m = SKAction.move(to: CGPoint(x: x, y: y), duration: 0.75); m.timingMode = .easeInEaseOut; acts += [m, .repeat(.sequence([.moveBy(x: 0, y: 4, duration: 0.2), .moveBy(x: 0, y: -4, duration: 0.2)]), count: 3)] }
            n.run(.sequence(acts + [.removeFromParent()]))
        case .autumn:
            for i in 0..<6 {
                let n = SKNode(); n.addChild(Art.glow(96, C(1, 0.66, 0.24), 0.55, z: -1))
                n.addChild(Art.sprite("sky", 34, 46, z: 1) { g in
                    let p = CGMutablePath(); p.move(to: P(9, 5)); p.addCurve(to: P(17, 44), control1: P(-2, 26), control2: P(2, 44)); p.addCurve(to: P(25, 5), control1: P(32, 44), control2: P(36, 26)); p.closeSubpath()
                    g.clipped(p) { g.radial(17, 8, 40, [C(1, 0.97, 0.70), C(1, 0.68, 0.26), C(0.88, 0.32, 0.14)]); for x in [11.0, 17, 23] as [CGFloat] { g.line(P(x, 4), P(17 + (x - 17) * 1.7, 30), C(0.70, 0.22, 0.08, 0.35), 0.7) } }
                    g.box(17, 5, 17, 2.2, 1, C(0.50, 0.24, 0.12)); g.text("愿", 17, 25, 13, C(0.60, 0.14, 0.06)); g.oval(17, 3.4, 4, 5, C(1, 0.95, 0.6))
                })
                let sc = rnd(0.55, 1.1); n.setScale(sc); n.zPosition = 17 + sc; n.position = CGPoint(x: rnd(W * 0.15, W * 0.85), y: -50 - CGFloat(i) * 30); world.addChild(n)
                let d = Double(rnd(17, 24)) / Double(0.6 + sc * 0.5)
                n.run(.sequence([.group([.moveBy(x: rnd(-160, 220), y: H + 140, duration: d), .repeat(.sequence([.rotate(toAngle: 0.07, duration: 1.4), .rotate(toAngle: -0.07, duration: 1.4)]), count: Int(d / 2.8) + 1), .sequence([.wait(forDuration: d * 0.7), .fadeOut(withDuration: d * 0.28)])]), .removeFromParent()]))
            }
        default:
            for i in 0..<5 { world.run(.sequence([.wait(forDuration: Double(i) * 0.55 + Double(rnd(0, 0.3))), .run { [weak self] in self?.launchFirework() }])) }
        }
    }

    /// 节日专属奇景：七夕流星雨、重阳雁阵南飞、冬至红梅 / 腊八腊梅随风
    private func spawnFestivalWonder(_ s: Season, _ W: CGFloat, _ H: CGFloat) -> Bool {
        switch s {
        case .qixi:
            for i in 0..<6 {
                let delay = Double(i) * 0.7 + Double(rnd(0, 0.5))
                let x0 = rnd(W * 0.3, W * 1.0), y0 = rnd(H * 0.6, H * 0.95), sc = rnd(0.6, 1.1)
                let st = Art.sprite("meteor", 160, 8, anchor: CGPoint(x: 1, y: 0.5), z: 17) { g in
                    g.linear(P(0, 4), P(160, 4), [C(0.70, 0.80, 1, 0), C(0.86, 0.90, 1, 0.6), .white]); g.radial(156, 4, 4, [.white, C(0.8, 0.9, 1, 0)])
                }
                let a: CGFloat = -0.5
                st.position = CGPoint(x: x0, y: y0); st.zRotation = .pi + a; st.setScale(sc); st.alpha = 0; world.addChild(st)
                let m = SKAction.moveBy(x: -cos(a) * 520, y: sin(a) * 520, duration: 1.1); m.timingMode = .easeIn
                let fade = SKAction.sequence([.wait(forDuration: 0.6), .fadeOut(withDuration: 0.5)])
                st.run(.sequence([.wait(forDuration: delay), .fadeIn(withDuration: 0.05), .group([m, fade]), .removeFromParent()]))
            }
        case .doubleNinth:
            let ltr = Bool.random(), n = SKNode(), y0 = rnd(H * 0.55, H * 0.8)
            for i in 0..<9 { let j = CGFloat(i - 4), b = SnowScene.makeBird(.goose, phase: Double(i) * 0.08)
                b.position = CGPoint(x: -abs(j) * 34, y: j * 22); b.setScale(0.62); n.addChild(b) }
            n.zPosition = 17; n.xScale = ltr ? 1 : -1; n.position = CGPoint(x: ltr ? -120 : W + 120, y: y0); world.addChild(n)
            n.run(.sequence([.moveBy(x: (ltr ? 1 : -1) * (W + 300), y: 40, duration: 16), .removeFromParent()]))
        case .dongzhi, .laba:
            let red = s == .dongzhi, ltr = Bool.random()
            for i in 0..<36 {
                let p = Art.sprite(red ? "wpRed" : "wpGold", 16, 16, z: 17) { g in
                    Art.blossom(g, 8, 8, 6.4, outer: red ? C(0.96, 0.30, 0.36) : C(1, 0.84, 0.30), inner: red ? C(0.70, 0.10, 0.18) : C(0.86, 0.52, 0.14)) }
                p.position = CGPoint(x: ltr ? -20 : W + 20, y: rnd(H * 0.25, H * 0.8)); p.setScale(rnd(0.7, 1.4)); world.addChild(p)
                let d = Double(rnd(6, 10)), dy = rnd(-160, 120)
                let dx: CGFloat = (ltr ? 1 : -1) * (W + 60), spin = rnd(4, 10)
                let bob = SKAction.repeat(.sequence([.moveBy(x: 0, y: 18, duration: 0.8), .moveBy(x: 0, y: -18, duration: 0.8)]), count: Int(d / 1.6))
                let fly = SKAction.group([.moveBy(x: dx, y: dy, duration: d), .rotate(byAngle: spin, duration: d), bob])
                p.run(.sequence([.wait(forDuration: Double(i) * 0.12), fly, .removeFromParent()]))
            }
        default: return false
        }
        return true
    }

    func launchFirework() {
        let W = size.width, H = size.height, x = rnd(W * 0.16, W * 0.84), top = rnd(H * 0.58, H * 0.84)
        let cols = [C(1, 0.36, 0.30), C(1, 0.82, 0.34), C(0.46, 0.90, 0.66), C(0.50, 0.76, 1), C(1, 0.56, 0.82)]
        let r = Art.glow(16, C(1, 0.90, 0.6), 1, at: CGPoint(x: x, y: H * 0.12), z: 17); r.size.height = 46; world.addChild(r)
        let up = SKAction.moveTo(y: top, duration: 0.75); up.timingMode = .easeOut
        r.run(.sequence([up, .run { [weak self] in
            guard let self = self else { return }
            let c = cols.randomElement()!, c2 = cols.randomElement()!, flash = Art.glow(220, c, 0.7, at: CGPoint(x: x, y: top), z: 17)
            self.world.addChild(flash); flash.run(.sequence([.fadeOut(withDuration: 0.45), .removeFromParent()]))
            for ring in 0..<3 { let n = 14 + ring * 7, R = CGFloat(52 + ring * 44)
                for k in 0..<n {
                    let a = CGFloat(k) / CGFloat(n) * .pi * 2 + CGFloat(ring) * 0.2
                    let s = Art.glow(14, ring == 1 ? c2 : c, 1, at: CGPoint(x: x, y: top), z: 18); s.size = CGSize(width: 24, height: 10); s.blendMode = .alpha; s.zRotation = a; self.world.addChild(s)
                    let m = SKAction.moveBy(x: cos(a) * R, y: sin(a) * R, duration: 0.7); m.timingMode = .easeOut
                    let f = SKAction.moveBy(x: 0, y: -34, duration: 0.9); f.timingMode = .easeIn
                    s.run(.sequence([m, .group([f, .fadeOut(withDuration: 0.9), .scale(to: 0.4, duration: 0.9)]), .removeFromParent()]))
                } }
        }, .removeFromParent()]))
    }
}

extension Art {
    static var moonTexture: SKTexture {
        tex("moon", 256, 256, scale: 2) { g in
            g.clipped(CGPath(ellipseIn: CGRect(x: 2, y: 2, width: 252, height: 252), transform: nil)) {
                g.radial(106, 150, 170, [C(1, 0.99, 0.90), C(1, 0.94, 0.72), C(0.96, 0.78, 0.46)], [0, 0.6, 1])
                for (x, y, w, h) in [(70, 190, 46, 30), (180, 196, 34, 24), (60, 96, 30, 22), (206, 110, 30, 34), (120, 220, 24, 14)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] { g.oval(x, y, w, h, C(0.92, 0.76, 0.46, 0.30)) }
                let sh = C(0.80, 0.56, 0.28, 0.55)                                   // 桂树与捣药玉兔剪影
                g.curve(P(176, 10), P(168, 60), P(184, 104), sh, 10); for (x, y, r) in [(184, 120, 34), (156, 108, 24), (210, 104, 24), (186, 140, 22), (166, 130, 20)] as [(CGFloat, CGFloat, CGFloat)] { g.oval(x, y, r * 2, r * 1.5, sh) }
                g.oval(104, 48, 46, 40, sh); g.oval(122, 76, 30, 26, sh); g.oval(116, 98, 8, 32, sh, rot: 0.25); g.oval(128, 98, 8, 32, sh, rot: -0.12); g.line(P(130, 60), P(146, 76), sh, 6); g.line(P(146, 34), P(146, 92), sh, 5); g.box(146, 26, 26, 24, 4, sh)
                g.oval(128, 4, 260, 34, sh)
            }
        }
    }
}
