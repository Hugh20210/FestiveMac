import Cocoa

// MARK: - 主题层：春 / 夏 / 秋 / 冬 / 圣诞
// 引擎（堆积物理、滚球、伙伴 AI、清扫车、屏保……）只有一套；每个主题提供自己的外观、文案与手感参数。

@inline(__always) func C(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(calibratedRed: r, green: g, blue: b, alpha: a)
}

/// 画面底子：节日主题借用某一季的整套美术（飘落物、伙伴、屏保……），再叠加节日专属元素
enum Look: Int { case spring = 0, summer, autumn, winter, christmas }

enum Season: Int, CaseIterable {
    case spring = 0, summer, autumn, winter, christmas
    // 中国传统节日与国庆（按日历自动切换）
    case springFestival, lantern, qingming, dragonBoat, qixi, midAutumn, national, doubleNinth, dongzhi, laba
    case xiazhi

    /// 面板与菜单里可选的十二个主题（按一年里的先后）。春 / 夏 / 秋 / 冬只作为节日的画面底子保留在内部
    static let selectable: [Season] = [.springFestival, .lantern, .qingming, .dragonBoat, .xiazhi, .qixi,
                                       .midAutumn, .national, .doubleNinth, .dongzhi, .christmas, .laba]

    var base: Look {
        switch self {
        case .spring, .qingming: return .spring
        case .summer, .dragonBoat, .qixi, .xiazhi: return .summer
        case .autumn, .midAutumn, .national, .doubleNinth: return .autumn
        case .winter, .springFestival, .lantern, .dongzhi, .laba: return .winter
        case .christmas: return .christmas
        }
    }
    var isFestival: Bool { rawValue >= 5 }
    /// 是否下雪、积雪（冬季底子的节日里，元宵不下雪）
    /// 肚兜 / 围兜上绣的字：夏季底子与秋季底子的角色各节日不同
    var bibChar: String {
        switch self {
        case .dragonBoat: return "安"
        case .qixi: return "巧"
        case .midAutumn: return "圆"
        case .national: return "庆"
        case .doubleNinth: return "寿"
        default: return base == .autumn ? "圆" : "夏"
        }
    }
    var isSnowy: Bool { (base == .winter || base == .christmas) && !theme.noSnow }
    var isSelectable: Bool { Season.selectable.contains(self) }

    private static let key = "season"
    private static let autoKey = "seasonAuto"

    /// 当前主题（切换请走 AppDelegate.applySeason，以便场景 / 面板 / 音乐一起换装）
    static var current: Season = {
        let ud = UserDefaults.standard
        if ud.object(forKey: key) != nil, !ud.bool(forKey: autoKey), let s = Season(rawValue: ud.integer(forKey: key)), s.isSelectable { return s }
        return automatic()
    }()

    /// 跟随节气自动换季（从没选过主题时默认开启）
    static var followsCalendar: Bool = {
        let ud = UserDefaults.standard
        // 旧版存的是春 / 夏 / 秋 / 冬（已不再单独提供）：改为跟随日历
        if let raw = ud.object(forKey: key) as? Int, let s = Season(rawValue: raw), !s.isSelectable { return true }
        if ud.object(forKey: autoKey) != nil { return ud.bool(forKey: autoKey) }
        return ud.object(forKey: key) == nil
    }() {
        didSet { if Cfg.persistenceEnabled { UserDefaults.standard.set(followsCalendar, forKey: autoKey) } }
    }

    static func persist() { if Cfg.persistenceEnabled { UserDefaults.standard.set(current.rawValue, forKey: key) } }

    /// 按日历选主题：节日当期用节日主题；两个节日之间沿用上一个节日，一年由十二个节日轮转
    static func automatic(for date: Date = Date()) -> Season {
        let c = Calendar(identifier: .gregorian), day = c.startOfDay(for: date)
        if let hit = autoCache, hit.day == day { return hit.s }
        var s = Season.springFestival
        for back in 0..<240 {
            guard let d = c.date(byAdding: .day, value: -back, to: day) else { break }
            if let f = Almanac.festival(on: d) { s = f; break }
        }
        autoCache = (day, s)
        return s
    }
    nonisolated(unsafe) private static var autoCache: (day: Date, s: Season)?

    var theme: SeasonTheme { SeasonTheme.all[rawValue] }
    var isChristmas: Bool { self == .christmas }
}

struct SeasonWords {
    var fall: String          // 飘落物：桃花 / 雪
    var pile: String          // 堆积：积花 / 积雪
    var raining: String       // 正在……
    var ball: String          // 花球 / 雪球
    var figure: String        // 花娃 / 雪人
    var figureIcon: String
    var burst: String
    var burstIcon: String
    var sweeper: String       // 扫花车 / 铲雪车
    var sweeping: String      // 扫花 / 铲雪
    var garland: String
    var tree: String
    var treeIcon: String
    var grand: String         // 隆重登场的飞行彩蛋
    var grandIcon: String
    var small: String
    var smallIcon: String
    var buddies: String
    var levels: [String]      // 强度五档
    var sizes: [String]       // 大小五档
    var depth: (String, String)
    var saver: String
}

struct SeasonTheme {
    var name: String
    var short: String
    var icon: String
    var symbol: String        // 菜单栏 SF Symbol
    var words: SeasonWords
    // 手感：同样的强度滑块，花瓣比雪少而慢
    var density: CGFloat
    var fallScale: CGFloat
    var swayScale: CGFloat
    // 堆积物
    var pileBody: NSColor
    var pileShade: NSColor
    var pileRim: NSColor
    var glint: NSColor
    // 面板
    var panel: [NSColor]      // 渐变三色
    var card: NSColor
    var hero: NSColor
    var accent: NSColor       // 标题色
    var glow: NSColor
    // 顶部挂饰 4 款配色
    var garlandNames: [String]
    var garlandPalettes: [[NSColor]]
    var wire: NSColor
    // 清扫车 4 款涂装：主色 / 饰条 / 点缀
    var plowNames: [String]
    var plowColors: [(NSColor, NSColor, NSColor)]
    // 伙伴六位
    var buddyIcons: [String]
    var buddyNames: [String]
    var prizes: [String]      // 礼物里蹦出来的小物件
    var sky: NSColor
    var noSnow = false        // 冬季底子但不下雪：飘落物全换成节日小物，积雪换成彩纸
}

extension SeasonTheme {
    static let all: [SeasonTheme] = [spring, summer, autumn, winter, christmas,
                                     springFestival, lantern, qingming, dragonBoat, qixi, midAutumn, national, doubleNinth, dongzhi, laba, xiazhi]

    private static func fest(_ b: SeasonTheme, _ edit: (inout SeasonTheme) -> Void) -> SeasonTheme { var t = b; edit(&t); return t }
    private static func look(_ t: inout SeasonTheme, panel p: [NSColor], card: NSColor, hero: NSColor, accent: NSColor, glow: NSColor, sky: NSColor) {
        t.panel = p.enumerated().map { $1.a([0.97, 0.97, 0.98][$0]) }; t.card = card; t.hero = hero; t.accent = accent; t.glow = glow; t.sky = sky
    }

    static let springFestival = fest(winter) { t in
        t.name = "春节 · 爆竹迎新"; t.short = "春节"; t.icon = "🧨"; t.symbol = "fireworks"
        t.words.raining = "瑞雪迎新"; t.words.buddies = "拜年伙伴团"; t.words.garland = "顶部灯笼"; t.words.burst = "爆竹声声"; t.words.burstIcon = "🧨"
        look(&t, panel: [C(0.60, 0.07, 0.08), C(0.44, 0.05, 0.07), C(0.28, 0.04, 0.06)], card: C(0.58, 0.10, 0.10, 0.74), hero: C(0.80, 0.12, 0.12, 0.88),
             accent: C(1, 0.86, 0.40), glow: C(1, 0.62, 0.20, 0.28), sky: C(0.30, 0.06, 0.10))
        t.garlandNames = ["大红", "金鱼", "福字", "鎏金"]
        t.garlandPalettes = [[C(0.95, 0.14, 0.12), C(1, 0.30, 0.18)], [C(1, 0.52, 0.16), C(1, 0.78, 0.28), C(0.95, 0.16, 0.14)],
                             [C(0.92, 0.12, 0.12), C(1, 0.76, 0.26)], [C(1, 0.80, 0.30), C(1, 0.92, 0.60), C(0.95, 0.20, 0.14)]]
        t.plowNames = ["中国红", "鎏金", "年画绿", "福橘"]
        t.plowColors = [(C(0.86, 0.12, 0.12), C(0.99, 0.82, 0.32), C(0.50, 0.04, 0.06)), (C(0.97, 0.76, 0.22), C(1, 0.94, 0.70), C(0.82, 0.14, 0.12)),
                        (C(0.20, 0.56, 0.40), C(0.99, 0.86, 0.40), C(0.86, 0.16, 0.16)), (C(0.98, 0.56, 0.14), C(1, 0.90, 0.60), C(0.40, 0.58, 0.20))]
        t.prizes = ["🧧", "🧨", "🍊", "🏮"]
    }
    static let lantern = fest(winter) { t in
        t.name = "元宵 · 花灯如昼"; t.short = "元宵"; t.icon = "🏮"; t.symbol = "sparkles"
        t.noSnow = true; t.density = 0.42; t.fallScale = 0.55; t.swayScale = 1.6
        t.words.fall = "灯火"; t.words.pile = "彩纸"; t.words.ball = "彩球"; t.words.figure = "灯娃"; t.words.burst = "火树银花"; t.words.burstIcon = "🎇"
        t.words.levels = ["零星", "疏灯", "花灯", "灯海", "满城"]; t.words.sizes = ["星火", "小巧", "适中", "丰满", "大灯"]; t.words.depth = ("薄薄一层", "满地彩纸")
        t.words.sweeper = "清扫车"; t.words.sweeping = "清扫"
        t.pileBody = C(0.96, 0.36, 0.30, 0.95); t.pileShade = C(0.62, 0.10, 0.16, 0.85); t.pileRim = C(1, 0.82, 0.36, 0.5); t.glint = C(1, 0.84, 0.36)
        t.words.raining = "花市灯如昼"; t.words.buddies = "闹元宵伙伴团"; t.words.garland = "顶部花灯"; t.words.grand = "舞龙闹元宵"
        look(&t, panel: [C(0.38, 0.08, 0.26), C(0.25, 0.06, 0.21), C(0.14, 0.04, 0.16)], card: C(0.42, 0.10, 0.28, 0.74), hero: C(0.62, 0.12, 0.32, 0.86),
             accent: C(1, 0.82, 0.48), glow: C(1, 0.50, 0.40, 0.26), sky: C(0.16, 0.06, 0.24))
        t.garlandNames = ["走马灯", "莲花灯", "兔子灯", "琉璃灯"]
        t.garlandPalettes = [[C(0.95, 0.20, 0.16), C(1, 0.70, 0.22), C(0.30, 0.70, 0.50)], [C(1, 0.52, 0.70), C(1, 0.80, 0.86), C(1, 0.90, 0.56)],
                             [C(1, 0.96, 0.92), C(1, 0.62, 0.70), C(0.95, 0.24, 0.20)], [C(0.50, 0.80, 1), C(0.86, 0.60, 1), C(1, 0.80, 0.40)]]
        t.prizes = ["🏮", "🍡", "🧧", "🎆"]
    }
    static let laba = fest(winter) { t in
        t.name = "腊八 · 粥香梅开"; t.short = "腊八"; t.icon = "🥣"; t.symbol = "cup.and.saucer.fill"
        t.words.raining = "腊梅映雪"; t.words.buddies = "腊八伙伴团"; t.words.grand = "雁北乡"; t.words.grandIcon = "🪿"
        look(&t, panel: [C(0.42, 0.17, 0.10), C(0.29, 0.12, 0.09), C(0.18, 0.08, 0.08)], card: C(0.44, 0.19, 0.12, 0.74), hero: C(0.60, 0.24, 0.14, 0.86),
             accent: C(1, 0.86, 0.56), glow: C(1, 0.62, 0.36, 0.24), sky: C(0.18, 0.10, 0.18))
        t.garlandNames = ["腊梅黄", "枣红", "米白", "柿橙"]
        t.garlandPalettes = [[C(1, 0.84, 0.30), C(1, 0.92, 0.58)], [C(0.74, 0.12, 0.14), C(0.92, 0.30, 0.22)], [C(1, 0.97, 0.88), C(1, 0.88, 0.70)], [C(1, 0.56, 0.16), C(1, 0.74, 0.30)]]
        t.prizes = ["🥣", "🌰", "🧄", "🍊"]
    }
    static let dongzhi = fest(winter) { t in
        t.name = "冬至 · 一阳初生"; t.short = "冬至"; t.icon = "🥟"; t.symbol = "moon.stars.fill"
        t.words.raining = "数九寒天"; t.words.buddies = "冬至伙伴团"; t.words.grand = "松鹤迎阳"; t.words.grandIcon = "🕊️"
        look(&t, panel: [C(0.10, 0.17, 0.33), C(0.07, 0.12, 0.25), C(0.05, 0.08, 0.17)], card: C(0.13, 0.20, 0.35, 0.78), hero: C(0.18, 0.27, 0.45, 0.86),
             accent: C(1, 0.88, 0.60), glow: C(0.50, 0.70, 1, 0.22), sky: C(0.06, 0.10, 0.26))
        t.garlandNames = ["暖橘", "冰灯", "九九梅", "青瓷"]
        t.garlandPalettes = [[C(1, 0.62, 0.24), C(1, 0.80, 0.42)], [C(0.62, 0.88, 1), C(0.86, 0.96, 1)], [C(0.93, 0.24, 0.32), C(1, 0.94, 0.94)], [C(0.40, 0.74, 0.76), C(0.80, 0.94, 0.90)]]
        t.prizes = ["🥟", "🍡", "🧣", "🔥"]
    }
    static let qingming = fest(spring) { t in
        t.name = "清明 · 杏雨踏青"; t.short = "清明"; t.icon = "🌿"; t.symbol = "cloud.drizzle.fill"
        t.words.raining = "杏花微雨"; t.words.buddies = "踏青伙伴团"; t.words.grand = "纸鸢凌云"; t.words.grandIcon = "🪁"; t.words.garland = "顶部柳灯"
        look(&t, panel: [C(0.16, 0.31, 0.27), C(0.11, 0.23, 0.21), C(0.08, 0.15, 0.15)], card: C(0.18, 0.33, 0.29, 0.74), hero: C(0.24, 0.43, 0.35, 0.86),
             accent: C(0.88, 0.98, 0.80), glow: C(0.56, 0.90, 0.66, 0.22), sky: C(0.56, 0.70, 0.66))
        t.garlandNames = ["新柳", "杏白", "青团", "烟雨"]
        t.garlandPalettes = [[C(0.62, 0.84, 0.42), C(0.86, 0.96, 0.62)], [C(1, 0.94, 0.94), C(1, 0.80, 0.84)], [C(0.36, 0.62, 0.34), C(0.62, 0.80, 0.46)], [C(0.70, 0.82, 0.86), C(0.90, 0.95, 0.96)]]
        t.prizes = ["🌿", "🪁", "🍵", "🌼"]
    }
    static let dragonBoat = fest(summer) { t in
        t.name = "端午 · 龙舟竞渡"; t.short = "端午"; t.icon = "🐉"; t.symbol = "sailboat.fill"
        t.words.raining = "艾香满庭"; t.words.buddies = "端午伙伴团"; t.words.grand = "龙舟竞渡"
        look(&t, panel: [C(0.06, 0.31, 0.21), C(0.04, 0.23, 0.17), C(0.03, 0.15, 0.12)], card: C(0.08, 0.34, 0.23, 0.74), hero: C(0.10, 0.46, 0.31, 0.86),
             accent: C(1, 0.86, 0.50), glow: C(0.40, 0.95, 0.60, 0.22), sky: C(0.16, 0.48, 0.44))
        t.garlandNames = ["五彩绳", "香囊", "艾青", "朱砂"]
        t.garlandPalettes = [[C(0.95, 0.24, 0.20), C(1, 0.82, 0.26), C(0.24, 0.70, 0.40), C(0.36, 0.56, 0.96), C(1, 1, 1)],
                             [C(0.90, 0.20, 0.30), C(1, 0.72, 0.30)], [C(0.42, 0.70, 0.36), C(0.70, 0.86, 0.50)], [C(0.86, 0.18, 0.14), C(1, 0.46, 0.30)]]
        t.prizes = ["🎋", "🧧", "🍃", "🥚"]
    }
    static let xiazhi = fest(summer) { t in
        t.name = "夏至 · 荷风蝉鸣"; t.short = "夏至"; t.icon = "🍉"; t.symbol = "sun.max.fill"
        t.words.grand = "金凤迎夏"; t.words.grandIcon = "🪽"
        t.words.raining = "荷风送爽"; t.words.buddies = "消夏伙伴团"; t.words.grand = "火凤迎夏"; t.words.grandIcon = "🔥"
    }
    static let qixi = fest(summer) { t in
        t.name = "七夕 · 鹊桥星河"; t.short = "七夕"; t.icon = "🌌"; t.symbol = "star.fill"
        t.words.raining = "星河流萤"; t.words.buddies = "七夕伙伴团"; t.words.grand = "鹊桥相会"; t.words.grandIcon = "🌉"; t.words.small = "喜鹊"; t.words.smallIcon = "🐦‍⬛"; t.words.garland = "顶部星灯"
        look(&t, panel: [C(0.21, 0.12, 0.37), C(0.13, 0.08, 0.27), C(0.08, 0.05, 0.19)], card: C(0.24, 0.15, 0.40, 0.78), hero: C(0.35, 0.20, 0.53, 0.86),
             accent: C(1, 0.82, 0.92), glow: C(0.80, 0.50, 1, 0.26), sky: C(0.12, 0.10, 0.32))
        t.garlandNames = ["星辉", "胭脂", "银河", "萤光"]
        t.garlandPalettes = [[C(1, 0.92, 0.60), C(1, 1, 0.90)], [C(1, 0.46, 0.62), C(1, 0.76, 0.84)], [C(0.62, 0.74, 1), C(0.86, 0.80, 1), C(1, 1, 1)], [C(0.80, 1, 0.50), C(1, 0.96, 0.56)]]
        t.prizes = ["💫", "🎀", "🧵", "🌸"]
    }
    static let midAutumn = fest(autumn) { t in
        t.name = "中秋 · 月满桂香"; t.short = "中秋"; t.icon = "🥮"; t.symbol = "moon.fill"
        t.words.raining = "桂子飘香"; t.words.buddies = "赏月伙伴团"
        look(&t, panel: [C(0.12, 0.14, 0.33), C(0.08, 0.10, 0.24), C(0.06, 0.07, 0.17)], card: C(0.15, 0.18, 0.37, 0.78), hero: C(0.22, 0.25, 0.47, 0.86),
             accent: C(1, 0.86, 0.46), glow: C(1, 0.80, 0.40, 0.24), sky: C(0.10, 0.12, 0.34))
        t.garlandNames = ["宫灯", "兔子灯", "桂黄", "月白"]
        t.garlandPalettes = [[C(0.95, 0.24, 0.16), C(1, 0.72, 0.26)], [C(1, 0.97, 0.94), C(1, 0.66, 0.72)], [C(1, 0.82, 0.30), C(1, 0.92, 0.60)], [C(1, 0.97, 0.86), C(0.86, 0.90, 1)]]
        t.prizes = ["🥮", "🐇", "🍵", "🏮"]
    }
    static let national = fest(autumn) { t in
        t.name = "国庆 · 盛世华诞"; t.short = "国庆"; t.icon = "🎆"; t.symbol = "flag.fill"
        t.words.raining = "金秋华彩"; t.words.buddies = "国庆伙伴团"; t.words.grand = "白鸽华彩"; t.words.grandIcon = "🕊️"; t.words.garland = "顶部红灯"
        look(&t, panel: [C(0.62, 0.08, 0.10), C(0.46, 0.06, 0.08), C(0.30, 0.04, 0.06)], card: C(0.60, 0.11, 0.12, 0.74), hero: C(0.82, 0.14, 0.14, 0.88),
             accent: C(1, 0.86, 0.30), glow: C(1, 0.70, 0.20, 0.28), sky: C(0.34, 0.08, 0.10))
        t.garlandNames = ["中国红", "金星", "丰收", "彩旗"]
        t.garlandPalettes = [[C(0.92, 0.10, 0.10), C(1, 0.26, 0.18)], [C(1, 0.84, 0.20), C(1, 0.94, 0.56)], [C(1, 0.66, 0.16), C(0.95, 0.20, 0.14), C(1, 0.86, 0.30)],
                             [C(0.95, 0.18, 0.16), C(1, 0.82, 0.24), C(0.28, 0.66, 0.96), C(0.40, 0.80, 0.42)]]
        t.plowNames = ["中国红", "鎏金", "丰收橙", "松石绿"]
        t.plowColors = [(C(0.86, 0.12, 0.12), C(0.99, 0.84, 0.30), C(0.50, 0.04, 0.06))] + Array(autumn.plowColors.dropFirst())
        t.prizes = ["🎆", "🏮", "🎈", "🌾"]
    }
    static let doubleNinth = fest(autumn) { t in
        t.name = "重阳 · 登高赏菊"; t.short = "重阳"; t.icon = "🌼"; t.symbol = "mountain.2.fill"
        t.words.raining = "菊黄茱萸红"; t.words.buddies = "登高伙伴团"; t.words.grand = "仙鹤祝寿"; t.words.grandIcon = "🦢"
        look(&t, panel: [C(0.35, 0.25, 0.10), C(0.24, 0.17, 0.08), C(0.15, 0.10, 0.07)], card: C(0.37, 0.27, 0.12, 0.74), hero: C(0.52, 0.36, 0.14, 0.86),
             accent: C(1, 0.88, 0.40), glow: C(1, 0.80, 0.30, 0.24), sky: C(0.30, 0.24, 0.20))
        t.garlandNames = ["菊黄", "茱萸", "秋香", "霜白"]
        t.garlandPalettes = [[C(1, 0.84, 0.26), C(1, 0.94, 0.56)], [C(0.86, 0.14, 0.14), C(1, 0.40, 0.30)], [C(0.86, 0.66, 0.30), C(0.98, 0.82, 0.46)], [C(0.96, 0.96, 0.92), C(0.84, 0.86, 0.80)]]
        t.prizes = ["🌼", "🍶", "🍂", "⛰️"]
    }

    static let spring = SeasonTheme(
        name: "春 · 桃花燕子", short: "春", icon: "🌸", symbol: "camera.macro",
        words: SeasonWords(fall: "落花", pile: "积花", raining: "桃花正飘", ball: "花球", figure: "花娃", figureIcon: "🌷",
                           burst: "花雨纷飞", burstIcon: "🌸", sweeper: "扫花车", sweeping: "扫花",
                           garland: "顶部花灯", tree: "桃花树", treeIcon: "🌸",
                           grand: "金凤献瑞", grandIcon: "🪽", small: "紫燕", smallIcon: "🐦",
                           buddies: "踏青伙伴团", levels: ["点点", "疏花", "纷飞", "繁花", "花雨"],
                           sizes: ["碎瓣", "轻盈", "适中", "丰润", "大朵"], depth: ("薄薄一层", "落英满地"), saver: "春山屏保"),
        density: 0.62, fallScale: 0.62, swayScale: 2.1,
        pileBody: C(0.98, 0.77, 0.83, 0.96), pileShade: C(0.80, 0.42, 0.56, 0.75), pileRim: C(1.0, 0.80, 0.86, 0.22),
        glint: C(1.0, 0.66, 0.78),
        panel: [C(0.40, 0.17, 0.30, 0.97), C(0.27, 0.12, 0.23, 0.97), C(0.18, 0.09, 0.17, 0.98)],
        card: C(0.42, 0.20, 0.32, 0.72), hero: C(0.55, 0.22, 0.36, 0.85), accent: C(1.0, 0.80, 0.84), glow: C(1.0, 0.50, 0.66, 0.26),
        garlandNames: ["桃粉", "海棠", "新柳", "紫藤"],
        garlandPalettes: [[C(1.0, 0.60, 0.72), C(1.0, 0.80, 0.86), C(0.98, 0.45, 0.60)],
                          [C(0.94, 0.26, 0.38), C(1.0, 0.58, 0.60), C(1.0, 0.84, 0.50)],
                          [C(0.62, 0.84, 0.42), C(1.0, 0.94, 0.62), C(1.0, 0.72, 0.80)],
                          [C(0.72, 0.54, 0.96), C(0.88, 0.76, 1.0), C(0.56, 0.44, 0.88)]],
        wire: C(0.42, 0.27, 0.18, 0.95),
        plowNames: ["桃夭粉", "新柳绿", "迎春黄", "黛瓦青"],
        plowColors: [(C(0.96, 0.54, 0.66), C(1.0, 0.90, 0.92), C(0.78, 0.22, 0.40)),
                     (C(0.50, 0.74, 0.38), C(0.94, 0.97, 0.80), C(0.28, 0.48, 0.22)),
                     (C(0.99, 0.80, 0.26), C(1.0, 0.95, 0.74), C(0.86, 0.50, 0.12)),
                     (C(0.36, 0.50, 0.62), C(0.90, 0.94, 0.95), C(0.95, 0.62, 0.70))],
        buddyIcons: ["🐰", "🐥", "🐱", "🐼", "🐑", "🧚"], buddyNames: ["花冠兔", "小黄鸡", "三花猫", "熊猫", "小绵羊", "桃花仙子"],
        prizes: ["🌷", "🦋", "🪁", "🍡"], sky: C(0.98, 0.66, 0.76))

    static let summer = SeasonTheme(
        name: "夏 · 荷塘萤火", short: "夏", icon: "🪷", symbol: "sun.max.fill",
        words: SeasonWords(fall: "荷瓣", pile: "浮萍", raining: "萤火点点", ball: "西瓜", figure: "瓜娃", figureIcon: "🍉",
                           burst: "太阳雨", burstIcon: "🌦️", sweeper: "捞萍车", sweeping: "捞萍",
                           garland: "顶部荷灯", tree: "荷花丛", treeIcon: "🪷",
                           grand: "飞天龙舟", grandIcon: "🐲", small: "仙鹤", smallIcon: "🕊️",
                           buddies: "荷塘伙伴团", levels: ["静夜", "疏萤", "流萤", "荷风", "满塘"],
                           sizes: ["细小", "轻盈", "适中", "丰润", "大瓣"], depth: ("点点浮萍", "碧叶连天"), saver: "荷塘屏保"),
        density: 0.46, fallScale: 0.52, swayScale: 2.0,
        pileBody: C(0.55, 0.78, 0.44, 0.95), pileShade: C(0.16, 0.42, 0.34, 0.80), pileRim: C(0.80, 1.0, 0.56, 0.20),
        glint: C(0.86, 1.0, 0.50),
        panel: [C(0.07, 0.30, 0.30, 0.97), C(0.05, 0.21, 0.23, 0.97), C(0.04, 0.14, 0.18, 0.98)],
        card: C(0.09, 0.32, 0.31, 0.74), hero: C(0.10, 0.42, 0.38, 0.85), accent: C(0.80, 0.98, 0.70), glow: C(0.40, 0.95, 0.66, 0.22),
        garlandNames: ["粉荷", "碧莲", "萤火", "晚霞"],
        garlandPalettes: [[C(1.0, 0.56, 0.72), C(1.0, 0.78, 0.86), C(1.0, 0.92, 0.80)],
                          [C(0.36, 0.84, 0.62), C(0.72, 0.96, 0.66), C(0.86, 1.0, 0.90)],
                          [C(0.86, 1.0, 0.42), C(1.0, 0.94, 0.46), C(0.66, 0.96, 0.50)],
                          [C(1.0, 0.56, 0.36), C(1.0, 0.76, 0.42), C(0.86, 0.46, 0.86)]],
        wire: C(0.16, 0.42, 0.26, 0.95),
        plowNames: ["西瓜绿", "荷花粉", "柠檬黄", "冰沙蓝"],
        plowColors: [(C(0.26, 0.64, 0.36), C(0.96, 0.98, 0.90), C(0.92, 0.26, 0.32)),
                     (C(0.97, 0.58, 0.72), C(1.0, 0.92, 0.94), C(0.30, 0.62, 0.42)),
                     (C(0.98, 0.86, 0.28), C(1.0, 0.98, 0.82), C(0.44, 0.72, 0.28)),
                     (C(0.36, 0.76, 0.92), C(0.92, 0.99, 1.0), C(0.98, 0.50, 0.50))],
        buddyIcons: ["🐸", "🦆", "🐢", "🐕", "🍉", "🧚‍♀️"], buddyNames: ["荷叶蛙", "小黄鸭", "小乌龟", "草帽柴犬", "西瓜娃", "莲花仙子"],
        prizes: ["🍉", "🐠", "🪭", "🍧"], sky: C(0.20, 0.56, 0.58))

    static let autumn = SeasonTheme(
        name: "秋 · 圆月桂香", short: "秋", icon: "🍁", symbol: "leaf.fill",
        words: SeasonWords(fall: "落叶", pile: "积叶", raining: "秋叶正落", ball: "叶球", figure: "稻草人", figureIcon: "🎃",
                           burst: "秋风扫叶", burstIcon: "🍂", sweeper: "扫叶车", sweeping: "扫叶",
                           garland: "顶部花灯", tree: "枫桂树", treeIcon: "🍁",
                           grand: "嫦娥奔月", grandIcon: "🌕", small: "大雁", smallIcon: "🪿",
                           buddies: "赏月伙伴团", levels: ["一叶", "疏落", "纷飞", "萧萧", "漫天"],
                           sizes: ["桂花", "轻盈", "适中", "舒展", "大叶"], depth: ("几片", "满地金黄"), saver: "秋月屏保"),
        density: 0.52, fallScale: 0.70, swayScale: 2.2,
        pileBody: C(0.90, 0.58, 0.22, 0.96), pileShade: C(0.52, 0.24, 0.10, 0.82), pileRim: C(1.0, 0.76, 0.34, 0.22),
        glint: C(1.0, 0.80, 0.36),
        panel: [C(0.36, 0.18, 0.12, 0.97), C(0.24, 0.12, 0.11, 0.97), C(0.15, 0.08, 0.10, 0.98)],
        card: C(0.38, 0.21, 0.14, 0.74), hero: C(0.54, 0.27, 0.13, 0.85), accent: C(1.0, 0.82, 0.42), glow: C(1.0, 0.66, 0.24, 0.24),
        garlandNames: ["宫灯", "桂黄", "枫红", "月白"],
        garlandPalettes: [[C(0.95, 0.28, 0.18), C(1.0, 0.72, 0.26)],
                          [C(1.0, 0.80, 0.30), C(1.0, 0.64, 0.22), C(1.0, 0.90, 0.60)],
                          [C(0.90, 0.26, 0.14), C(0.98, 0.46, 0.18), C(0.78, 0.18, 0.20)],
                          [C(1.0, 0.96, 0.82), C(0.84, 0.88, 1.0), C(1.0, 0.86, 0.58)]],
        wire: C(0.36, 0.20, 0.12, 0.95),
        plowNames: ["丰收橙", "枫叶红", "桂花金", "松石绿"],
        plowColors: [(C(0.94, 0.52, 0.16), C(1.0, 0.88, 0.58), C(0.46, 0.24, 0.10)),
                     (C(0.78, 0.22, 0.16), C(0.98, 0.78, 0.40), C(0.38, 0.12, 0.10)),
                     (C(0.95, 0.74, 0.22), C(1.0, 0.95, 0.76), C(0.66, 0.36, 0.10)),
                     (C(0.24, 0.50, 0.46), C(0.94, 0.82, 0.50), C(0.80, 0.34, 0.16))],
        buddyIcons: ["🐇", "🐿️", "🦔", "🦊", "🥮", "🧝‍♀️"], buddyNames: ["玉兔", "松鼠", "小刺猬", "小狐狸", "月饼娃", "小嫦娥"],
        prizes: ["🥮", "🍐", "🍁", "🏮"], sky: C(0.20, 0.14, 0.34))

    static let winter = SeasonTheme(
        name: "冬 · 瑞雪迎春", short: "冬", icon: "🧧", symbol: "snowflake",
        words: SeasonWords(fall: "瑞雪", pile: "积雪", raining: "瑞雪正飘", ball: "雪球", figure: "福雪人", figureIcon: "⛄",
                           burst: "瑞雪兆丰年", burstIcon: "🌨️", sweeper: "铲雪车", sweeping: "铲雪",
                           garland: "顶部灯笼", tree: "红梅树", treeIcon: "🏮",
                           grand: "金龙贺岁", grandIcon: "🐉", small: "喜鹊", smallIcon: "🐦‍⬛",
                           buddies: "年味伙伴团", levels: ["微雪", "小雪", "中雪", "大雪", "暴雪"],
                           sizes: ["细雪", "轻盈", "适中", "蓬松", "鹅毛"], depth: ("薄霜", "深雪"), saver: "雪夜屏保"),
        density: 1.0, fallScale: 1.0, swayScale: 1.0,
        pileBody: C(0.985, 0.985, 0.995, 0.97), pileShade: C(0.52, 0.60, 0.82, 0.9), pileRim: C(1.0, 0.80, 0.62, 0.62),
        glint: C(1.0, 0.80, 0.42),
        panel: [C(0.42, 0.09, 0.12, 0.97), C(0.28, 0.07, 0.11, 0.97), C(0.16, 0.06, 0.11, 0.98)],
        card: C(0.40, 0.12, 0.15, 0.74), hero: C(0.62, 0.12, 0.14, 0.86), accent: C(1.0, 0.84, 0.44), glow: C(1.0, 0.42, 0.30, 0.24),
        garlandNames: ["大红", "鎏金", "腊梅", "冰灯"],
        garlandPalettes: [[C(0.95, 0.16, 0.14), C(1.0, 0.34, 0.20)],
                          [C(1.0, 0.76, 0.26), C(0.95, 0.22, 0.16), C(1.0, 0.88, 0.54)],
                          [C(1.0, 0.82, 0.30), C(1.0, 0.92, 0.58), C(0.92, 0.36, 0.42)],
                          [C(0.62, 0.88, 1.0), C(0.86, 0.96, 1.0), C(0.46, 0.72, 1.0)]],
        wire: C(0.46, 0.12, 0.10, 0.95),
        plowNames: ["中国红", "鎏金", "青花瓷", "黛墨"],
        plowColors: [(C(0.84, 0.14, 0.14), C(0.98, 0.80, 0.30), C(0.50, 0.06, 0.08)),
                     (C(0.96, 0.74, 0.22), C(1.0, 0.94, 0.70), C(0.80, 0.16, 0.14)),
                     (C(0.95, 0.97, 1.0), C(0.16, 0.34, 0.72), C(0.24, 0.46, 0.84)),
                     (C(0.24, 0.26, 0.32), C(0.94, 0.78, 0.36), C(0.82, 0.18, 0.16))],
        buddyIcons: ["🦁", "🐯", "🐼", "🥟", "🐲", "👶"], buddyNames: ["小醒狮", "虎头虎脑", "围巾熊猫", "饺子娃", "小龙人", "年画福娃"],
        prizes: ["🧧", "🧨", "🥟", "🍊"], sky: C(0.10, 0.12, 0.30))

    static let christmas = SeasonTheme(
        name: "圣诞 · 暖夜雪橇", short: "圣诞", icon: "🎄", symbol: "snowflake",
        words: SeasonWords(fall: "雪花", pile: "积雪", raining: "正在飘雪", ball: "雪球", figure: "雪人", figureIcon: "⛄",
                           burst: "暴雪爆发", burstIcon: "🌨️", sweeper: "铲雪车", sweeping: "铲雪",
                           garland: "顶部彩灯", tree: "圣诞树", treeIcon: "🎄",
                           grand: "圣诞老人驾临", grandIcon: "🎅", small: "驯鹿", smallIcon: "🦌",
                           buddies: "圣诞伙伴团", levels: ["微雪", "小雪", "中雪", "大雪", "暴雪"],
                           sizes: ["细雪", "轻盈", "适中", "蓬松", "鹅毛"], depth: ("薄霜", "深雪"), saver: "圣诞屏保"),
        density: 1.0, fallScale: 1.0, swayScale: 1.0,
        pileBody: C(1.0, 0.985, 0.955, 0.97), pileShade: C(0.52, 0.62, 0.86, 0.9), pileRim: C(1.0, 0.86, 0.52, 0.72),
        glint: C(1.0, 0.80, 0.42),
        panel: [C(0.12, 0.15, 0.32, 0.97), C(0.08, 0.11, 0.24, 0.97), C(0.06, 0.08, 0.19, 0.98)],
        card: C(0.13, 0.17, 0.33, 0.82), hero: C(0.16, 0.20, 0.38, 0.88), accent: C(1.0, 0.84, 0.36), glow: C(0.42, 0.26, 0.78, 0.22),
        garlandNames: ["经典", "暖光", "冰晶", "糖果"],
        garlandPalettes: [[C(1.0, 0.24, 0.22), C(1.0, 0.78, 0.28), C(0.24, 0.84, 0.40), C(1.0, 0.90, 0.68)],
                          [C(1.0, 0.86, 0.56), C(1.0, 0.72, 0.30), C(1.0, 0.93, 0.78)],
                          [C(0.62, 0.88, 1.0), C(0.34, 0.70, 1.0), C(0.94, 0.98, 1.0)],
                          [C(1.0, 0.30, 0.52), C(0.32, 0.92, 0.72), C(1.0, 0.70, 0.85), C(0.98, 0.96, 1.0)]],
        wire: C(0.09, 0.24, 0.14, 0.92),
        plowNames: ["经典黄", "圣诞红", "姜饼糖", "冰晶雪"],
        plowColors: [(C(0.98, 0.76, 0.14), .black, C(0.16, 0.18, 0.22)), (C(0.86, 0.16, 0.20), .white, C(0.14, 0.54, 0.30)),
                     (C(0.74, 0.44, 0.22), .white, C(0.90, 0.22, 0.28)), (C(0.32, 0.72, 0.96), .white, C(0.20, 0.48, 0.80))],
        buddyIcons: ["🐶", "🐧", "🦌", "🧁", "🐻‍❄️", "🧝"], buddyNames: ["小狗", "企鹅", "麋鹿", "姜饼人", "北极熊", "小精灵"],
        prizes: [], sky: C(0.05, 0.10, 0.28))
}

// MARK: - 节气与传统节日（本地推算，不联网）

enum Almanac {
    private static let terms: [(String, Int, Double)] = [   // 名称, 月, 21 世纪寿星公式常数 C
        ("小寒", 1, 5.4055), ("大寒", 1, 20.12), ("立春", 2, 3.87), ("雨水", 2, 18.73), ("惊蛰", 3, 5.63), ("春分", 3, 20.646),
        ("清明", 4, 4.81), ("谷雨", 4, 20.1), ("立夏", 5, 5.52), ("小满", 5, 21.04), ("芒种", 6, 5.678), ("夏至", 6, 21.37),
        ("小暑", 7, 7.108), ("大暑", 7, 22.83), ("立秋", 8, 7.5), ("处暑", 8, 23.13), ("白露", 9, 7.646), ("秋分", 9, 23.042),
        ("寒露", 10, 8.318), ("霜降", 10, 23.438), ("立冬", 11, 7.438), ("小雪", 11, 22.36), ("大雪", 12, 7.18), ("冬至", 12, 21.94),
    ]

    private static var greg: Calendar = {
        var c = Calendar(identifier: .gregorian); c.timeZone = .current; return c
    }()

    static func termDates(year: Int) -> [(name: String, date: Date)] {
        let y = Double(year % 100)
        return terms.compactMap { name, month, c in
            // 小寒、大寒、立春、雨水落在闰日之前，闰年数按上一年算
            let leaps = month <= 2 ? floor((y - 1) / 4) : floor(y / 4)
            let day = Int(floor(y * 0.2422 + c) - leaps)
            return greg.date(from: DateComponents(year: year, month: month, day: day)).map { (name, $0) }
        }
    }

    /// 当前所处节气，以及距下一个节气的天数
    static func currentTerm(_ now: Date = Date()) -> (name: String, next: String, days: Int) {
        let today = greg.startOfDay(for: now)
        let y = greg.component(.year, from: now)
        let list = termDates(year: y - 1).suffix(1) + termDates(year: y) + termDates(year: y + 1).prefix(2)
        var cur = "", next = "", days = 0
        for item in list {
            if item.date <= today { cur = item.name } else {
                next = item.name
                days = greg.dateComponents([.day], from: today, to: item.date).day ?? 0
                break
            }
        }
        return (cur, next, days)
    }

    /// 「冬月初六」
    static func lunarText(_ now: Date = Date()) -> String {
        let c = Calendar(identifier: .chinese).dateComponents([.month, .day], from: now), d = c.day ?? 1, n = Array("一二三四五六七八九十")
        let m = ["正", "二", "三", "四", "五", "六", "七", "八", "九", "十", "冬", "腊"][max(0, min(11, (c.month ?? 1) - 1))]
        let day = d <= 10 ? "初\(n[d - 1])" : d < 20 ? "十\(n[d - 11])" : d == 20 ? "二十" : d < 30 ? "廿\(n[d - 21])" : "三十"
        return "\(c.isLeapMonth == true ? "闰" : "")\(m)月\(day)"
    }

    /// 农历某月某日在今天（含）之后最近一次的公历日期
    private static func nextLunar(month: Int, day: Int, from today: Date) -> Date? {
        let lunar = Calendar(identifier: .chinese)
        for offset in 0..<400 {
            guard let d = greg.date(byAdding: .day, value: offset, to: today) else { continue }
            let c = lunar.dateComponents([.month, .day], from: d)
            if c.month == month, c.day == day, c.isLeapMonth != true { return d }
        }
        return nil
    }

    /// 今天是否落在某个节日主题的时段里（农历由系统日历推算，不联网）
    static func festival(on date: Date) -> Season? {
        let day = greg.startOfDay(for: date)
        let lc = Calendar(identifier: .chinese).dateComponents([.month, .day], from: day)
        let lm = lc.isLeapMonth == true ? 0 : (lc.month ?? 0), ld = lc.day ?? 0
        let gc = greg.dateComponents([.year, .month, .day], from: day), md = (gc.month ?? 1) * 100 + (gc.day ?? 1)
        func near(_ term: String, _ before: Int, _ after: Int) -> Bool {
            guard let d = termDates(year: gc.year ?? 2026).first(where: { $0.name == term })?.date,
                  let n = greg.dateComponents([.day], from: d, to: day).day else { return false }
            return n >= -before && n <= after
        }
        if lm == 8 && (12...17).contains(ld) { return .midAutumn }          // 与国庆重叠时，中秋正日前后优先
        if (930...1007).contains(md) { return .national }
        if (lm == 12 && ld >= 23) || (lm == 1 && ld <= 12) { return .springFestival }   // 小年到正月十二
        if lm == 1 && (13...17).contains(ld) { return .lantern }
        if lm == 12 && (6...8).contains(ld) { return .laba }
        if near("冬至", 1, 0) { return .dongzhi }
        if near("清明", 2, 2) { return .qingming }
        if lm == 5 && (1...6).contains(ld) { return .dragonBoat }
        if lm == 7 && (5...8).contains(ld) { return .qixi }
        if lm == 9 && (7...10).contains(ld) { return .doubleNinth }
        if near("夏至", 1, 1) { return .xiazhi }
        if (1220...1226).contains(md), let dz = termDates(year: gc.year ?? 2026).first(where: { $0.name == "冬至" })?.date, day > dz { return .christmas }
        return nil
    }

    /// 今天之后第一个到来的节日主题
    static func upcoming(_ now: Date = Date()) -> Season? {
        let cur = festival(on: now)
        for k in 1..<400 { if let d = greg.date(byAdding: .day, value: k, to: now), let f = festival(on: d), f != cur { return f } }
        return nil
    }

    /// 节日主题的应景诗句
    static func greeting(for s: Season) -> String {
        switch s {
        case .springFestival: return "🧨 爆竹声中一岁除"
        case .lantern: return "🏮 东风夜放花千树"
        case .qingming: return "🌧 清明时节雨纷纷"
        case .dragonBoat: return "🐉 粽叶飘香龙舟竞"
        case .qixi: return "🌌 纤云弄巧，飞星传恨"
        case .midAutumn: return "🥮 但愿人长久，千里共婵娟"
        case .national: return "🎆 山河锦绣，国泰民安"
        case .doubleNinth: return "🌼 遥知兄弟登高处"
        case .dongzhi: return "🥟 天时人事日相催，冬至阳生春又来"
        case .laba: return "🥣 腊八粥香，年味渐浓"
        case .xiazhi: return "🍉 绿树阴浓夏日长"
        case .christmas: return "🎄 平安喜乐，雪夜温暖"
        default: return ""
        }
    }

    static func nextFestival(for season: Season, now: Date = Date()) -> (icon: String, name: String, days: Int)? {
        let today = greg.startOfDay(for: now)
        let y = greg.component(.year, from: now)
        func solar(_ m: Int, _ d: Int) -> Date? {
            [y, y + 1].compactMap { greg.date(from: DateComponents(year: $0, month: m, day: d)) }.first { $0 >= today }
        }
        func term(_ n: String) -> Date? {
            (termDates(year: y) + termDates(year: y + 1)).first { $0.name == n && $0.date >= today }?.date
        }
        let spring = nextLunar(month: 1, day: 1, from: today)
        let cands: [(String, String, Date?)]
        switch season {
        case .spring: cands = [("🏮", "元宵节", nextLunar(month: 1, day: 15, from: today)), ("🌿", "清明", term("清明")), ("🧧", "春节", spring)]
        case .summer: cands = [("🐲", "端午节", nextLunar(month: 5, day: 5, from: today)), ("🌌", "七夕", nextLunar(month: 7, day: 7, from: today))]
        case .autumn: cands = [("🥮", "中秋节", nextLunar(month: 8, day: 15, from: today)), ("🌼", "重阳节", nextLunar(month: 9, day: 9, from: today))]
        case .winter: cands = [("🥣", "腊八", nextLunar(month: 12, day: 8, from: today)), ("🧧", "春节", spring)]
        case .christmas: cands = [("🎄", "圣诞节", solar(12, 25))]
        case .springFestival: cands = [("🧧", "春节", spring)]
        case .lantern: cands = [("🏮", "元宵节", nextLunar(month: 1, day: 15, from: today))]
        case .qingming: cands = [("🌿", "清明", term("清明"))]
        case .dragonBoat: cands = [("🐉", "端午节", nextLunar(month: 5, day: 5, from: today))]
        case .qixi: cands = [("🌌", "七夕", nextLunar(month: 7, day: 7, from: today))]
        case .midAutumn: cands = [("🥮", "中秋节", nextLunar(month: 8, day: 15, from: today))]
        case .national: cands = [("🎆", "国庆节", solar(10, 1))]
        case .doubleNinth: cands = [("🌼", "重阳节", nextLunar(month: 9, day: 9, from: today))]
        case .dongzhi: cands = [("🥟", "冬至", term("冬至"))]
        case .laba: cands = [("🥣", "腊八节", nextLunar(month: 12, day: 8, from: today))]
        case .xiazhi: cands = [("🍉", "夏至", term("夏至"))]
        }
        return cands.compactMap { c -> (icon: String, name: String, days: Int)? in
            guard let d = c.2, let n = greg.dateComponents([.day], from: today, to: d).day else { return nil }
            return (c.0, c.1, n)
        }.min { $0.days < $1.days }
    }
}
