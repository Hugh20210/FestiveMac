import Cocoa

// MARK: - 节日手持物：同一季节底子的几个节日，伙伴们拿着各自节日的物件，一眼就能分出是哪个节日
// 画在前爪贴图里（画布 34×40，支点 (12,12)），贴图键里带着节日编号，所以每个节日各缓存一份。

extension Chibi {
    /// 前爪颜色（与 paw 里各角色原本的手臂一致）
    private static func armColor(_ b: Look, _ k: Int) -> (NSColor, NSColor?) {
        switch (b, k) {
        case (.spring, 0): return (C(1, 0.98, 0.97), nil)
        case (.spring, 1), (.summer, 1): return (C(0.99, 0.76, 0.20), nil)
        case (.spring, 2), (.autumn, 0): return (.white, nil)
        case (.spring, 3), (.winter, 2): return (C(0.17, 0.16, 0.18), nil)
        case (.spring, 4): return (C(1, 0.98, 0.94), nil)
        case (.spring, 5): return (skin, C(0.99, 0.66, 0.76))
        case (.summer, 0): return (C(0.50, 0.78, 0.36), nil)
        case (.summer, 2): return (C(0.64, 0.82, 0.46), nil)
        case (.summer, 3): return (C(0.93, 0.66, 0.36), nil)
        case (.summer, 5): return (skin, C(0.56, 0.82, 0.66))
        case (.autumn, 1): return (C(0.80, 0.46, 0.22), nil)
        case (.autumn, 2): return (C(0.90, 0.74, 0.60), nil)
        case (.autumn, 3): return (C(0.28, 0.14, 0.12), nil)
        case (.autumn, 5): return (skin, C(0.94, 0.94, 1))
        case (.winter, 0): return (C(1, 0.96, 0.88), nil)
        case (.winter, 1): return (C(0.98, 0.68, 0.22), nil)
        case (.winter, 3): return (C(1, 0.97, 0.90), nil)
        case (.winter, 4): return (C(0.30, 0.70, 0.48), nil)
        default: return (skin, nil)
        }
    }

    /// 画节日手持物与前爪；不是节日主题时返回 false，交回原来的画法
    static func festivalPaw(_ g: CGContext, _ s: Season, _ k: Int) -> Bool {
        guard s.isFestival else { return false }
        let x: CGFloat = 12, y: CGFloat = 12, hx = x + 6.4, hy = y - 1
        let brown = C(0.56, 0.38, 0.22), green = C(0.36, 0.62, 0.34)
        func stick(_ top: CGFloat, _ c: NSColor, _ w: CGFloat = 1.1) { g.line(P(hx, hy - 5), P(hx + 1.4, hy + top), c, w) }
        func pole(_ c: NSColor, _ sz: CGFloat = 9, char: String? = nil) {           // 挑着的灯笼
            g.line(P(hx - 2, hy), P(hx + 7, hy + 6), brown, 1.1); g.line(P(hx + 7, hy + 6), P(hx + 7, hy + 2), gold, 0.6)
            g.radial(hx + 7, hy - 2.4, 9, [C(1, 0.8, 0.4, 0.45), C(1, 0.7, 0.3, 0)]); Art.lantern(g, hx + 7, hy - 2.4, sz, c, char: char)
        }
        func bowl(_ soup: NSColor, _ top: () -> Void) {                              // 一碗吃的
            g.oval(hx + 2, hy + 6, 15, 4.4, soup); top()
            g.clipped(CGPath(rect: CGRect(x: hx - 8, y: hy - 6, width: 20, height: 12), transform: nil)) { sphere(g, hx + 2, hy + 6, 15, 12, C(0.96, 0.96, 0.98)) }
            g.line(P(hx - 3.6, hy + 2.6), P(hx + 7.6, hy + 2.6), C(0.30, 0.46, 0.80), 0.9); g.box(hx + 2, hy - 0.4, 6, 1.6, 0.6, C(0.86, 0.86, 0.90))
        }
        func sprig(_ flower: (CGFloat, CGFloat) -> Void) {                           // 一枝花
            g.curve(P(hx, hy - 4), P(hx + 1, hy + 6), P(hx + 4, hy + 14), brown, 1.2)
            for (a, b) in [(4.0, 14.0), (1, 7), (4.8, 8.4)] as [(CGFloat, CGFloat)] { flower(hx + a, hy + b) }
        }
        func rabbitLamp() {
            stick(10, brown); g.line(P(hx + 1.4, hy + 10), P(hx + 4, hy + 12), brown, 0.8)
            g.radial(hx + 4, hy + 14, 10, [C(1, 0.7, 0.4, 0.5), C(1, 0.7, 0.4, 0)])
            g.oval(hx + 4, hy + 14, 13, 9, C(1, 0.97, 0.94)); for e in [-1.6, 1.6] as [CGFloat] { g.oval(hx + 8 + e, hy + 20, 2.6, 7, C(1, 0.97, 0.94), rot: e * 0.12) }
            g.line(P(hx - 1, hy + 14), P(hx + 9, hy + 14), C(0.92, 0.26, 0.24), 1.2); g.oval(hx + 8.4, hy + 15.4, 1.6, 1.6, C(0.90, 0.16, 0.18))
            g.oval(hx - 2.6, hy + 12, 3, 3, C(0.98, 0.58, 0.62))
        }

        switch (s, k % 3) {
        // 春节：红包 · 鞭炮 · 元宝
        case (.springFestival, 0): Art.hongbao(g, hx + 2, hy + 6, 13)
        case (.springFestival, 1): stick(4, brown); Art.firecracker(g, hx + 2, hy + 12, 15)
        case (.springFestival, 2): Art.yuanbao(g, hx + 2, hy + 5, 14)
        // 元宵：橘灯 · 兔子灯 · 一碗汤圆
        case (.lantern, 0): pole(C(1, 0.56, 0.18), 10)
        case (.lantern, 1): rabbitLamp()
        case (.lantern, 2): bowl(C(0.98, 0.90, 0.80)) { for (dx, c) in [(-2.6, C(1, 0.98, 0.95)), (2.4, C(1, 0.84, 0.88)), (0, C(1, 0.98, 0.95))] as [(CGFloat, NSColor)] { Art.tangyuan(g, hx + 2 + dx, hy + 8.4 + (dx == 0 ? 2 : 0), 5.4, c) } }
        // 清明：柳枝 · 青团 · 小风筝
        case (.qingming, 0):
            g.curve(P(hx, hy - 4), P(hx + 2, hy + 10), P(hx + 7, hy + 18), C(0.50, 0.40, 0.24), 1)
            for i in 0..<6 { let t = CGFloat(i) / 5; Art.leaf(g, hx + 1 + t * 6, hy + t * 18, 6, 2, rot: -1.3 - t * 0.4, C(0.52, 0.76, 0.36)) }
        case (.qingming, 1): sphere(g, hx + 2, hy + 4, 10, 9, C(0.40, 0.62, 0.30)); g.oval(hx + 4.4, hy + 6.4, 3, 2, .white.a(0.45))
        case (.qingming, 2):
            g.line(P(hx, hy - 3), P(hx + 9, hy + 22), C(0.40, 0.36, 0.34).a(0.7), 0.5)
            let d = Chibi.poly([P(hx + 9, hy + 31), P(hx + 14, hy + 24), P(hx + 9, hy + 18), P(hx + 4, hy + 24)]); g.fill(d, C(0.96, 0.40, 0.36))
            g.line(P(hx + 9, hy + 31), P(hx + 9, hy + 18), C(1, 0.86, 0.40), 0.6); g.line(P(hx + 4, hy + 24), P(hx + 14, hy + 24), C(1, 0.86, 0.40), 0.6)
            g.curve(P(hx + 9, hy + 18), P(hx + 6, hy + 14), P(hx + 10, hy + 10), C(0.36, 0.62, 0.86), 0.8)
        // 端午：粽子 · 香囊 · 艾草
        case (.dragonBoat, 0): Art.zongzi(g, hx + 2, hy + 5, 13)
        case (.dragonBoat, 1):                                                  // 香囊：提绳在手里，囊身垂下，底下坠五色穗
            g.line(P(hx + 2, hy + 1), P(hx + 3, hy - 1), C(0.86, 0.20, 0.18), 0.8)
            let p = CGMutablePath(); p.move(to: P(hx + 3, hy - 1)); p.addCurve(to: P(hx + 3, hy - 10), control1: P(hx + 11, hy - 1), control2: P(hx + 8, hy - 8)); p.addCurve(to: P(hx + 3, hy - 1), control1: P(hx - 2, hy - 8), control2: P(hx - 5, hy - 1))
            g.fill(p, C(0.90, 0.22, 0.20)); g.stroke(p, gold, 0.6); g.oval(hx + 3, hy - 4.6, 2.6, 2.6, gold)
            for (i, c) in [C(0.20, 0.50, 0.86), C(1, 0.80, 0.24), C(0.30, 0.70, 0.40)].enumerated() { g.line(P(hx + 3, hy - 10), P(hx + 1.4 + CGFloat(i) * 1.6, hy - 14), c, 0.9) }
        case (.dragonBoat, 2):
            stick(14, C(0.40, 0.56, 0.30), 1.4); g.line(P(hx - 0.6, hy + 2), P(hx + 2.6, hy + 2), C(0.86, 0.20, 0.18), 1.2)
            for (h, r) in [(14.0, 0.5), (11, 2.4), (8, 0.7), (6, 2.2)] as [(CGFloat, CGFloat)] { Art.leaf(g, hx + 1.2, hy + h, 7, 2.6, rot: r, C(0.44, 0.62, 0.40)) }
        // 夏至：蒲扇 · 西瓜 · 莲蓬
        case (.xiazhi, 0):
            stick(5, brown, 1.6); g.oval(hx + 2, hy + 12, 13, 14, C(0.94, 0.82, 0.50)); for a in -3...3 { g.line(P(hx + 1.6, hy + 5.4), P(hx + 2 + CGFloat(a) * 2, hy + 18), C(0.78, 0.62, 0.32), 0.5) }
            g.stroke(CGPath(ellipseIn: CGRect(x: hx - 4.5, y: hy + 5, width: 13, height: 14), transform: nil), C(0.66, 0.46, 0.22), 0.8)
        case (.xiazhi, 1):
            let p = CGMutablePath(); p.move(to: P(hx - 5, hy + 2)); p.addArc(center: P(hx + 2, hy + 2), radius: 7, startAngle: .pi, endAngle: 0, clockwise: true); p.closeSubpath()
            g.at(0, 0) { g.fill(p, C(0.30, 0.62, 0.30)) }
            let q = CGMutablePath(); q.move(to: P(hx - 3.6, hy + 2)); q.addArc(center: P(hx + 2, hy + 2), radius: 5.6, startAngle: .pi, endAngle: 0, clockwise: true); q.closeSubpath()
            g.fill(q, C(0.96, 0.30, 0.32)); for (dx, dy) in [(-2.0, 4.0), (0.6, 5.6), (3.2, 4.0)] as [(CGFloat, CGFloat)] { g.oval(hx + 2 + dx, hy + dy, 1, 1.5, Chibi.ink) }
        case (.xiazhi, 2):
            stick(12, green); g.oval(hx + 1.4, hy + 13, 11, 6, C(0.52, 0.72, 0.40)); g.oval(hx + 1.4, hy + 14, 10, 3, C(0.66, 0.82, 0.48))
            for dx in [-2.6, 0, 2.6] as [CGFloat] { g.oval(hx + 1.4 + dx, hy + 14, 1.6, 1.4, C(0.36, 0.48, 0.24)) }
        // 七夕：红线 · 喜鹊 · 荷花灯
        case (.qixi, 0):
            let p = CGMutablePath(); p.move(to: P(hx + 2, hy + 4)); p.addCurve(to: P(hx + 2, hy + 14), control1: P(hx - 7, hy + 9), control2: P(hx - 3, hy + 16)); p.addCurve(to: P(hx + 2, hy + 4), control1: P(hx + 7, hy + 16), control2: P(hx + 11, hy + 9))
            g.fill(p, C(0.94, 0.26, 0.42)); g.curve(P(hx, hy - 2), P(hx - 3, hy + 3), P(hx + 2, hy + 4), C(0.90, 0.16, 0.24), 0.8)
        case (.qixi, 1):
            g.oval(hx + 2, hy + 4, 11, 6, C(0.10, 0.14, 0.26)); g.oval(hx + 3, hy + 3, 6, 3.4, .white); g.oval(hx + 7, hy + 8, 6, 5, C(0.10, 0.14, 0.26))
            g.oval(hx + 8, hy + 9, 1.3, 1.3, .white); g.fill(Chibi.poly([P(hx + 10, hy + 8.6), P(hx + 13, hy + 8), P(hx + 10, hy + 7.4)]), C(0.3, 0.3, 0.3))
            g.fill(Chibi.poly([P(hx - 3, hy + 4), P(hx - 8, hy + 7), P(hx - 7, hy + 3)]), C(0.18, 0.26, 0.46))
        case (.qixi, 2): g.radial(hx + 2, hy + 6, 11, [C(1, 0.86, 0.5, 0.6), C(1, 0.7, 0.4, 0)]); Art.lotus(g, hx + 2, hy + 4, 8, C(0.99, 0.62, 0.76)); g.oval(hx + 2, hy + 9, 2, 3, C(1, 0.9, 0.5))
        // 中秋：月饼 · 兔子灯 · 桂花枝
        case (.midAutumn, 0): Art.mooncake(g, hx + 2, hy + 5, 13)
        case (.midAutumn, 1): rabbitLamp()
        case (.midAutumn, 2): sprig { a, b in Art.leaf(g, a - 1, b, 6, 2.6, rot: 0.6, C(0.30, 0.52, 0.28)); for q in 0..<5 { g.oval(a + CGFloat(q % 3) * 1.6 - 1, b + CGFloat(q / 3) * 1.6 - 1, 1.8, 1.8, C(1, 0.76, 0.22)) } }
        // 国庆：小红旗 · 气球 · 中国结
        case (.national, 0):
            stick(18, C(0.80, 0.78, 0.74), 1)
            g.box(hx + 7, hy + 14.5, 11, 7.4, 0.6, C(0.90, 0.12, 0.12)); g.fill(Art.starPath(hx + 4.2, hy + 16, 1.8, 0.7), C(1, 0.86, 0.20))
            for (dx, dy) in [(6.4, 17.4), (7.4, 16), (7.4, 14.4), (6.4, 13.2)] as [(CGFloat, CGFloat)] { g.fill(Art.starPath(hx + dx, hy + dy, 0.6, 0.25), C(1, 0.86, 0.20)) }
        case (.national, 1):
            g.curve(P(hx, hy - 3), P(hx + 5, hy + 8), P(hx + 3, hy + 18), C(0.5, 0.5, 0.5), 0.5)
            Chibi.sphere(g, hx + 3, hy + 24, 11, 13, C(0.92, 0.18, 0.18)); g.fill(Chibi.poly([P(hx + 3, hy + 17.6), P(hx + 1.6, hy + 16.4), P(hx + 4.4, hy + 16.4)]), C(0.80, 0.12, 0.12))
        case (.national, 2):
            g.line(P(hx + 2, hy + 1), P(hx + 2, hy - 3), C(0.86, 0.14, 0.14), 0.8)
            g.at(hx + 2, hy - 7, rot: .pi / 4) { g.box(0, 0, 6.4, 6.4, 1, C(0.88, 0.12, 0.14)); g.box(0, 0, 3.2, 3.2, 0.6, C(0.72, 0.06, 0.10)) }
            for dx in [-1.0, 0, 1] as [CGFloat] { g.line(P(hx + 2 + dx, hy - 11), P(hx + 2 + dx * 2, hy - 16), C(0.88, 0.14, 0.14), 0.7) }
        // 重阳：菊花 · 茱萸 · 重阳糕
        case (.doubleNinth, 0): stick(12, C(0.36, 0.54, 0.30)); Art.leaf(g, hx + 1, hy + 6, 6, 3, rot: 0.5, C(0.36, 0.56, 0.30)); Art.chrysanthemum(g, hx + 1.6, hy + 13, 6.4, C(1, 0.80, 0.20))
        case (.doubleNinth, 1): stick(8, C(0.46, 0.34, 0.22)); Art.zhuyu(g, hx + 2, hy + 12, 14)
        case (.doubleNinth, 2):
            for (i, c) in [C(0.96, 0.92, 0.80), C(0.80, 0.52, 0.30), C(0.98, 0.94, 0.84)].enumerated() { g.box(hx + 2, hy + 1 + CGFloat(i) * 3, 13 - CGFloat(i) * 1.4, 3, 1, c) }
            for dx in [-3.0, 0, 3] as [CGFloat] { g.oval(hx + 2 + dx, hy + 9.4, 1.6, 1.6, C(0.86, 0.20, 0.20)) }; g.line(P(hx + 2, hy + 10), P(hx + 2, hy + 15), brown, 0.6)
            g.fill(Chibi.poly([P(hx + 2, hy + 15), P(hx + 6, hy + 13.6), P(hx + 2, hy + 12.4)]), C(0.92, 0.24, 0.20))
        // 冬至：饺子 · 一碗汤圆 · 手炉
        case (.dongzhi, 0): Art.dumpling(g, hx + 2, hy + 6, 14)
        case (.dongzhi, 1): bowl(C(0.98, 0.94, 0.86)) { Art.dumpling(g, hx, hy + 8.6, 6.6); Art.dumpling(g, hx + 4.4, hy + 8.2, 6.6) }
        case (.dongzhi, 2):
            g.radial(hx + 2, hy + 5, 10, [C(1, 0.7, 0.3, 0.4), C(1, 0.6, 0.2, 0)])
            Chibi.sphere(g, hx + 2, hy + 4, 13, 10, C(0.86, 0.62, 0.26)); g.oval(hx + 2, hy + 8.4, 11, 3, C(0.70, 0.46, 0.18))
            for dx in [-3.0, 0, 3] as [CGFloat] { g.oval(hx + 2 + dx, hy + 8.4, 1.4, 1.4, C(0.46, 0.28, 0.10)) }; g.curve(P(hx - 3.6, hy + 8), P(hx + 2, hy + 15), P(hx + 7.6, hy + 8), C(0.64, 0.42, 0.16), 1)
        // 腊八：腊八粥 · 腊梅 · 腊八蒜
        case (.laba, 0): bowl(C(0.72, 0.46, 0.36)) { for (dx, c) in [(-3.0, C(0.66, 0.16, 0.18)), (-0.6, C(0.96, 0.90, 0.78)), (1.6, C(0.40, 0.22, 0.20)), (4.2, C(0.98, 0.80, 0.30)), (6, C(0.66, 0.16, 0.18))] as [(CGFloat, NSColor)] { g.oval(hx + dx, hy + 6.8, 2, 1.6, c) } }
        case (.laba, 1): sprig { a, b in Art.blossom(g, a, b, 2.8, outer: C(1, 0.86, 0.32), inner: C(0.86, 0.52, 0.16)) }
        case (.laba, 2):
            g.box(hx + 2, hy + 5, 10, 12, 2.4, C(0.70, 0.88, 0.80, 0.85)); g.box(hx + 2, hy + 11.6, 11, 2.2, 1, C(0.56, 0.42, 0.30))
            for (dx, dy) in [(-2.0, 2.0), (1, 4), (4, 1.6), (-1, 6.6), (3, 7)] as [(CGFloat, CGFloat)] { g.oval(hx + 2 + dx, hy + dy, 3, 3.4, C(0.40, 0.72, 0.44)) }
        default: return false
        }
        let (c, cuff) = armColor(s.base, k)
        if let q = cuff { sphere(g, x + 1.6, y - 0.6, 9, 6.4, q) }
        sphere(g, x + 4, y - 1.6, cuff == nil ? 8 : 5, 5.2, cuff == nil ? c : skin)
        return true
    }
}
