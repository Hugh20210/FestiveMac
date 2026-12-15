import Cocoa
import SpriteKit

// MARK: - 四季伙伴（24 位原创 Q 版角色）。尾巴 / 身体 / 头 / 前爪各是一张贴图，行走与互动动作沿用同一套 AI

@MainActor enum Chibi {
    nonisolated static var ink: NSColor { C(0.15, 0.10, 0.11) }
    static let skin = C(1.0, 0.89, 0.80), hair = C(0.16, 0.11, 0.14), cheek = C(1.0, 0.52, 0.58, 0.55)
    nonisolated static var red: NSColor { C(0.88, 0.16, 0.18) }
    static let gold = C(0.99, 0.80, 0.28), straw = C(0.94, 0.80, 0.48), leaf = C(0.40, 0.70, 0.36)

    static func sphere(_ g: CGContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: NSColor, rot: CGFloat = 0) {
        g.at(x, y, rot: rot) {
            g.clipped(CGPath(ellipseIn: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), transform: nil)) {
                g.radial(-w * 0.12, h * 0.2, max(w, h) * 0.72, [c.mix(.white, 0.28), c, c.mix(C(0.30, 0.14, 0.18), 0.20)], [0, 0.55, 1])
            }
        }
    }
    static func poly(_ pts: [CGPoint]) -> CGPath { let p = CGMutablePath(); p.addLines(between: pts); p.closeSubpath(); return p }

    static func eyes(_ g: CGContext, dx: CGFloat = 4.4, y: CGFloat = 0.6, r: CGFloat = 1.75, x: CGFloat = 1.6, color: NSColor = ink) {
        for s in [-1.0, 1.0] as [CGFloat] {
            g.oval(x + s * dx, y, r * 1.8, r * 2.2, color)
            g.oval(x + s * dx + 0.55, y + 0.75, r * 0.75, r * 0.75, .white)
            g.oval(x + s * dx - 0.5, y - 0.8, r * 0.35, r * 0.35, .white.a(0.8))
        }
    }
    static func cheeks(_ g: CGContext, dx: CGFloat = 7, y: CGFloat = -2.6, x: CGFloat = 1.6) { for s in [-1.0, 1.0] as [CGFloat] { g.oval(x + s * dx, y, 4, 2.6, cheek) } }
    static func smile(_ g: CGContext, _ x: CGFloat = 1.6, _ y: CGFloat = -3.2, _ w: CGFloat = 1.7) {
        g.curve(P(x - w, y + 0.5), P(x - w * 0.5, y - 0.9), P(x, y + 0.2), ink, 0.65); g.curve(P(x, y + 0.2), P(x + w * 0.5, y - 0.9), P(x + w, y + 0.5), ink, 0.65)
    }
    static func nose(_ g: CGContext, _ c: NSColor, _ x: CGFloat = 1.6, _ y: CGFloat = -1.6, _ w: CGFloat = 2.4) { g.oval(x, y, w, w * 0.72, c) }

    static func pointyEars(_ g: CGContext, _ c: NSColor, _ inner: NSColor, h: CGFloat = 8, cLeft: NSColor? = nil) {
        for s in [-1.0, 1.0] as [CGFloat] {
            g.fill(poly([P(s * 10, 4), P(s * 9, 9 + h), P(s * 2.4, 9.4)]), s < 0 ? (cLeft ?? c) : c)
            g.fill(poly([P(s * 8.6, 6), P(s * 8.1, 6.4 + h), P(s * 4.4, 9)]), inner)
        }
    }
    static func longEars(_ g: CGContext) {
        for (x, r) in [(-4.6, 0.16), (4.8, -0.22)] as [(CGFloat, CGFloat)] { g.at(x, 8, rot: r) { sphere(g, 0, 7, 6.2, 18, C(1, 0.98, 0.97)); g.oval(0, 6.6, 3, 12.6, C(1, 0.70, 0.76)) } }
    }
    static func buns(_ g: CGContext, high: Bool) {       // 古风发髻
        g.oval(0.4, 2.4, 23.5, 22.5, hair)
        if high { g.oval(-1, 14, 9, 8, hair); g.at(-1, 18) { g.oval(-3.4, 1, 5.2, 8, hair, rot: 0.5); g.oval(3.4, 1, 5.2, 8, hair, rot: -0.5) } }
        else { for s in [-1.0, 1.0] as [CGFloat] { g.oval(s * 9.4, 11.4, 8.4, 8.4, hair); g.oval(s * 10.6, 1, 4.4, 12, hair) } }
        g.oval(9.6, -3, 4, 13, hair); g.oval(-9.4, -3, 4, 13, hair)
    }
    static func humanFace(_ g: CGContext) {
        sphere(g, 1.2, -1, 19.4, 18.4, skin)
        let p = CGMutablePath(); p.move(to: P(-9, 1)); p.addQuadCurve(to: P(1.6, 8.8), control: P(-7.6, 8.8)); p.addQuadCurve(to: P(11, 1), control: P(10.6, 8.8)); p.addQuadCurve(to: P(3.4, 4.6), control: P(8.6, 5.6)); p.addQuadCurve(to: P(-9, 1), control: P(-5.4, 5.4)); p.closeSubpath()
        g.fill(p, hair)
        eyes(g, dx: 4.2, y: -0.9); cheeks(g, dx: 6.6, y: -4); g.curve(P(0.4, -4.6), P(1.6, -5.7), P(2.8, -4.6), C(0.80, 0.22, 0.26), 0.9)
    }
    static func strawHat(_ g: CGContext, _ y: CGFloat = 8.4, band: NSColor = red) {
        g.oval(0.6, y, 30, 7.4, straw.mix(.black, 0.22)); g.oval(0.6, y + 0.9, 30, 6.8, straw)
        g.clipped(CGPath(rect: CGRect(x: -12, y: y + 1, width: 26, height: 12), transform: nil)) { sphere(g, 0.6, y + 2, 17, 15, straw) }
        g.box(0.6, y + 2.6, 16.8, 2.4, 0.8, band)
        for k in -3...3 { g.line(P(0.6 + CGFloat(k) * 4, y - 1.6), P(0.6 + CGFloat(k) * 3, y + 1.2), straw.mix(.black, 0.18), 0.4) }
    }
    static func gown(_ g: CGContext, _ c: NSColor, _ skirt: NSColor, _ sash: NSColor) {
        let p = CGMutablePath(); p.move(to: P(-5, 16)); p.addQuadCurve(to: P(-12.4, 0.6), control: P(-8, 8)); p.addQuadCurve(to: P(13, 0.6), control: P(0, -1.8)); p.addQuadCurve(to: P(6, 16), control: P(9, 8)); p.closeSubpath()
        g.clipped(p) {
            g.linear(P(0, 0), P(0, 17), [skirt.mix(.white, 0.25), skirt, c], [0, 0.45, 1])
            for k in -3...3 { g.line(P(CGFloat(k) * 1.2, 10), P(CGFloat(k) * 4, 0), skirt.mix(.black, 0.2).a(0.4), 0.5) }
        }
        g.fill(poly([P(-3.4, 17), P(1, 10.4), P(5, 17)]), .white); g.line(P(-4, 17), P(1.2, 10.4), sash, 1.3); g.line(P(5.4, 17), P(0.4, 10.4), sash, 1.3)
        g.box(0.6, 9.6, 12.4, 2.6, 1, sash); g.oval(3.2, 9.6, 3, 3, gold); g.curve(P(3.2, 9), P(5.6, 5), P(4, 1.6), sash, 1.4)
        g.oval(-4, 0.6, 5.4, 2.6, red); g.oval(5, 0.6, 5.4, 2.6, red)
    }
    static func dudou(_ g: CGContext, _ ch: String) {     // 红肚兜
        sphere(g, 0, 9.6, 19, 17, skin); g.oval(-5, 2, 8, 5, skin.mix(.black, 0.06)); g.oval(6, 2, 8, 5, skin)
        let p = poly([P(-4.4, 17.4), P(5.4, 17.4), P(9.6, 9), P(0.6, 1.6), P(-8.4, 9)])
        g.fill(p, red); g.stroke(p, gold, 0.9); g.text(ch, 0.6, 10, 8, gold)
    }

    // MARK: 头

    static func head(_ g: CGContext, _ s: Season, _ k: Int) {
        func fl(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: NSColor = C(1, 0.70, 0.79), _ i: NSColor = C(0.90, 0.32, 0.50)) { Art.blossom(g, x, y, r, outer: c, inner: i) }
        switch (s.base, k) {
        case (.spring, 0):
            longEars(g); sphere(g, 0.6, 0, 22, 19.6, C(1, 0.98, 0.97)); eyes(g, color: C(0.40, 0.10, 0.16)); cheeks(g); nose(g, C(0.96, 0.46, 0.56)); smile(g)
            for (i, x) in [-8.4, -4.2, 0.4, 5, 9.2].enumerated() { Art.leaf(g, CGFloat(x), 8, 5, 2.6, rot: CGFloat(i) * 0.5 + 0.4, leaf); fl(CGFloat(x), 8.4 - abs(CGFloat(x)) * 0.16, i % 2 == 0 ? 3.4 : 2.7, i % 2 == 0 ? C(1, 0.66, 0.76) : C(1, 0.95, 0.86)) }
        case (.spring, 1):
            for a in [-0.4, 0, 0.45] as [CGFloat] { g.at(-1, 9, rot: a) { g.oval(0, 3, 2.4, 6.4, C(0.98, 0.74, 0.18)) } }
            sphere(g, 0.4, 0, 21.4, 20.4, C(1, 0.87, 0.34)); eyes(g, dx: 4.8); cheeks(g, dx: 7.2)
            g.fill(poly([P(-0.6, -1), P(7, -2.6), P(-0.2, -4.2)]), C(0.97, 0.52, 0.16)); g.line(P(0, -2.6), P(6, -2.7), C(0.72, 0.32, 0.08), 0.5); fl(-7, 7.6, 4)
        case (.spring, 2):
            let w = C(1, 0.98, 0.95), o = C(0.96, 0.62, 0.26), b = C(0.28, 0.22, 0.22)
            pointyEars(g, o, C(1, 0.72, 0.74), h: 7, cLeft: b); sphere(g, 0.6, 0, 23, 19.4, w)
            g.clipped(CGPath(ellipseIn: CGRect(x: -10.9, y: -9.7, width: 23, height: 19.4), transform: nil)) { g.oval(-8, 8, 13, 11, b); g.oval(10, 8, 13, 12, o) }
            eyes(g, dx: 4.8, color: C(0.20, 0.32, 0.18)); cheeks(g); nose(g, C(0.95, 0.46, 0.50)); smile(g)
            for s in [-1.0, 1.0] as [CGFloat] { for d in [0, -1.8] as [CGFloat] { g.line(P(1.6 + s * 7, -2.4 + d * 0.6), P(1.6 + s * 12.4, -1.6 + d * 1.4), ink.a(0.4), 0.4) } }
        case (.spring, 3), (.winter, 2):
            for s in [-1.0, 1.0] as [CGFloat] { sphere(g, s * 8.6, 8, 7.8, 7.8, C(0.17, 0.16, 0.18)) }
            sphere(g, 0.6, 0, 24, 20.4, C(0.99, 0.98, 0.97)); for s in [-1.0, 1.0] as [CGFloat] { g.oval(1.4 + s * 5, 0.2, 6.2, 7.6, C(0.17, 0.16, 0.18), rot: s * 0.5) }
            for s in [-1.0, 1.0] as [CGFloat] { g.oval(1.6 + s * 4.6, 0.8, 2.9, 3.4, .white); g.oval(1.9 + s * 4.6, 0.6, 2, 2.4, ink); g.oval(2.3 + s * 4.6, 1.3, 0.8, 0.8, .white) }
            cheeks(g, dx: 8, y: -4); nose(g, ink, 1.6, -2.8); smile(g, 1.6, -4.6)
            if s.base == .spring { g.curve(P(0, 9.6), P(0.4, 13), P(0, 15), leaf, 1); Art.leaf(g, 0, 14, 8, 4, rot: 0.5, leaf); Art.leaf(g, 0, 14, 8, 4, rot: 2.5, leaf.mix(.white, 0.2)) }
            else { let p = CGMutablePath(); p.move(to: P(-9, 7)); p.addCurve(to: P(10, 7), control1: P(-8, 20), control2: P(9, 20)); p.closeSubpath(); g.fill(p, red); for x in [-5.0, 0.5, 6] as [CGFloat] { g.oval(x, 11.4, 2, 2, .white.a(0.85)) }; g.box(0.5, 7.4, 21, 3.8, 1.9, C(1, 0.97, 0.93)); g.oval(0.5, 17.6, 5.4, 5.4, C(1, 0.97, 0.93)) }
        case (.spring, 4):
            let w = C(1, 0.98, 0.94); for i in 0..<11 { let a = CGFloat(i) / 11 * .pi * 2; sphere(g, 0.4 + cos(a) * 9.4, 1.4 + sin(a) * 8.6, 8.6, 8.6, w) }
            for s in [-1.0, 1.0] as [CGFloat] { g.oval(0.6 + s * 11.6, -0.6, 8, 4.6, C(0.95, 0.80, 0.68), rot: -s * 0.45) }
            sphere(g, 1.2, -1.4, 16.6, 15.6, C(0.99, 0.89, 0.79)); for i in 0..<4 { sphere(g, -4 + CGFloat(i) * 3.6, 7, 5.4, 5.4, w) }
            eyes(g, dx: 3.9, y: -0.4); cheeks(g, dx: 6, y: -3.6); nose(g, C(0.90, 0.50, 0.50), 1.6, -2.8, 1.9); smile(g, 1.6, -4.4); fl(8.4, 8, 4.2, C(1, 0.90, 0.48), C(0.95, 0.60, 0.20))
        case (.spring, 5):
            buns(g, high: false); humanFace(g); fl(-9.4, 12, 4.4); fl(9.6, 12.4, 3.8, C(1, 0.93, 0.95)); fl(-5, 8.4, 2.4, C(1, 0.93, 0.95)); g.oval(1.6, 3, 1.5, 1.8, red)
        case (.summer, 0):
            let c = C(0.50, 0.78, 0.36); for s in [-1.0, 1.0] as [CGFloat] { sphere(g, 0.8 + s * 6, 7, 8.4, 8.4, c); g.oval(0.8 + s * 6, 7.4, 6, 6, .white); g.oval(1.4 + s * 6, 7.2, 3.6, 4.2, ink); g.oval(2.2 + s * 6, 8.2, 1.3, 1.3, .white) }
            sphere(g, 0.8, -1.4, 24, 16.6, c); cheeks(g, dx: 8.4, y: -2); g.curve(P(-5.4, -3.2), P(1.4, -7.4), P(8, -3.2), C(0.22, 0.42, 0.18), 1)
            g.oval(0.2, 2.4, 0.9, 0.7, C(0.22, 0.42, 0.18)); g.oval(2.6, 2.4, 0.9, 0.7, C(0.22, 0.42, 0.18))
            Art.lotusLeaf(g, 0.6, 13.4, 27, 9); g.curve(P(0.6, 14.4), P(0.2, 17.6), P(2, 19.4), C(0.30, 0.58, 0.32), 1.2)
        case (.summer, 1):
            sphere(g, 0.4, 0.4, 21, 20, C(1, 0.84, 0.26)); g.at(-3, 9.6, rot: 0.4) { g.oval(0, 2.4, 2.6, 6, C(0.98, 0.72, 0.16)) }; eyes(g, dx: 4.4, y: 1.6); cheeks(g, dx: 7.4, y: -2)
            g.oval(5, -2.4, 10.4, 4.4, C(0.97, 0.52, 0.16)); g.line(P(0.6, -2.4), P(9.8, -2.2), C(0.74, 0.32, 0.08), 0.6)
            g.box(0.4, 6.6, 20, 2.2, 1, C(0.28, 0.66, 0.90)); for s in [-1.0, 1.0] as [CGFloat] { g.oval(1 + s * 4.6, 7.6, 7.6, 5.8, C(0.28, 0.66, 0.90)); g.oval(1 + s * 4.6, 7.6, 5.4, 3.8, C(0.80, 0.96, 1)) }
        case (.summer, 2):
            let c = C(0.64, 0.82, 0.46); sphere(g, 1.6, 0, 19.6, 18.4, c); eyes(g, dx: 4.2, y: 0.8, x: 2.6); cheeks(g, dx: 6.4, x: 2.6); g.curve(P(-0.4, -3.4), P(2.6, -5.8), P(5.6, -3.4), C(0.26, 0.42, 0.20), 0.9)
            g.at(-3, 8.6) { for (x, r) in [(0, 2.6), (-3.4, 2), (3.6, 2.2)] as [(CGFloat, CGFloat)] { g.oval(x, 0, r * 2, r * 1.4, c.mix(.black, 0.18)) } }; Art.lotus(g, 6, 7, 5.4)
        case (.summer, 3), (.autumn, 3):
            let fox = s.base == .autumn, c = fox ? C(0.95, 0.48, 0.16) : C(0.93, 0.66, 0.36)
            pointyEars(g, c, fox ? C(0.28, 0.14, 0.12) : C(1, 0.90, 0.80), h: fox ? 10 : 5); sphere(g, 0.6, 0, 23.4, 19.6, c)
            g.clipped(CGPath(ellipseIn: CGRect(x: -11.1, y: -9.8, width: 23.4, height: 19.6), transform: nil)) { for s in [-1.0, 1.0] as [CGFloat] { g.oval(1.4 + s * 8, -5.6, 14, 12, C(1, 0.97, 0.92)) }; g.oval(1.6, -6, 10, 10, C(1, 0.97, 0.92)); if !fox { for s in [-1.0, 1.0] as [CGFloat] { g.oval(1.6 + s * 4.4, 4.6, 3, 1.8, C(1, 0.97, 0.92)) } } }
            eyes(g, dx: 4.8); cheeks(g, dx: 7.6); nose(g, ink, 1.6, -2, 2.8); smile(g, 1.6, -4)
            if fox { g.at(7, 9, rot: -0.4) { Art.maple(g, 0, 0, 4.6, rot: 0, C(0.86, 0.22, 0.12)) } } else { strawHat(g, 8.2) }
        case (.summer, 4):
            sphere(g, 1, -1.4, 20.6, 18.6, skin); eyes(g, dx: 4.4, y: -1.2); cheeks(g, dx: 7, y: -4.2); g.curve(P(0, -4.6), P(1.6, -6.4), P(3.2, -4.6), C(0.80, 0.20, 0.22), 1)
            let p = CGMutablePath(); p.move(to: P(-11.4, 2)); p.addCurve(to: P(13, 2), control1: P(-11, 19), control2: P(12.6, 19)); p.addQuadCurve(to: P(-11.4, 2), control: P(1, 6)); p.closeSubpath()
            g.clipped(p) { g.linear(P(0, 2), P(0, 16), [C(0.22, 0.56, 0.28), C(0.42, 0.74, 0.36)]); for k in -2...2 { g.curve(P(0.8, 17), P(0.8 + CGFloat(k) * 5, 10), P(0.8 + CGFloat(k) * 6.4, 1), C(0.08, 0.34, 0.16), 1.9) } }
            g.curve(P(0.8, 14.6), P(0.4, 18), P(3.6, 18.4), C(0.30, 0.50, 0.20), 1.3); Art.leaf(g, 2, 17, 6, 3, rot: -0.2, leaf)
        case (.summer, 5):
            buns(g, high: true); humanFace(g); Art.lotus(g, 0.6, 8, 8.6); g.oval(1.6, 3, 1.5, 1.8, C(0.95, 0.40, 0.56))
        case (.autumn, 0):
            longEars(g); sphere(g, 0.6, 0, 22, 19.6, .white); eyes(g, color: C(0.66, 0.12, 0.20)); cheeks(g); nose(g, C(0.96, 0.46, 0.56)); smile(g)
            let m = CGMutablePath(); m.addArc(center: P(0.6, 8), radius: 3.6, startAngle: 0.5, endAngle: 5.2, clockwise: false); m.addArc(center: P(2.2, 8.8), radius: 2.8, startAngle: 4.9, endAngle: 0.7, clockwise: true); g.fill(m, gold)
        case (.autumn, 1):
            let c = C(0.80, 0.46, 0.22); for s in [-1.0, 1.0] as [CGFloat] { sphere(g, s * 7.4, 9, 6, 7.4, c); g.fill(poly([P(s * 6, 11), P(s * 8.6, 17), P(s * 9.6, 10.6)]), c.mix(.black, 0.3)) }
            sphere(g, 0.6, 0, 22.4, 19.4, c); for s in [-1.0, 1.0] as [CGFloat] { g.oval(1.6 + s * 4, -4, 9.4, 8, C(1, 0.92, 0.82)) }
            eyes(g, dx: 4.6, y: 1); cheeks(g, dx: 7.6); nose(g, ink, 1.6, -1.6, 2.2); smile(g); g.box(1.6, -5.6, 2.4, 2.4, 0.4, .white)
        case (.autumn, 2):
            for i in 0..<15 { let a = 0.35 + CGFloat(i) / 14 * 2.9; g.fill(poly([P(cos(a - 0.13) * 8, sin(a - 0.13) * 8), P(cos(a) * 15.4, sin(a) * 14.6), P(cos(a + 0.13) * 8, sin(a + 0.13) * 8)]), i % 2 == 0 ? C(0.42, 0.28, 0.20) : C(0.54, 0.37, 0.26)) }
            sphere(g, 0.6, 0, 21.6, 18.6, C(0.48, 0.32, 0.23)); sphere(g, 2.2, -2, 18, 14.6, C(1, 0.90, 0.77)); eyes(g, dx: 4.2, y: -0.2, x: 2.6); cheeks(g, dx: 6.6, y: -3.8, x: 2.6); nose(g, ink, 3, -2.4, 3); smile(g, 2.8, -4.8)
            Art.maple(g, -6, 12, 5, rot: 0.5, C(0.90, 0.30, 0.12)); sphere(g, 5.4, 13, 7.4, 7, C(0.93, 0.28, 0.20)); g.line(P(5.4, 16), P(6, 18.6), C(0.36, 0.22, 0.12), 1); Art.leaf(g, 6, 17, 4, 2, rot: 0.2, leaf)
        case (.autumn, 4):
            let c = C(0.92, 0.64, 0.28), p = CGMutablePath(); for i in 0...60 { let a = CGFloat(i) / 60 * .pi * 2, r = 11.4 + 0.8 * cos(a * 12); let q = P(0.6 + cos(a) * r, 1 + sin(a) * r * 0.94); if i == 0 { p.move(to: q) } else { p.addLine(to: q) } }
            g.clipped(p) { g.radial(-2, 5, 18, [c.mix(.white, 0.4), c, c.mix(.black, 0.2)]) }; g.stroke(p, c.mix(.black, 0.3), 0.7)
            g.addEllipse(in: CGRect(x: -8, y: -7, width: 17.2, height: 16.2)); g.setStrokeColor(c.mix(.black, 0.25).cgColor); g.setLineWidth(0.6); g.strokePath(); eyes(g); cheeks(g, dx: 6.6); smile(g, 1.6, -2.8, 2)
            g.at(0.4, 11) { for i in 0..<4 { g.at(0, 0, rot: CGFloat(i) * .pi / 2) { g.oval(0, 2, 2.6, 3.4, gold) } }; g.oval(0, 0, 1.6, 1.6, C(0.90, 0.46, 0.12)) }
        case (.autumn, 5):
            buns(g, high: true); humanFace(g); g.line(P(-10, 14), P(8, 15.6), gold, 1.1); g.oval(8.4, 15.6, 2.6, 2.6, C(0.95, 0.40, 0.36)); g.line(P(-10, 14), P(-10.6, 10), gold, 0.6); g.oval(-10.6, 9.6, 1.6, 1.6, gold); g.oval(1.6, 3, 1.5, 1.8, red)
        case (.winter, 0):
            let f = C(1, 0.96, 0.88); for i in 0..<16 { let a = CGFloat(i) / 16 * .pi * 2; g.oval(0.6 + cos(a) * 11.2, 0.6 + sin(a) * 9.8, 6, 6, i % 2 == 0 ? f : gold) }
            sphere(g, 0.6, 0.6, 22.6, 19.4, red)
            for s in [-1.0, 1.0] as [CGFloat] { g.oval(1.4 + s * 5, 2.4, 8.2, 8.2, gold); g.oval(1.4 + s * 5, 2.4, 6.8, 6.8, .white); g.oval(2 + s * 5, 2.2, 3.9, 4.6, ink); g.oval(2.8 + s * 5, 3.4, 1.3, 1.3, .white); g.curve(P(1.4 + s * 1.6, 6.8), P(1.4 + s * 5, 9.8), P(1.4 + s * 9.4, 7), f, 1.8) }
            g.oval(1.4, -1.8, 5.4, 3.8, gold); g.fill(CGPath(ellipseIn: CGRect(x: -5.6, y: -8.6, width: 14, height: 5.2), transform: nil), C(0.40, 0.05, 0.08)); for x in [-2.0, 1.4, 4.8] as [CGFloat] { g.box(x, -4.8, 2.6, 1.8, 0.4, .white) }
            g.oval(1.4, -10, 11, 3.8, f); g.fill(poly([P(-1.6, 8.6), P(1.4, 15.4), P(4.4, 8.6)]), gold); g.oval(1.4, 15.6, 3.4, 3.4, C(0.30, 0.72, 0.50))
        case (.winter, 1):
            let c = C(0.98, 0.68, 0.22); for s in [-1.0, 1.0] as [CGFloat] { sphere(g, s * 8.6, 8.2, 8, 8, c); g.oval(s * 8.6, 8, 4.4, 4.4, red.mix(.white, 0.3)) }
            sphere(g, 0.6, 0, 24, 20.4, c); g.oval(1.6, -5, 12, 8, C(1, 0.96, 0.88)); g.text("王", 1.2, 6.6, 7, C(0.26, 0.12, 0.08), font: "PingFangSC-Semibold")
            for s in [-1.0, 1.0] as [CGFloat] { for d in [0, -2.6] as [CGFloat] { g.line(P(0.6 + s * 11.6, 0.6 + d), P(0.6 + s * 8.2, 0 + d), C(0.26, 0.12, 0.08), 1.2) } }
            eyes(g, dx: 4.9, y: 0.4); cheeks(g, dx: 7.4, y: -3.4); nose(g, C(0.90, 0.36, 0.36), 1.6, -2.2, 2.8); smile(g, 1.6, -4.2)
        case (.winter, 3):
            let c = C(1, 0.97, 0.90), p = CGMutablePath(); p.move(to: P(-12.6, -5.4)); p.addCurve(to: P(14, -5.4), control1: P(-13.6, 18.4), control2: P(15, 18.4)); p.addQuadCurve(to: P(-12.6, -5.4), control: P(0.7, -12)); p.closeSubpath()
            g.clipped(p) { g.radial(-2, 4, 22, [.white, c, c.mix(C(0.72, 0.55, 0.36), 0.35)], [0, 0.6, 1]) }; g.stroke(p, C(0.80, 0.66, 0.48), 0.6)
            for i in 0..<9 { let t = CGFloat(i) / 8, x = -10.4 + t * 22, y = -1 + sin(t * .pi) * 12.6; g.curve(P(x, y), P(x + (t - 0.5) * 2, y + 1.6), P(x + (t - 0.5) * 3.4, y + 3.4), C(0.78, 0.62, 0.44), 1.1) }
            eyes(g, y: -0.6); cheeks(g, dx: 7.4, y: -3.8); smile(g, 1.6, -3.6, 2)
        case (.winter, 4):
            let c = C(0.30, 0.70, 0.48); for i in 0..<9 { let a = 0.5 + CGFloat(i) / 8 * 2.9; g.at(0.4 + cos(a) * 9.6, 0.6 + sin(a) * 8.6, rot: a - .pi / 2) { Art.leaf(g, 0, 0, 7, 4, rot: .pi / 2, i % 2 == 0 ? gold : C(0.98, 0.52, 0.20)) } }
            for s in [-1.0, 1.0] as [CGFloat] { g.curve(P(0.8 + s * 4.6, 8), P(0.8 + s * 6, 13), P(0.8 + s * 8.6, 16), gold, 2.2); g.line(P(0.8 + s * 6.2, 12.6), P(0.8 + s * 4.4, 15.6), gold, 1.5) }
            sphere(g, 0.8, 0, 22.4, 18.8, c); sphere(g, 2.6, -4, 14.6, 8.8, C(0.76, 0.92, 0.62)); eyes(g, dx: 4.6, y: 1.6); cheeks(g, dx: 7.8, y: -1.8)
            for s in [-1.0, 1.0] as [CGFloat] { g.oval(2.6 + s * 2, -2.6, 1.2, 0.9, C(0.16, 0.42, 0.26)); g.curve(P(2.6 + s * 6, -3.6), P(2.6 + s * 11, -3), P(2.6 + s * 12.4, -7.4), gold, 0.9) }; g.curve(P(-0.6, -5.4), P(2.6, -7.2), P(5.8, -5.4), C(0.16, 0.42, 0.26), 0.8)
        default:
            for s in [-1.0, 1.0] as [CGFloat] { g.oval(0.8 + s * 8, 10, 7.4, 7.4, hair); g.oval(0.8 + s * 7, 7.6, 4.4, 2.8, red) }
            sphere(g, 0.8, -0.6, 23, 20, skin); g.clipped(CGPath(rect: CGRect(x: -5, y: 5.4, width: 12, height: 6), transform: nil)) { g.oval(0.8, 5, 10, 10, hair) }
            eyes(g, dx: 4.6, y: -0.6); cheeks(g, dx: 7.6, y: -3.8); g.curve(P(-0.6, -4), P(1.6, -6.6), P(3.8, -4), C(0.80, 0.16, 0.20), 1.1); g.oval(1.4, 3.6, 1.9, 1.9, red)
        }
    }

    // MARK: 身体（脚底 y=0，肩约 y=17）

    static func torso(_ g: CGContext, _ s: Season, _ k: Int) {
        func animal(_ fur: NSColor, _ belly: NSColor, _ foot: NSColor? = nil) {
            let f = foot ?? fur; sphere(g, -5.6, 2.4, 9, 5.4, f.mix(.black, 0.07)); sphere(g, 0, 9.6, 19.6, 17.4, fur); g.oval(1.6, 8.6, 12.4, 12.4, belly); sphere(g, 6, 2.4, 9, 5.4, f)
        }
        func scarf(_ c: NSColor, _ t: NSColor) { g.box(1, 16.6, 17.6, 4.8, 2.4, c); g.at(-4, 15, rot: 0.2) { g.box(0, -4, 4.8, 9, 1.6, t); g.line(P(-2.2, -7), P(2.2, -7), c, 0.8) } }
        func bell(_ ribbon: NSColor) { g.box(1, 16.4, 16, 2.6, 1.3, ribbon); g.oval(2.6, 14.4, 4.6, 4.6, gold); g.line(P(1, 14), P(4.2, 14), gold.mix(.black, 0.4), 0.5); g.oval(2.6, 13.1, 0.9, 0.9, ink) }
        switch (s.base, k) {
        case (.spring, 0): animal(C(1, 0.98, 0.97), .white); g.oval(-2.6, 16, 6.6, 4.4, C(1, 0.52, 0.66), rot: 0.4); g.oval(4, 16, 6.6, 4.4, C(1, 0.52, 0.66), rot: -0.4); g.oval(0.8, 16, 2.8, 2.8, gold)
        case (.spring, 1): for x in [-4.0, 4.4] as [CGFloat] { g.line(P(x, 5), P(x, 1), C(0.97, 0.56, 0.16), 1.6); g.oval(x + 1.2, 0.9, 6, 2.2, C(0.97, 0.56, 0.16)) }; sphere(g, 0, 10, 20, 17, C(1, 0.87, 0.34)); g.oval(2, 8.6, 12, 11, C(1, 0.95, 0.66)); sphere(g, -7.4, 11, 7, 10, C(0.99, 0.78, 0.22), rot: 0.4)
        case (.spring, 2): animal(C(1, 0.98, 0.95), .white); g.oval(-6.4, 11, 8, 9, C(0.96, 0.62, 0.26)); bell(red)
        case (.spring, 3): animal(C(0.99, 0.98, 0.97), .white, C(0.17, 0.16, 0.18)); g.box(0, 15, 20, 5.4, 2.7, C(0.17, 0.16, 0.18))
        case (.spring, 4): for x in [-5.0, 5.4] as [CGFloat] { g.box(x, 2.6, 4, 5.4, 1.6, C(0.46, 0.34, 0.30)) }; for i in 0..<12 { let a = CGFloat(i) / 12 * .pi * 2; sphere(g, cos(a) * 7.6, 10 + sin(a) * 5.8, 8.4, 8.4, C(1, 0.98, 0.94)) }; g.oval(0, 10, 14, 11, C(1, 0.98, 0.94)); bell(C(0.46, 0.72, 0.44))
        case (.spring, 5): gown(g, C(0.99, 0.66, 0.76), C(1, 0.82, 0.88), C(0.52, 0.76, 0.48))
        case (.summer, 0): animal(C(0.50, 0.78, 0.36), C(0.90, 0.97, 0.72)); g.oval(8.6, 1.2, 7, 2.4, C(0.42, 0.70, 0.30)); g.oval(-7, 1.2, 7, 2.4, C(0.42, 0.70, 0.30))
        case (.summer, 1): for x in [-4.0, 4.4] as [CGFloat] { g.oval(x + 1.2, 1.2, 7.4, 2.8, C(0.97, 0.56, 0.16)) }; sphere(g, 0, 10, 20.6, 16.6, C(1, 0.84, 0.26)); g.at(0.4, 8) { for i in 0..<8 { g.saveGState(); g.clip(to: CGRect(x: -14 + CGFloat(i) * 3.5, y: -6, width: 3.5, height: 12)); g.box(0, 0, 27, 7.4, 3.7, i % 2 == 0 ? red : .white); g.restoreGState() } }
        case (.summer, 2):
            sphere(g, -6, 2.6, 8, 5.4, C(0.56, 0.76, 0.40)); sphere(g, 6, 2.6, 8, 5.4, C(0.64, 0.82, 0.46)); sphere(g, -1.4, 10.4, 23, 18.6, C(0.46, 0.40, 0.24)); sphere(g, 4, 9.4, 13, 14, C(0.96, 0.92, 0.66))
            g.saveGState(); for (x, y) in [(-8, 11), (-4.6, 15), (-5.4, 6.4), (-10, 7)] as [(CGFloat, CGFloat)] { let h = poly((0..<6).map { P(x + cos(CGFloat($0) * .pi / 3) * 2.8, y + sin(CGFloat($0) * .pi / 3) * 2.8) }); g.fill(h, C(0.62, 0.56, 0.30)); g.stroke(h, C(0.34, 0.28, 0.16), 0.5) }; g.restoreGState()
        case (.summer, 3): animal(C(0.93, 0.66, 0.36), C(1, 0.97, 0.92)); g.box(1, 16.4, 17, 4.4, 2, C(0.22, 0.52, 0.78)); for x in [-5.0, -1, 3, 7] as [CGFloat] { g.oval(x, 16.4, 1.4, 1.4, .white) }; g.fill(poly([P(-3, 15), P(5, 15), P(1, 10)]), C(0.22, 0.52, 0.78))
        case (.summer, 4): dudou(g, s.bibChar)
        case (.summer, 5): gown(g, C(0.56, 0.82, 0.66), C(0.98, 0.72, 0.82), C(0.96, 0.46, 0.62))
        case (.autumn, 0): animal(.white, .white); let p = poly([P(-8.6, 16.6), P(10, 16.6), P(11, 4), P(-9.6, 4)]); g.fill(p, C(0.42, 0.40, 0.72)); g.line(P(0.8, 16), P(0.8, 4), gold, 1.4); g.box(0.7, 10, 20, 2.2, 0.6, gold); g.oval(0.8, 10, 4, 4, C(0.98, 0.94, 0.80))
        case (.autumn, 1): animal(C(0.80, 0.46, 0.22), C(1, 0.92, 0.82)); scarf(C(0.36, 0.56, 0.34), C(0.94, 0.72, 0.28))
        case (.autumn, 2): for i in 0..<12 { let a = 1.0 + CGFloat(i) / 11 * 2.9; g.fill(poly([P(-2 + cos(a - 0.16) * 8, 10 + sin(a - 0.16) * 7), P(-2 + cos(a) * 14, 10 + sin(a) * 12), P(-2 + cos(a + 0.16) * 8, 10 + sin(a + 0.16) * 7)]), i % 2 == 0 ? C(0.42, 0.28, 0.20) : C(0.54, 0.37, 0.26)) }; animal(C(0.50, 0.34, 0.24), C(1, 0.90, 0.77), C(0.90, 0.74, 0.60))
        case (.autumn, 3): animal(C(0.95, 0.48, 0.16), C(1, 0.97, 0.92), C(0.28, 0.14, 0.12)); scarf(C(0.24, 0.50, 0.46), C(0.94, 0.82, 0.50))
        case (.autumn, 4): dudou(g, s.bibChar)
        case (.autumn, 5): gown(g, C(0.94, 0.94, 1), C(0.72, 0.66, 0.94), C(0.98, 0.78, 0.34))
        case (.winter, 0): animal(red, C(1, 0.80, 0.32), C(1, 0.96, 0.88)); for i in 0..<7 { g.oval(-8 + CGFloat(i) * 3, 16 - abs(CGFloat(i) - 3) * 0.6, 4.4, 4.4, i % 2 == 0 ? gold : C(1, 0.96, 0.88)) }; for (x, y) in [(-2, 10), (4, 10), (1, 6)] as [(CGFloat, CGFloat)] { g.addArc(center: P(x, y), radius: 2, startAngle: 0, endAngle: .pi, clockwise: false); g.setStrokeColor(red.cgColor); g.setLineWidth(0.8); g.strokePath() }
        case (.winter, 1): animal(C(0.98, 0.68, 0.22), C(1, 0.96, 0.88)); for (x, y, r) in [(-8, 12, 0.3), (-8.6, 8, 0)] as [(CGFloat, CGFloat, CGFloat)] { g.at(x, y, rot: r) { g.line(P(-1, 0), P(3, 0), C(0.26, 0.12, 0.08), 1.3) } }; g.fill(poly([P(-5, 17.4), P(7, 17.4), P(9, 9), P(1, 5.6), P(-7, 9)]), red); g.text("福", 1, 11.4, 6.6, gold)
        case (.winter, 2): animal(C(0.99, 0.98, 0.97), .white, C(0.17, 0.16, 0.18)); g.box(0, 14, 20, 5, 2.5, C(0.17, 0.16, 0.18)); scarf(red, C(0.74, 0.08, 0.12)); g.text("福", -4, 10.4, 4, gold)
        case (.winter, 3): sphere(g, -5, 2.4, 8, 5, C(0.95, 0.88, 0.76)); sphere(g, 6, 2.4, 8, 5, C(1, 0.95, 0.86)); sphere(g, 0.6, 9, 19, 15, C(1, 0.97, 0.90)); let a = poly([P(-7, 15), P(8.4, 15), P(9.6, 4.4), P(-8.4, 4.4)]); g.fill(a, red); g.stroke(a, gold, 0.8); g.text("饺", 0.7, 9.6, 7, gold)
        case (.winter, 4): animal(C(0.30, 0.70, 0.48), C(0.98, 0.90, 0.58)); for y in [5.6, 8.4, 11.2] as [CGFloat] { g.curve(P(-3, y), P(1.6, y - 1.6), P(6.4, y), C(0.86, 0.66, 0.28), 0.8) }; scarf(red, red.mix(.black, 0.15))
        default: dudou(g, "福")
        }
    }

    // MARK: 尾巴（挂点在画布 (20,8)）

    static func tail(_ g: CGContext, _ s: Season, _ k: Int) -> Bool {
        let (x, y): (CGFloat, CGFloat) = (20, 8)
        switch (s.base, k) {
        case (.spring, 0), (.autumn, 0): sphere(g, x - 2, y, 7, 7, .white)
        case (.spring, 2): g.curve(P(x, y), P(x - 12, y - 2), P(x - 9, y + 13), C(0.96, 0.62, 0.26), 3.8); g.curve(P(x - 9.6, y + 8), P(x - 10, y + 11), P(x - 9, y + 13), C(0.28, 0.22, 0.22), 3.8)
        case (.spring, 4): sphere(g, x - 1, y, 7, 6, C(1, 0.98, 0.94))
        case (.spring, 1), (.summer, 1): g.fill(poly([P(x + 2, y + 3), P(x - 7, y + 5), P(x, y - 4)]), C(0.98, 0.78, 0.22))
        case (.summer, 2): g.fill(poly([P(x + 2, y - 1), P(x - 6, y - 5), P(x + 2, y - 5)]), C(0.56, 0.76, 0.40))
        case (.summer, 3): g.curve(P(x, y), P(x - 10, y + 4), P(x - 4, y + 10), C(0.93, 0.66, 0.36), 5); g.curve(P(x - 5.6, y + 8), P(x - 6, y + 10), P(x - 3.4, y + 9.6), C(1, 0.97, 0.92), 3.4)
        case (.autumn, 1): let p = CGMutablePath(); p.move(to: P(x + 2, y - 4)); p.addCurve(to: P(x - 4, y + 27), control1: P(x - 24, y - 4), control2: P(x - 20, y + 28)); p.addCurve(to: P(x - 4, y + 15), control1: P(x + 6, y + 27), control2: P(x + 4, y + 14)); p.addCurve(to: P(x + 2, y - 4), control1: P(x - 10, y + 14), control2: P(x - 4, y + 4)); p.closeSubpath(); g.clipped(p) { g.radial(x - 8, y + 12, 18, [C(0.96, 0.70, 0.42), C(0.80, 0.46, 0.22), C(0.60, 0.30, 0.14)]) }
        case (.autumn, 3): g.at(x, y, rot: 0.5) { let p = CGMutablePath(); p.move(to: .zero); p.addCurve(to: P(-2, 24), control1: P(-15, 6), control2: P(-10, 20)); p.addCurve(to: .zero, control1: P(6, 18), control2: P(6, 6)); g.fill(p, C(0.95, 0.48, 0.16)); g.clipped(p) { g.oval(-2, 22, 18, 14, C(1, 0.97, 0.92)) } }
        case (.winter, 0): for (i, c) in [red, gold, C(1, 0.96, 0.88)].enumerated() { g.at(x, y, rot: 0.3 + CGFloat(i) * 0.4) { g.oval(0, 7, 4, 13, c) } }
        case (.winter, 1): g.curve(P(x, y), P(x - 12, y), P(x - 9, y + 14), C(0.98, 0.68, 0.22), 4); for d in [0.45, 0.7, 0.95] as [CGFloat] { g.oval(x - 9.4 + (1 - d) * 4, y + 13 * d, 4.4, 1.8, C(0.26, 0.12, 0.08)) }
        case (.winter, 4): g.curve(P(x, y), P(x - 13, y - 3), P(x - 10, y + 11), C(0.30, 0.70, 0.48), 4.4); Art.leaf(g, x - 10, y + 9, 10, 6, rot: 1.8, gold)
        default: return false
        }
        return true
    }

    // MARK: 前爪 + 手持物（支点在画布 (12,12)）

    static func paw(_ g: CGContext, _ s: Season, _ k: Int) {
        if festivalPaw(g, s, k) { return }
        let x: CGFloat = 12, y: CGFloat = 12
        func arm(_ c: NSColor, _ cuff: NSColor? = nil) { if let q = cuff { sphere(g, x + 1.6, y - 0.6, 9, 6.4, q) }; sphere(g, x + 4, y - 1.6, cuff == nil ? 8 : 5, 5.2, cuff == nil ? c : skin) }
        let hx = x + 6.4, hy = y - 1
        func stick(_ top: CGFloat, _ c: NSColor, _ w: CGFloat = 1.1) { g.line(P(hx, hy - 5), P(hx + 1.4, hy + top), c, w) }
        switch (s.base, k) {
        case (.spring, 0): stick(10, leaf); g.at(hx + 1.6, hy + 9) { let p = Art.lotusPetalPath(7, 9); g.fill(p, C(0.97, 0.40, 0.50)); g.at(-1.4, 0, rot: 0.3) { g.fill(p, C(1, 0.56, 0.62)) }; g.at(1.4, 0, rot: -0.3) { g.fill(p, C(0.90, 0.30, 0.42)) } }; arm(C(1, 0.98, 0.97))
        case (.spring, 1), (.summer, 1): sphere(g, x + 2, y - 1, 10, 6, C(0.99, 0.76, 0.20), rot: -0.3)
        case (.spring, 2): stick(12, C(0.60, 0.42, 0.26)); for a in [-0.5, 0, 0.5] as [CGFloat] { g.at(hx + 1.4, hy + 12, rot: a) { g.oval(0, 3, 2, 7, [C(1, 0.5, 0.6), gold, C(0.5, 0.8, 0.5)][Int(a * 2) + 1]) } }; arm(.white)
        case (.spring, 3): stick(14, C(0.50, 0.74, 0.36), 2.2); for h in [2.0, 7, 12] as [CGFloat] { g.line(P(hx - 0.6, hy + h), P(hx + 2.4, hy + h), C(0.32, 0.54, 0.24), 0.7) }; Art.leaf(g, hx + 1, hy + 12, 7, 3, rot: 0.6, leaf); Art.leaf(g, hx + 1, hy + 8, 7, 3, rot: 2.6, leaf); arm(C(0.17, 0.16, 0.18))
        case (.spring, 4): sphere(g, x + 3, y - 2, 7, 6, C(1, 0.98, 0.94)); g.oval(x + 6, y - 3, 3, 3, C(0.46, 0.34, 0.30))
        case (.spring, 5): g.curve(P(hx, hy - 4), P(hx + 1, hy + 6), P(hx + 4, hy + 13), C(0.44, 0.28, 0.20), 1.2); for (a, b, r) in [(4, 13, 3.6), (1, 7, 3), (4.6, 8, 2.6)] as [(CGFloat, CGFloat, CGFloat)] { Art.blossom(g, hx + a, hy + b, r, outer: C(1, 0.74, 0.82), inner: C(0.90, 0.32, 0.50)) }; arm(skin, C(0.99, 0.66, 0.76))
        case (.summer, 0): stick(12, C(0.36, 0.62, 0.34)); Art.lotus(g, hx + 1.4, hy + 10, 7.4); arm(C(0.50, 0.78, 0.36))
        case (.summer, 2): stick(15, C(0.36, 0.62, 0.34)); Art.lotusLeaf(g, hx + 1, hy + 16, 18, 8); arm(C(0.64, 0.82, 0.46))
        case (.summer, 3): stick(5, C(0.60, 0.42, 0.26), 1.6); g.oval(hx + 2, hy + 9, 12, 11, C(0.96, 0.88, 0.62)); g.oval(hx + 2, hy + 9, 10, 9, C(0.99, 0.95, 0.78)); Art.leaf(g, hx - 1, hy + 7, 7, 3, rot: 0.6, leaf); arm(C(0.93, 0.66, 0.36))
        case (.summer, 4): stick(3, straw, 1.6); g.box(hx + 1.4, hy + 8, 7, 10, 3.4, C(0.95, 0.32, 0.36)); g.box(hx + 1.4, hy + 4, 7, 2.6, 1, C(0.42, 0.74, 0.36)); for (a, b) in [(-1, 8), (2.6, 9.6), (1.6, 6.6)] as [(CGFloat, CGFloat)] { g.oval(hx + a + 0.6, hy + b, 0.9, 1.4, ink) }; arm(skin)
        case (.summer, 5): stick(12, C(0.36, 0.62, 0.34)); Art.lotus(g, hx + 1.4, hy + 10, 8, C(0.99, 0.66, 0.78)); arm(skin, C(0.56, 0.82, 0.66))
        case (.autumn, 0): g.line(P(hx, hy - 4), P(hx + 2, hy + 12), C(0.66, 0.44, 0.26), 2); g.at(hx + 2, hy + 12, rot: -0.12) { g.box(0, 2, 5, 8, 2, C(0.78, 0.56, 0.36)) }; arm(.white)
        case (.autumn, 1): sphere(g, hx + 1.6, hy + 1.4, 7.4, 8.4, C(0.80, 0.54, 0.24)); g.clipped(CGPath(rect: CGRect(x: hx - 4, y: hy + 2.6, width: 12, height: 6), transform: nil)) { g.oval(hx + 1.6, hy + 2.6, 9, 7, C(0.48, 0.30, 0.16)) }; g.line(P(hx + 1.6, hy + 5.6), P(hx + 2, hy + 8), C(0.48, 0.30, 0.16), 1.2); arm(C(0.80, 0.46, 0.22))
        case (.autumn, 2): sphere(g, hx + 1.4, hy + 1, 8, 7, C(0.97, 0.52, 0.16)); for r in [0.4, 1.4, 2.6] as [CGFloat] { Art.leaf(g, hx + 1.4, hy + 4, 3.4, 2, rot: r, leaf) }; arm(C(0.90, 0.74, 0.60))
        case (.autumn, 3): stick(6, C(0.50, 0.30, 0.16)); Art.maple(g, hx + 2, hy + 10, 7, rot: -0.2, C(0.90, 0.26, 0.12)); arm(C(0.28, 0.14, 0.12))
        case (.autumn, 4): g.line(P(hx - 2, hy), P(hx + 7, hy + 5), C(0.50, 0.30, 0.16), 1.1); g.line(P(hx + 7, hy + 5), P(hx + 7, hy + 2), gold, 0.6); Art.lantern(g, hx + 7, hy - 2.4, 9, red); arm(skin)
        case (.autumn, 5): g.line(P(hx - 2, hy), P(hx + 7, hy + 6), C(0.50, 0.30, 0.16), 1.1); g.line(P(hx + 7, hy + 6), P(hx + 7, hy + 2), gold, 0.6); g.oval(hx + 7, hy - 2, 9, 8, C(1, 0.95, 0.80)); for q in [-1.6, 1.6] as [CGFloat] { g.oval(hx + 7 + q, hy + 3, 2, 5, C(1, 0.95, 0.80)) }; g.oval(hx + 8.4, hy - 1.4, 1.2, 1.4, red); arm(skin, C(0.94, 0.94, 1))
        case (.winter, 0): sphere(g, hx + 2, hy + 1, 8, 8, gold); g.line(P(hx - 1, hy + 2), P(hx + 5, hy + 2), red, 0.9); g.line(P(hx + 2, hy - 2), P(hx + 2, hy + 4), red, 0.9); arm(C(1, 0.96, 0.88))
        case (.winter, 1): stick(16, straw); for i in 0..<4 { sphere(g, hx + 0.4 + CGFloat(i) * 0.36, hy + 3 + CGFloat(i) * 4.2, 5, 5, C(0.90, 0.14, 0.16)); g.oval(hx - 0.6 + CGFloat(i) * 0.36, hy + 4 + CGFloat(i) * 4.2, 1.4, 1.2, .white.a(0.8)) }; arm(C(0.98, 0.68, 0.22))
        case (.winter, 2): g.line(P(hx - 2, hy), P(hx + 7, hy + 5), C(0.50, 0.30, 0.16), 1.1); g.line(P(hx + 7, hy + 5), P(hx + 7, hy + 2), gold, 0.6); Art.lantern(g, hx + 7, hy - 2.4, 9.4, red); arm(C(0.17, 0.16, 0.18))
        case (.winter, 3): g.clipped(CGPath(rect: CGRect(x: hx - 5, y: hy - 6, width: 14, height: 7), transform: nil)) { sphere(g, hx + 2, hy + 1, 11, 11, C(0.96, 0.97, 1)) }; g.oval(hx + 2, hy + 1, 11, 3, C(0.98, 0.92, 0.80)); g.line(P(hx - 3, hy - 1.4), P(hx + 7, hy - 1.4), C(0.20, 0.36, 0.76), 1); for q in [-1.0, 2, 5] as [CGFloat] { g.curve(P(hx + q, hy + 4), P(hx + q + 1.6, hy + 6), P(hx + q, hy + 8.4), .white.a(0.75), 0.8) }; arm(C(1, 0.95, 0.86))
        case (.winter, 4): g.radial(hx + 2, hy + 4, 8, [C(1, 0.95, 0.66, 0.7), C(1, 0.80, 0.3, 0)]); sphere(g, hx + 2, hy + 4, 7.4, 7.4, C(1, 0.93, 0.74)); arm(C(0.30, 0.70, 0.48))
        default: // 年画鲤鱼
            g.at(hx + 2, hy + 2, rot: 0.7) { g.fill(poly([P(-6, 0), P(-11, 4.4), P(-9.6, 0), P(-11, -4.4)]), C(0.98, 0.52, 0.22)); sphere(g, 0, 0, 14, 7.6, C(0.95, 0.30, 0.20)); for i in 0..<3 { g.addArc(center: P(-3 + CGFloat(i) * 2.6, 0), radius: 2, startAngle: -1.2, endAngle: 1.2, clockwise: false); g.setStrokeColor(gold.cgColor); g.setLineWidth(0.6); g.strokePath() }; g.oval(4.6, 1, 2, 2, .white); g.oval(4.9, 1, 1.1, 1.1, ink); Art.leaf(g, -1, 3, 5, 3, rot: 1.8, gold) }
            arm(skin)
        }
    }
}

extension SnowScene {
    func makeSeasonBuddyNode(_ s: Season, _ k: Int) -> (SKNode, SKNode, SKNode) {
        let root = SKNode(), scaler = SKNode(), body = SKNode(), pawF = SKNode()
        scaler.setScale(1.24); root.addChild(scaler); scaler.addChild(body)
        let key = "bud\(s.rawValue)\(k)"
        var hasTail = false
        let tt = Art.tex(key + "t", 28, 40, scale: 4) { hasTail = Chibi.tail($0, s, k) }
        _ = hasTail
        let tail = SKSpriteNode(texture: tt); tail.size = CGSize(width: 28, height: 40); tail.anchorPoint = CGPoint(x: 20.0 / 28, y: 8.0 / 40)
        tail.position = CGPoint(x: -7, y: 7); tail.zPosition = -0.5; body.addChild(tail)
        tail.run(.repeatForever(.sequence([.rotate(toAngle: 0.16, duration: 0.42), .rotate(toAngle: -0.12, duration: 0.42)])))
        body.addChild(Art.sprite(key + "b", 34, 26, scale: 4, anchor: CGPoint(x: 0.5, y: 2 / 26), z: 1) { g in g.at(17, 2) { Chibi.torso(g, s, k) } })
        let head = Art.sprite(key + "h", 36, 42, scale: 4, anchor: CGPoint(x: 0.5, y: 15 / 42), at: CGPoint(x: 2.4, y: 24), z: 4) { g in g.at(18, 15) { Chibi.head(g, s, k) } }
        head.run(.repeatForever(.sequence([.rotate(toAngle: 0.035, duration: 0.8), .rotate(toAngle: -0.03, duration: 0.8)])))
        body.addChild(head)
        pawF.position = CGPoint(x: 7, y: 11); pawF.zPosition = 5
        pawF.addChild(Art.sprite(key + "p", 34, 40, scale: 4, anchor: CGPoint(x: 12.0 / 34, y: 12.0 / 40)) { Chibi.paw($0, s, k) })
        body.addChild(pawF)
        return (root, body, pawF)
    }

    /// 礼物里蹦出的当季小物件（圣诞沿用原版玩具）
    func seasonPrize() -> SKNode? {
        guard let e = Season.current.theme.prizes.randomElement() else { return nil }
        let n = SKNode()
        n.addChild(Art.glow(40, Season.current.theme.glint, 0.6, z: -1))
        let l = SKLabelNode(text: e); l.fontSize = 20; l.verticalAlignmentMode = .center
        n.addChild(l)
        return n
    }

    /// 油纸伞：四季伙伴从高处飘落时撑开
    func makeOilPaperUmbrella() -> SKNode {
        let s = Season.current
        let root = SKNode(); root.zPosition = -0.3
        let c = [C(0.96, 0.52, 0.64), C(0.36, 0.70, 0.60), C(0.90, 0.46, 0.18), C(0.84, 0.16, 0.16)][min(3, s.base.rawValue)]
        root.addChild(Art.sprite("umb\(s.rawValue)", 64, 58, scale: 3, anchor: CGPoint(x: 0.5, y: 0), at: CGPoint(x: 0, y: 14)) { g in
            g.line(P(32, 0), P(32, 46), C(0.60, 0.42, 0.26), 1.8); g.oval(32, 0.8, 3, 3, red: true)
            let p = CGMutablePath(); p.move(to: P(3, 26)); p.addQuadCurve(to: P(32, 50), control: P(14, 44)); p.addQuadCurve(to: P(61, 26), control: P(50, 44)); p.addQuadCurve(to: P(3, 26), control: P(32, 33)); p.closeSubpath()
            g.clipped(p) {
                g.linear(P(0, 26), P(0, 50), [c.mix(.black, 0.12), c, c.mix(.white, 0.35)])
                for k in -4...4 { g.curve(P(32, 50), P(32 + CGFloat(k) * 5, 40), P(32 + CGFloat(k) * 7.6, 25), c.mix(.black, 0.3).a(0.6), 0.6) }
                for (x, y, r) in [(18, 33, 4), (45, 34, 4.4), (31, 40, 3.4)] as [(CGFloat, CGFloat, CGFloat)] { Art.blossom(g, x, y, r, outer: .white, inner: c, squash: 0.7) }
            }
            g.stroke(p, C(0.36, 0.20, 0.14).a(0.7), 0.7); g.box(32, 51, 3, 5, 1, C(0.36, 0.20, 0.14))
        })
        root.setScale(0.15)
        root.run(.sequence([.scale(to: 1.08, duration: 0.14), .scale(to: 1.0, duration: 0.10)]))
        return root
    }
}
private extension CGContext { func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, red: Bool) { oval(x, y, w, h, C(0.86, 0.15, 0.15)) } }
