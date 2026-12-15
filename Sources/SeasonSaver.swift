import Cocoa
import SpriteKit

// MARK: - 四季屏保：水墨山水（程序化绘制）+ 当季花枝 + 飞行彩蛋；圣诞沿用木屋实景

extension AuroraScreensaverScene {
    func buildSeasonLandscape() {
        let s = Season.current, W = size.width, H = size.height, wl = H * 0.25
        let skyBase: [NSColor] = [[C(0.99, 0.90, 0.84), C(0.97, 0.80, 0.82), C(0.66, 0.72, 0.86)], [C(0.98, 0.74, 0.52), C(0.36, 0.58, 0.64), C(0.07, 0.20, 0.34)],
                              [C(0.86, 0.56, 0.42), C(0.34, 0.26, 0.46), C(0.07, 0.08, 0.22)], [C(0.62, 0.66, 0.84), C(0.22, 0.28, 0.50), C(0.05, 0.07, 0.19)]][min(3, s.base.rawValue)]
        let far: NSColor = [C(0.76, 0.72, 0.82), C(0.28, 0.46, 0.52), C(0.46, 0.32, 0.42), C(0.56, 0.62, 0.80)][min(3, s.base.rawValue)]
        let near: NSColor = [C(0.32, 0.46, 0.44), C(0.04, 0.17, 0.20), C(0.16, 0.09, 0.15), C(0.14, 0.18, 0.34)][min(3, s.base.rawValue)]
        let sky = s.isFestival ? skyBase.map { $0.mix(s.theme.sky, 0.28) } : skyBase                    // 节日：天色带一点节日的色调
        let mist = sky[0].mix(sky[1], 0.4)

        func layer(_ w: CGFloat, _ h: CGFloat, _ y: CGFloat, _ z: CGFloat, _ draw: (CGContext) -> Void) -> SKSpriteNode {
            let n = Art.sprite(nil, w, h, scale: 1.5, anchor: CGPoint(x: 0.5, y: 0), at: CGPoint(x: W / 2, y: y), z: z, draw); addChild(n); return n
        }
        _ = layer(W, H, 0, 0) { g in
            g.linear(P(0, wl), P(0, H), sky)
            if s.base != .spring { var r = Seeded(9); for _ in 0..<150 { g.oval(r.r(0, W), r.r(H * 0.5, H), r.r(1, 2.6), r.r(1, 2.6), .white.a(r.r(0.2, 0.8))) } }
        }
        if s.base != .autumn {                                                     // 朝阳 / 弦月；夏至是一年里最长的白昼，冬至是贴着山头的冬阳
            let sun = s.base == .spring || s == .xiazhi || s == .dongzhi
            let sunC = s == .xiazhi ? C(1, 0.80, 0.42) : s == .dongzhi ? C(1, 0.74, 0.56) : C(1, 0.70, 0.56)
            let p = CGPoint(x: W * 0.72, y: H * (s == .dongzhi ? 0.47 : s == .xiazhi ? 0.70 : s.base == .spring ? 0.60 : 0.72)); addChild(Art.glow(H * (s == .xiazhi ? 0.9 : 0.7), sun ? sunC.mix(.white, 0.1) : C(0.96, 0.92, 0.74), 0.5, at: p, z: 1))
            addChild(Art.sprite(nil, 130, 130, scale: 2, at: p, z: 1.1) { g in
                if sun { g.oval(65, 65, 112, 112, sunC) } else { g.oval(65, 65, 88, 88, C(1, 0.96, 0.82)); g.setBlendMode(.clear); g.oval(84, 76, 76, 76, .black) }
            })
        }
        for i in 0..<5 {                                                      // 层峦
            let f = CGFloat(i) / 4, c = far.mix(near, f), top = H * (0.40 - 0.085 * f), w = W * 1.14
            let n = layer(w, H * 0.6, wl - 2, 2 + CGFloat(i) * 0.2) { g in
                let p = CGMutablePath(), sd = CGFloat(i) * 2.7 + 1; p.move(to: P(0, 0))
                var ridge: [CGPoint] = []
                for k in 0...260 { let x = CGFloat(k) / 260 * w, u = x / w * 9; let v = 0.5 + 0.26 * sin(u * 0.9 + sd) + 0.16 * sin(u * 2.3 + sd * 2) + 0.07 * sin(u * 5.1 + sd * 3) + 0.022 * sin(u * 14 + sd); let y = max(6, top * v * (0.65 + 0.35 * sin(sd * 1.7 + u * 0.4))); p.addLine(to: P(x, y)); ridge.append(P(x, y)) }
                p.addLine(to: P(w, 0)); p.closeSubpath()
                g.clipped(p) {
                    g.linear(P(0, 0), P(0, top * 0.95), [mist.a(1), c.mix(mist, 0.35), c], [0, 0.35, 1])
                    if s.isSnowy { for r in 0..<44 { g.saveGState(); g.translateBy(x: 0, y: -CGFloat(r) * 0.85); let q = CGMutablePath(); q.addLines(between: ridge); g.stroke(q, .white.a(0.20 - CGFloat(r) * 0.0044), 3); g.restoreGState() } }
                    if i >= 2 {                                       // 坡上的林子：越近山脚越密
                        var r = Seeded(UInt64(i + 40)); let sc = H / 1080 * (0.55 + 0.3 * CGFloat(i - 2))
                        var trees: [(CGFloat, CGFloat, Int)] = []
                        for k in 0..<(i == 4 ? 260 : 190) { let q = ridge[Int(r.next() * 259)], d = 4 + pow(r.next(), 1.5) * top * 0.62; trees.append((q.x + r.r(-8, 8), q.y - d, k)) }
                        for (x, y, k) in trees.sorted(by: { $0.1 > $1.1 }) {
                            let z = r.r(0.7, 1.25) * sc, fade = min(0.95, max(0.12, y / (top * 0.6)))
                            let pal: [NSColor] = s.base == .spring ? [C(0.97, 0.70, 0.78), C(0.98, 0.82, 0.86), C(0.52, 0.68, 0.50), C(0.42, 0.58, 0.46)] : s.base == .summer ? [C(0.10, 0.34, 0.28), C(0.14, 0.42, 0.32), C(0.06, 0.26, 0.25)] : s.base == .autumn ? [C(0.78, 0.30, 0.16), C(0.88, 0.52, 0.18), C(0.62, 0.22, 0.18), C(0.90, 0.68, 0.28)] : [C(0.22, 0.28, 0.44)]
                            let col = pal[k % pal.count].mix(c, 0.22).a(fade)
                            if s.base == .winter || k % 7 == 0 {
                                for j in 0..<3 { let w = (15 - CGFloat(j) * 3.6) * z, yy = y + CGFloat(j) * 6.5 * z; g.fill(Chibi.poly([P(x - w / 2, yy), P(x, yy + 12 * z), P(x + w / 2, yy)]), (s.base == .winter ? col : C(0.16, 0.30, 0.26).mix(c, 0.3).a(fade))); if s.base == .winter { g.fill(Chibi.poly([P(x - w * 0.3, yy + 5 * z), P(x, yy + 12.6 * z), P(x + w * 0.3, yy + 5 * z)]), .white.a(0.8 * fade)) } }
                            } else {
                                g.line(P(x, y - 4 * z), P(x, y + 6 * z), C(0.26, 0.17, 0.15).a(fade), 1.6 * z)
                                g.oval(x - 4.5 * z, y + 8 * z, 11 * z, 10 * z, col); g.oval(x + 4.5 * z, y + 8 * z, 11 * z, 10 * z, col); g.oval(x, y + 13 * z, 13 * z, 12 * z, col)
                                g.oval(x - 2 * z, y + 15 * z, 6 * z, 5 * z, NSColor.white.a(0.18 * fade))
                            }
                        }
                    }
                }
            }
            let mv = SKAction.moveBy(x: (i % 2 == 0 ? 1 : -1) * W * 0.02 * (0.4 + f), y: 0, duration: 34); mv.timingMode = .easeInEaseOut; n.run(.repeatForever(.sequence([mv, mv.reversed()])))
            if i < 4 { let fog = layer(w, H * 0.16, wl - 8 + CGFloat(4 - i) * 7, 2.1 + CGFloat(i) * 0.2) { g in for k in 0..<7 { g.radial(w * (CGFloat(k) + 0.5) / 7, H * 0.08, H * 0.08, [mist.a(0.5), mist.a(0)]) } }; fog.xScale = 1.2; let a = SKAction.moveBy(x: W * 0.05, y: 0, duration: 22); fog.run(.repeatForever(.sequence([a, a.reversed()]))) }
        }
        _ = layer(W, wl + 2, 0, 3.4) { g in                                   // 水面 + 倒影光带
            g.linear(P(0, 0), P(0, wl), [near.mix(sky[2], 0.35), near.mix(sky[1], 0.5), mist]); var r = Seeded(5)
            for _ in 0..<150 { let y = r.r(0, wl), k = 1 - y / wl; g.box(r.r(0, W), y, r.r(30, 170) * (0.3 + k), 1 + k * 1.6, 1, .white.a(0.05 + 0.10 * r.next())) }
            for k in 0..<26 { let y = CGFloat(k) / 26 * wl; g.box(W * (s.base == .autumn ? 0.80 : 0.72) + r.r(-14, 14), y, r.r(30, 100), 3, 1.5, (s.base == .spring ? C(1, 0.76, 0.64) : C(1, 0.93, 0.70)).a(0.34)) }
        }
        let pav = layer(330, 250, wl - 6, 3.5) { g in pavilion(g, s, near) }; pav.position.x = W * 0.27; pav.setScale(H / 1080 * 1.25)
        for x in [128.0, 202.0] as [CGFloat] { let l = Art.glow(60, C(1, 0.66, 0.30), 0.7, at: P((x - 165), 84), z: 0.2); pav.addChild(l); l.run(.repeatForever(.sequence([.fadeAlpha(to: 0.4, duration: 1.7), .fadeAlpha(to: 0.85, duration: 1.5)]))) }
        let boat = SKNode(); boat.zPosition = 3.6; boat.setScale(H / 1080 * 1.1); boat.position = CGPoint(x: W * 0.56, y: wl * 0.56)     // 一叶扁舟
        boat.addChild(Art.sprite("sboat", 190, 90, scale: 2) { g in
            let d = C(0.16, 0.11, 0.11), p = CGMutablePath(); p.move(to: P(8, 34)); p.addCurve(to: P(182, 38), control1: P(46, 6), control2: P(140, 6)); p.addQuadCurve(to: P(8, 34), control: P(94, 18)); g.fill(p, d)
            let a = CGMutablePath(); a.move(to: P(62, 22)); a.addCurve(to: P(124, 22), control1: P(62, 62), control2: P(124, 62)); a.closeSubpath(); g.fill(a, C(0.36, 0.25, 0.18)); for k in 0..<5 { g.curve(P(66 + CGFloat(k) * 12, 22), P(70 + CGFloat(k) * 11, 46), P(80 + CGFloat(k) * 7, 51), d.a(0.5), 1) }
            g.line(P(146, 24), P(144, 46), d, 7); g.oval(144, 52, 9, 10, C(0.94, 0.80, 0.68)); g.fill(Chibi.poly([P(130, 54), P(144, 66), P(158, 54)]), C(0.76, 0.60, 0.34)); g.line(P(150, 60), P(174, 4), C(0.46, 0.34, 0.24), 2); g.oval(54, 30, 9, 11, C(1, 0.72, 0.36)); g.oval(94, 12, 170, 7, .white.a(0.16))
        })
        let dr = SKAction.moveBy(x: -W * 0.16, y: 0, duration: 60); dr.timingMode = .easeInEaseOut
        boat.run(.repeatForever(.sequence([dr, dr.reversed()]))); boat.children[0].run(.repeatForever(.sequence([.group([.rotate(toAngle: 0.02, duration: 2), .moveBy(x: 0, y: 3, duration: 2)]), .group([.rotate(toAngle: -0.02, duration: 2), .moveBy(x: 0, y: -3, duration: 2)])])))
        addChild(boat)
        buildFestivalSky(W, H, wl)

        // 近景：复用桌面景致（花枝 / 荷塘 / 圆月 / 灯笼）
        let src = SnowScene(size: size); src.decorTop = H
        if !wallpaperMode { let scen = src.sceneryNode(); scen.zPosition = 9; addChild(scen) }   // 壁纸不画景物：桌面特效层自己会画，避免重影

        // 当季飘落
        guard !wallpaperMode else { return }
        let falls = Art.fallTextures(s), sparks = Art.sparkTextures(s), snow = [makeFlakeTexture(), makeSparkleFlakeTexture()]
        let toks = Art.tokenTextures(s)                                     // 节日小物混在飘落里；元宵不下雪，全是花灯与火星
        for i in 0..<(s.theme.noSnow ? 64 : s.base == .winter ? 130 : 46) {
            let near = i % 4 == 0, useSpark = !sparks.isEmpty && i % (s.base == .winter ? 12 : 4) == 1
            let useTok = !toks.isEmpty && (s.theme.noSnow || i % 4 == 2)
            let tx = useTok ? toks.randomElement()! : useSpark ? sparks.randomElement()! : (falls.randomElement() ?? snow[i % 3 == 0 ? 1 : 0])
            let d = useTok ? rnd(14, near ? 30 : 20) : s.base == .winter && !useSpark ? rnd(6, near ? 22 : 12) : rnd(10, near ? 26 : 16)
            let sp = SKSpriteNode(texture: tx); sp.size = CGSize(width: d, height: d); sp.alpha = near ? 0.95 : 0.7; sp.zRotation = rnd(0, 6.28); sp.zPosition = 12
            sp.position = CGPoint(x: rnd(0, W), y: rnd(0, H)); addChild(sp)
            if s.base != .winter || useSpark || useTok { sp.run(.repeatForever(.sequence([.scaleX(to: 0.35, duration: Double(rnd(0.8, 1.8))), .scaleX(to: 1, duration: Double(rnd(0.8, 1.8)))]))) }
            addFaller(sp, vy: rnd(20, 46) + d, drift: rnd(14, 34), rot: rnd(-0.9, 0.9))
        }
        if s.base == .summer {
            for _ in 0..<34 {
                let f = SKSpriteNode(texture: Art.fireflyTexture); let d = rnd(10, 24); f.size = CGSize(width: d, height: d); f.position = CGPoint(x: rnd(0, W), y: rnd(H * 0.06, H * 0.5)); f.zPosition = 13; f.alpha = 0; addChild(f)
                let ph = rnd(0, 6), fx = rnd(0.2, 0.5), o = f.position
                f.run(.repeatForever(.customAction(withDuration: 3600) { n, e in n.position = CGPoint(x: o.x + 60 * sin(e * fx + ph), y: o.y + 34 * sin(e * fx * 1.7 + ph)); n.alpha = max(0, sin(e * (1 + fx) + ph)) }))
            }
        }
    }

    private func pavilion(_ g: CGContext, _ s: Season, _ c: NSColor) {
        let d = c.mix(.black, 0.35), red = C(0.46, 0.16, 0.14), snow = s.isSnowy
        g.oval(165, 6, 320, 34, d); g.box(165, 24, 190, 12, 2, C(0.40, 0.36, 0.36)); g.box(165, 34, 170, 8, 1, C(0.52, 0.47, 0.45))
        for x in [96.0, 138, 192, 234] as [CGFloat] { g.box(x, 78, 7, 84, 1, red) }
        g.box(165, 46, 146, 4, 1, red); for k in 0..<14 { g.line(P(96 + CGFloat(k) * 10.6, 36), P(96 + CGFloat(k) * 10.6, 46), red, 1.4) }; g.box(165, 114, 152, 9, 1, red.mix(Art.gold, 0.3))
        func roof(_ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            let p = CGMutablePath(); p.move(to: P(165 - w / 2, y + 12)); p.addQuadCurve(to: P(165 - w * 0.12, y + h), control: P(165 - w * 0.20, y + 4)); p.addLine(to: P(165 + w * 0.12, y + h)); p.addQuadCurve(to: P(165 + w / 2, y + 12), control: P(165 + w * 0.20, y + 4)); p.addQuadCurve(to: P(165 - w / 2, y + 12), control: P(165, y - 8)); p.closeSubpath()
            g.clipped(p) { g.linear(P(0, y), P(0, y + h), [d.mix(.black, 0.2), d.mix(C(0.36, 0.42, 0.46), 0.5)]); for k in -12...12 { g.line(P(165 + CGFloat(k) * w * 0.012, y + h), P(165 + CGFloat(k) * w * 0.045, y), d.mix(.black, 0.4).a(0.7), 1.4) }; if snow { g.oval(165, y + h * 0.9, w * 0.62, h * 1.1, .white.a(0.93)) } }
            if snow { g.curve(P(165 - w / 2, y + 14), P(165 - w * 0.22, y + 8), P(165 - w * 0.14, y + h * 0.8), .white, 4); g.curve(P(165 + w / 2, y + 14), P(165 + w * 0.22, y + 8), P(165 + w * 0.14, y + h * 0.8), .white, 4) }
        }
        roof(116, 238, 54); g.box(165, 176, 64, 18, 1, red); roof(182, 150, 46); g.box(165, 232, 9, 12, 3, Art.gold.mix(d, 0.4)); g.oval(165, 240, 12, 12, Art.gold.mix(d, 0.25))
        for x in [128.0, 202] as [CGFloat] { g.line(P(x, 110), P(x, 94), d, 1); Art.lantern(g, x, 84, 17, Art.red) }
    }

    /// 节日专属的天空与水面：同一季节底子的节日，屏保与壁纸也各不相同
    private func buildFestivalSky(_ W: CGFloat, _ H: CGFloat, _ wl: CGFloat) {
        let s = Season.current, k = H / 1080
        func firework(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: NSColor, _ seed: UInt64) {
            addChild(Art.glow(r * 2.6, c, 0.35, at: CGPoint(x: x, y: y), z: 1.2))
            addChild(Art.sprite(nil, r * 2.4, r * 2.4, scale: 1.5, at: CGPoint(x: x, y: y), z: 1.25) { g in
                var rr = Seeded(seed); let o = r * 1.2
                for i in 0..<44 { let a = CGFloat(i) / 44 * .pi * 2 + rr.r(-0.04, 0.04), L = r * rr.r(0.7, 1)
                    g.line(P(o + cos(a) * L * 0.25, o + sin(a) * L * 0.25), P(o + cos(a) * L, o + sin(a) * L), c.a(0.55), 1.4)
                    g.oval(o + cos(a) * L, o + sin(a) * L, 3.4, 3.4, c.mix(.white, 0.5)) }
                g.radial(o, o, r * 0.3, [C(1, 1, 0.9, 0.9), c.a(0)])
            })
        }
        if s.base == .autumn && wallpaperMode {                                // 秋天的圆月（屏保里由近景提供；壁纸不画近景，在这里补上）。中秋的月亮格外大
            let big = s == .midAutumn, p = CGPoint(x: W * 0.74, y: H * 0.76), R = H * (big ? 0.15 : 0.085)
            addChild(Art.glow(R * 6, C(1, 0.90, 0.62), big ? 0.6 : 0.45, at: p, z: 1))
            let moon = Art.sprite(nil, 200, 200, scale: 2, at: p, z: 1.1) { g in
                g.radial(100, 100, 92, [C(1, 0.98, 0.86), C(1, 0.92, 0.66), C(0.98, 0.82, 0.52)], [0, 0.7, 1])
                for (x, y, r) in [(76.0, 118.0, 18.0), (122, 82, 14), (110, 126, 9), (84, 76, 8)] as [(CGFloat, CGFloat, CGFloat)] { g.oval(x, y, r, r, C(0.90, 0.78, 0.52, 0.45)) }
            }; moon.setScale(R * 2 / 200); addChild(moon)
        }
        switch s {
        case .springFestival, .national:                                       // 烟花
            let cols = s == .national ? [C(1, 0.30, 0.26), C(1, 0.84, 0.30), C(1, 0.52, 0.30), C(1, 0.92, 0.6)] : [C(1, 0.36, 0.30), C(1, 0.82, 0.30), C(0.66, 0.86, 1), C(1, 0.56, 0.72)]
            for (i, (x, y, r)) in [(0.16, 0.80, 120.0), (0.40, 0.88, 90), (0.52, 0.70, 70), (0.60, 0.92, 64), (0.30, 0.66, 56)].enumerated() as EnumeratedSequence<[(CGFloat, CGFloat, CGFloat)]> {
                firework(W * x, H * y, r * k, cols[i % cols.count], UInt64(i + 3))
            }
        case .lantern:                                                          // 满天孔明灯
            var r = Seeded(21)
            for _ in 0..<46 {
                let x = r.r(0, W), y = r.r(H * 0.42, H * 0.95), d = r.r(10, 26) * k * (1.4 - (y / H))
                addChild(Art.glow(d * 4, C(1, 0.62, 0.26), 0.45, at: CGPoint(x: x, y: y), z: 1.2))
                let lamp = Art.sprite("kmd", 24, 30, scale: 3, at: CGPoint(x: x, y: y), z: 1.25) { g in
                    let p = CGMutablePath(); p.move(to: P(5, 4)); p.addLine(to: P(19, 4)); p.addQuadCurve(to: P(12, 28), control: P(25, 26)); p.addQuadCurve(to: P(5, 4), control: P(-1, 26)); p.closeSubpath()
                    g.clipped(p) { g.linear(P(0, 0), P(0, 30), [C(1, 0.92, 0.56), C(1, 0.62, 0.26), C(0.90, 0.34, 0.16)]) }; g.oval(12, 6, 8, 3, C(1, 0.96, 0.7))
                }; lamp.size = CGSize(width: d, height: d * 1.25); addChild(lamp)
            }
        case .qixi:                                                             // 银河
            addChild(Art.sprite(nil, W, H, scale: 1, anchor: CGPoint(x: 0.5, y: 0.5), at: CGPoint(x: W / 2, y: H / 2), z: 1.05) { g in
                g.saveGState(); g.translateBy(x: W * 0.5, y: H * 0.72); g.rotate(by: -0.32)
                var r = Seeded(77)
                for _ in 0..<140 { let x = r.r(-W * 0.75, W * 0.75), y = r.r(-1, 1) * H * 0.05; g.radial(x, y, r.r(H * 0.05, H * 0.11), [C(0.88, 0.86, 1, 0.10), C(0.80, 0.78, 1, 0)]) }
                for _ in 0..<1400 { let y = r.r(-1, 1); g.oval(r.r(-W * 0.75, W * 0.75), y * y * y * H * 0.12, r.r(0.8, 2.4), r.r(0.8, 2.4), .white.a(r.r(0.3, 0.95))) }
                g.restoreGState()
                for (x, y, c) in [(0.30, 0.86, C(0.80, 0.90, 1)), (0.66, 0.60, C(1, 0.94, 0.80))] as [(CGFloat, CGFloat, NSColor)] { g.radial(W * x, H * y, 22, [.white, c.a(0.6), c.a(0)], [0, 0.2, 1]) }   // 牛郎星、织女星
            })
        case .doubleNinth:                                                      // 一行归雁
            let geese = Art.sprite(nil, 300, 120, scale: 2, at: CGPoint(x: W * 0.40, y: H * 0.80), z: 1.2) { g in
                for i in 0..<9 { let j = CGFloat(i - 4), x = 150 + j * 30, y = 60 - abs(j) * 11
                    g.curve(P(x - 11, y + 4), P(x - 5, y + 8), P(x, y), C(0.16, 0.10, 0.14, 0.9), 2.6); g.curve(P(x, y), P(x + 5, y + 8), P(x + 11, y + 4), C(0.16, 0.10, 0.14, 0.9), 2.6) }
            }; geese.setScale(k * 2.0); addChild(geese)
        case .dragonBoat:                                                       // 江上龙舟
            let n = Art.sprite("dboat", 300, 70, scale: 2, at: CGPoint(x: W * 0.40, y: wl * 0.38), z: 3.62) { g in
                let p = CGMutablePath(); p.move(to: P(20, 30)); p.addCurve(to: P(272, 30), control1: P(80, 6), control2: P(220, 6)); p.addLine(to: P(260, 36)); p.addLine(to: P(30, 36)); p.closeSubpath()
                g.fill(p, C(0.80, 0.16, 0.14)); g.line(P(30, 34), P(262, 34), C(1, 0.80, 0.30), 2.4)
                for i in 0..<12 { let x = 50 + CGFloat(i) * 17; g.oval(x, 44, 8, 9, C(0.96, 0.84, 0.70)); g.box(x, 38, 7, 8, 2, i % 2 == 0 ? C(1, 0.84, 0.24) : C(0.20, 0.44, 0.80)); g.line(P(x + 2, 38), P(x + 10, 18), C(0.46, 0.30, 0.18), 1.4) }
                g.curve(P(272, 30), P(292, 40), P(284, 58), C(0.84, 0.18, 0.14), 7); g.oval(286, 58, 16, 12, C(0.90, 0.24, 0.16)); g.oval(290, 61, 4, 4, C(1, 0.9, 0.4)); g.fill(Chibi.poly([P(278, 62), P(272, 70), P(284, 64)]), C(1, 0.80, 0.30))
                g.curve(P(20, 30), P(8, 38), P(4, 52), C(0.84, 0.18, 0.14), 4); g.oval(34, 48, 12, 10, C(0.52, 0.30, 0.20)); g.line(P(34, 40), P(34, 54), C(0.3, 0.2, 0.1), 1)
            }
            n.setScale(k * 1.4); addChild(n)
        case .laba where wallpaperMode:                                         // 腊梅横斜（屏保右上角已有灯笼，只画在壁纸上）
            let plum = Art.sprite(nil, 420, 300, scale: 1.5, anchor: CGPoint(x: 1, y: 1), at: CGPoint(x: W, y: H), z: 8) { g in
                var r = Seeded(31); let br = C(0.26, 0.16, 0.14)
                g.curve(P(420, 270), P(300, 250), P(180, 170), br, 7); g.curve(P(300, 246), P(250, 290), P(200, 296), br, 3.4); g.curve(P(240, 206), P(220, 150), P(250, 110), br, 3)
                for _ in 0..<60 { let t = r.r(0, 1), x = 420 - t * 240, y = 270 - t * 100 + r.r(-26, 26); Art.blossom(g, x, y, r.r(6, 10), outer: C(1, 0.86, 0.30), inner: C(0.86, 0.52, 0.14)) }
            }; plum.setScale(k * 2.0); addChild(plum)
        default: break
        }
    }

    func flySeasonGuest(dir: CGFloat) -> SKNode {
        let n = SnowScene.makeSeasonFlyer(Season.current, grand: Int.random(in: 0...2) > 0)
        let k = size.height / 1080 * 1.15, sx = dir > 0 ? -400 : size.width + 400, ex = dir > 0 ? size.width + 400 : -400, y0 = size.height * CGFloat.random(in: 0.48...0.60)
        n.zPosition = 10; n.yScale = k; n.xScale = k * dir; n.position = CGPoint(x: sx, y: y0); addChild(n)
        n.run(.customAction(withDuration: 16) { nd, e in let p = e / 16; nd.position = CGPoint(x: sx + (ex - sx) * p, y: y0 + 30 * sin(p * .pi * 3)) })
        return n
    }
}

extension SnowScene {
    /// 供屏保复用的近景（不依赖桌面窗口状态）
    func sceneryNode() -> SKNode {
        buildScenery(); buildFestivalScenery()
        let r = SKNode()
        for c in decorRoot.children { c.removeFromParent(); c.alpha = 1; r.addChild(c) }
        return r
    }
}
