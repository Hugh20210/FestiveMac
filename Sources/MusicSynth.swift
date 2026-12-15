import Foundation
import AVFoundation

// MARK: - 四季曲目合成：MacXinZhuang --render-music <输出目录>
// 全部由代码现场合成（拨弦 = Karplus-Strong，箫 = 正弦叠加，钟 = 非谐泛音，环境声 = 滤波噪声），不含任何采样。
// 曲目三类：本项目手写的原创小曲；公有领域的传统 / 古典旋律；按季节调式程序作曲的原创曲。

enum MusicSynth {
    static let sr = 44_100.0

    struct Piece {
        let file: String, title: String, key: Int, bpm: Double, score: String, flute: Double, bell: Double, low: Int
        var meter = 4          // 每小节拍数
        var lead = 0           // 主奏：0 古筝 / 1 箫 / 2 编钟 / 3 琵琶轮指 / 4 八音盒
        var credit = "原创 · 程序合成"
    }

    static let pieces: [Piece] = [
        Piece(file: "春涧", title: "春涧", key: 67, bpm: 84, score: """
            5_ 6_ 1' 6_ 5_ 3 | 5 - - 3_ 5_ | 6_ 5_ 3 2_ 3_ 1 | 2 - - - | 3_ 5_ 6 5_ 6_ 1' | 2' - 1'_ 6_ 5 | 6_ 1'_ 5 3_ 2_ 3 | 1 - - - |
            1' 2'_ 3'_ 2' 1' | 6 1'_ 2'_ 6 5 | 3_ 5_ 6_ 1'_ 5 3 | 2 - - 3_ 5_ | 6 6_ 1'_ 5_ 3_ 5 | 6 - 1'_ 2'_ 1'_ 6_ | 5 3_ 5_ 2 3 | 1 - - - |
            """, flute: 0.5, bell: 0.12, low: 0),
        Piece(file: "荷风", title: "荷风", key: 65, bpm: 62, score: """
            6, - 1_ 2_ 3 | 5 - 3 - | 2_ 3_ 1 6, - | 1 - 2 - | 3 - 5_ 6_ 5 | 3 2_ 3_ 1 - | 2 3_ 2_ 1_ 6,_ 5, | 6, - - - |
            6 - 5_ 6_ 1' | 6 5_ 3_ 5 - | 3_ 5_ 6 3 2 | 3 - - - | 5 6_ 5_ 3_ 2_ 1 | 2 - 3_ 2_ 1 | 6, 1_ 2_ 1_ 6,_ 5, | 6, - - - |
            """, flute: 0.75, bell: 0.08, low: 0),
        Piece(file: "桂月", title: "桂月", key: 62, bpm: 66, score: """
            5, - 1 2 | 3 - 2_ 3_ 5 | 6 5_ 3_ 2 - | 3 - - - | 5 6_ 1'_ 6 5 | 3 5 2 - | 1_ 2_ 3 2_ 1_ 6, | 1 - - - |
            1' - 6_ 1'_ 2' | 1' 6 5 - | 6_ 5_ 3 5 6 | 5 - - - | 3 5_ 6_ 1' 6 | 5_ 6_ 3 2 - | 3_ 2_ 1 6, 2 | 1 - - - |
            """, flute: 0.6, bell: 0.2, low: 0),
        Piece(file: "踏雪", title: "踏雪", key: 60, bpm: 116, score: """
            1'_ 1'_ 6_ 5_ 3 5 | 6_ 5_ 6_ 1'_ 5 - | 3_ 3_ 5_ 6_ 1' 6 | 5 - 3_ 5_ 6 | 2'_ 2'_ 1'_ 6_ 5 6 | 3_ 5_ 6_ 5_ 3 2 | 1_ 2_ 3_ 5_ 2 3 | 1 - 1 0 |
            5_ 5_ 5_ 6_ 1' 1' | 2'_ 1'_ 2'_ 3'_ 2' - | 3'_ 2'_ 1'_ 6_ 5 6 | 1' - - - | 6_ 6_ 5_ 3_ 5 6 | 1'_ 6_ 5_ 3_ 2 - | 3_ 5_ 3_ 2_ 1 2 | 1 - 1' 0 |
            """, flute: 0.25, bell: 0.4, low: 0),
        Piece(file: "茉莉花", title: "茉莉花", key: 65, bpm: 76, score: """
            3 3_ 5_ 6_ 1'_ 1'_ 6_ | 5 5_ 6_ 5 - | 3 3_ 5_ 6_ 1'_ 1'_ 6_ | 5 5_ 6_ 5 - | 5 5 5 3_ 5_ | 6 6 5 - | 3 2_ 3_ 5 3_ 2_ | 1 1_ 2_ 1 - |
            3_ 2_ 1_ 3_ 2. 3_ | 5 6_ 1'_ 5 - | 2 3_ 5_ 2_ 3_ 1_ 6,_ | 5, - 6, 1 | 2. 3_ 1_ 2_ 1_ 6,_ | 5, - - - |
            """, flute: 0.5, bell: 0.1, low: 0, credit: "江南民歌 · 公有领域"),
        Piece(file: "送别", title: "送别", key: 62, bpm: 66, score: """
            5 3_ 5_ 1' - | 6 1' 5 - | 5 1_ 2_ 3 2_ 1_ | 2 - - - | 5 3_ 5_ 1'. 7_ | 6 1' 5 - | 5 2_ 3_ 4. 7,_ | 1 - - - |
            6 1' 1' - | 7 6_ 7_ 1' - | 6_ 7_ 1'_ 6_ 6_ 5_ 3_ 1_ | 2 - - - | 5 3_ 5_ 1'. 7_ | 6 1' 5 - | 5 2_ 3_ 4. 7,_ | 1 - - - |
            """, flute: 0.8, bell: 0, low: 0, lead: 1, credit: "J. P. Ordway 曲 · 公有领域"),
        Piece(file: "新年好", title: "新年好", key: 65, bpm: 112, score: """
            1_ 1_ 1 5, | 3_ 3_ 3 1 | 1_ 3_ 5 5 | 4_ 3_ 2 - | 2_ 3_ 4 4 | 3_ 2_ 3 1 | 1_ 3_ 2 5, | 7,_ 2_ 1 - |
            """, flute: 0.2, bell: 0.4, low: 0, meter: 3, lead: 4, credit: "传统儿歌 · 公有领域"),
        Piece(file: "友谊地久天长", title: "友谊地久天长", key: 62, bpm: 72, score: """
            0 0 0 5, | 1. 1_ 1 3 | 2. 1_ 2 3_ 2_ | 1. 1_ 3 5 | 6 - - 6 | 5. 3_ 3 1 | 2. 1_ 2 3_ 2_ | 1. 6,_ 6, 5, | 1 - - 6 |
            5. 3_ 3 1 | 2. 1_ 2 6 | 5. 3_ 3 5 | 6 - - 1' | 5. 3_ 3 1 | 2. 1_ 2 3_ 2_ | 1. 6,_ 6, 5, | 1 - - - |
            """, flute: 0.7, bell: 0.2, low: 0, credit: "苏格兰民谣 · 公有领域"),
        Piece(file: "Joy to the World", title: "Joy to the World · 普世欢腾", key: 62, bpm: 96, score: """
            1' 7._ 6__ 5. 4_ | 3 2 1. 5_ | 6. 6_ 7. 7_ | 1' - - - | 1'_ 1'_ 7_ 6_ 5_ 5._ 4__ 3_ | 1'_ 1'_ 7_ 6_ 5_ 5._ 4__ 3_ |
            3_ 3_ 3_ 3__ 4__ 5. 4_ | 3_ 2_ 2_ 2__ 3__ 4. 3_ | 2_ 1_ 1' 6 5._ 4__ | 3 - 2 - | 1 - - - |
            """, flute: 0.3, bell: 0, low: 0, lead: 4, credit: "传统颂歌 · 公有领域"),
        Piece(file: "The First Noel", title: "The First Noel · 第一个圣诞", key: 62, bpm: 92, score: """
            0 0 3_ 2_ | 1. 2_ 3_ 4_ | 5 - 6_ 7_ | 1' 7 6 | 5 - 6_ 7_ | 1' 7 6 | 5 6 7 | 1' 5 4 | 3 - 3_ 2_ |
            1. 2_ 3_ 4_ | 5 - 6_ 7_ | 1' 7 6 | 5 - 6_ 7_ | 1' 7 6 | 5 6 7 | 1' 5 4 | 3 - 3_ 2_ |
            1. 2_ 3_ 4_ | 5 - 1'_ 7_ | 6 - 6 | 5 - - | 1' 7 6 | 5 6 7 | 1' 5 4 | 3 - - |
            """, flute: 0.4, bell: 0, low: 0, meter: 3, lead: 4, credit: "英国传统颂歌 · 公有领域"),
        Piece(file: "Good King Wenceslas", title: "Good King Wenceslas · 好国王", key: 65, bpm: 104, score: """
            1 1 1 2 | 1 1 5, - | 6, 5, 6, 7, | 1 - 1 - | 1 1 1 2 | 1 1 5, - | 6, 5, 6, 7, | 1 - 1 - |
            5 4 3 2 | 3 4 3 - | 6, 5, 6, 7, | 1 - 1 - | 5, 5, 6, 7, | 1 1 2 - | 5 4 3 2 | 1 - 4 - | 1 - - - |
            """, flute: 0.3, bell: 0.3, low: 0, lead: 4, credit: "传统颂歌 · 公有领域"),
        Piece(file: "O Christmas Tree", title: "O Christmas Tree · 圣诞树", key: 65, bpm: 84, score: """
            0 0 5, | 1. 1_ 1 | 2. 3_ 3 | 3_ 2_ 3 4 | 7, 2 1 | 0 0 5, | 1. 1_ 1 | 2. 3_ 3 | 3_ 2_ 3 4 | 7, 2 1 |
            5_ 5_ 3 6 | 5. 4_ 4 | 4_ 4_ 2 5 | 4. 3_ 3 | 0 0 5, | 1. 1_ 1 | 2. 3_ 3 | 3_ 2_ 3 4 | 7, 2 1 | 1 - - |
            """, flute: 0.5, bell: 0, low: 0, meter: 3, lead: 4, credit: "德国民谣 · 公有领域"),
        Piece(file: "小星星", title: "小星星", key: 67, bpm: 84, score: """
            1 1 5 5 | 6 6 5 - | 4 4 3 3 | 2 2 1 - | 5 5 4 4 | 3 3 2 - | 5 5 4 4 | 3 3 2 - | 1 1 5 5 | 6 6 5 - | 4 4 3 3 | 2 2 1 - |
            """, flute: 0.4, bell: 0, low: 0, lead: 4, credit: "法国民谣 · 公有领域"),
        Piece(file: "欢乐颂", title: "欢乐颂", key: 65, bpm: 100, score: """
            3 3 4 5 | 5 4 3 2 | 1 1 2 3 | 3. 2_ 2 - | 3 3 4 5 | 5 4 3 2 | 1 1 2 3 | 2. 1_ 1 - |
            2 2 3 1 | 2 3_ 4_ 3 1 | 2 3_ 4_ 3 2 | 1 2 5, - | 3 3 4 5 | 5 4 3 2 | 1 1 2 3 | 2. 1_ 1 - |
            """, flute: 0.6, bell: 0.3, low: 0, credit: "贝多芬曲 · 公有领域"),
    ]

    /// 程序作曲的原创曲：标题、季节、调式主音（1 宫 2 商 3 角 5 徵 6 羽）、速度、主奏、拍号、调
    static let composed: [(title: String, season: Int, final: Int, bpm: Double, lead: Int, meter: Int, key: Int)] = [
        ("杏花雨", 0, 5, 72, 0, 4, 67), ("纸鸢", 0, 1, 104, 3, 4, 65), ("柳岸", 0, 6, 66, 1, 4, 64), ("燕归来", 0, 2, 92, 0, 3, 67), ("采薇", 0, 3, 80, 2, 4, 62),
        ("竹影", 1, 6, 70, 1, 4, 65), ("渔歌", 1, 5, 96, 0, 4, 62), ("莲舟", 1, 1, 84, 0, 3, 65), ("晚凉", 1, 2, 62, 2, 4, 60),
        ("流萤", 1, 3, 108, 3, 4, 67), ("夏至", 1, 5, 76, 0, 4, 64), ("小满", 1, 1, 90, 1, 3, 62),
        ("秋水", 2, 6, 60, 1, 4, 62), ("雁字", 2, 2, 88, 0, 4, 64), ("霜林", 2, 3, 70, 0, 3, 60), ("重阳", 2, 5, 100, 3, 4, 65),
        ("月下", 2, 1, 58, 2, 4, 62), ("丰年", 2, 1, 120, 3, 4, 67), ("寒露", 2, 6, 68, 0, 3, 64),
        ("梅香", 3, 5, 70, 0, 4, 64), ("瑞雪", 3, 2, 96, 2, 4, 62), ("守岁", 3, 1, 116, 3, 4, 65), ("寒江", 3, 6, 58, 1, 4, 60), ("冬夜", 3, 3, 64, 2, 3, 62),
        // 节日
        ("迎春", 5, 1, 120, 3, 4, 67), ("拜年", 5, 5, 112, 0, 4, 65), ("舞狮", 5, 1, 126, 3, 4, 62), ("春联", 5, 2, 96, 2, 4, 67), ("团圆饭", 5, 5, 84, 0, 4, 64),
        ("花灯", 6, 5, 100, 4, 4, 65), ("闹元宵", 6, 1, 120, 3, 4, 67), ("猜灯谜", 6, 2, 92, 2, 3, 62), ("汤圆", 6, 1, 88, 4, 3, 65), ("月上柳梢", 6, 6, 66, 1, 4, 62),
        ("火树银花", 6, 5, 108, 0, 4, 64), ("龙灯", 6, 1, 116, 3, 4, 60),
        ("清明雨", 7, 6, 62, 1, 4, 64), ("踏青", 7, 5, 96, 0, 4, 67), ("寒食", 7, 2, 66, 2, 4, 62), ("思故人", 7, 6, 56, 1, 3, 62),
        ("龙舟竞渡", 8, 1, 126, 3, 4, 65), ("艾草香", 8, 5, 80, 0, 4, 62), ("粽叶青", 8, 2, 92, 4, 3, 67), ("汨罗江", 8, 6, 58, 1, 4, 60), ("五彩绳", 8, 1, 104, 0, 4, 64),
        ("鹊桥", 9, 5, 72, 4, 4, 67), ("银河", 9, 6, 60, 1, 4, 62), ("乞巧", 9, 2, 96, 0, 3, 65), ("星语", 9, 3, 68, 2, 4, 64), ("牵牛织女", 9, 6, 64, 0, 4, 60),
        ("团圆", 10, 1, 76, 0, 4, 65), ("玉兔", 10, 5, 100, 4, 3, 67), ("桂花香", 10, 2, 84, 0, 4, 62), ("嫦娥", 10, 6, 58, 1, 4, 64), ("望月", 10, 5, 62, 2, 4, 60),
        ("欢庆", 11, 1, 124, 3, 4, 67), ("华诞", 11, 5, 96, 0, 4, 65), ("锦绣", 11, 2, 104, 2, 4, 62), ("礼花", 11, 1, 132, 3, 4, 64), ("山河", 11, 5, 72, 1, 4, 62), ("金秋", 11, 3, 88, 0, 3, 67),
        ("登高", 12, 5, 92, 0, 4, 62), ("茱萸", 12, 6, 64, 1, 4, 64), ("菊酒", 12, 2, 76, 2, 3, 65), ("南山", 12, 1, 60, 1, 4, 60),
        ("冬至", 13, 6, 60, 1, 4, 62), ("一阳生", 13, 5, 84, 2, 4, 65), ("数九", 13, 2, 100, 0, 3, 64), ("饺子香", 13, 1, 108, 4, 4, 67),
        ("相思", 9, 6, 62, 1, 4, 62), ("江山如画", 11, 5, 80, 0, 4, 64), ("日长", 15, 2, 72, 0, 4, 65), ("蒲扇", 15, 5, 96, 3, 3, 67), ("槐荫", 15, 6, 64, 1, 4, 62),
        ("九九消寒", 13, 3, 76, 0, 3, 62), ("冬阳", 13, 5, 70, 2, 4, 65), ("腊鼓", 14, 1, 120, 3, 4, 62), ("祭灶", 14, 6, 84, 0, 4, 65),
        ("腊八粥", 14, 5, 80, 0, 4, 64), ("腊梅", 14, 6, 62, 1, 4, 62), ("灶火", 14, 2, 96, 4, 3, 65), ("年关", 14, 1, 112, 3, 4, 67),
    ]

    static let ambiences: [(name: String, kind: Int)] = [
        ("春溪鸟语", 0), ("夏夜蛙鸣", 1), ("秋夜虫声", 2), ("雪夜风铃", 3), ("春雨", 4), ("蝉鸣", 5), ("松风", 6), ("围炉夜话", 7), ("壁炉炉火", 7), ("雪橇铃声", 8),
        ("远处爆竹", 9), ("龙舟鼓", 10), ("礼花夜空", 11),
    ]

    /// 每个主题的曲目表：(文件名, 标题, 署名)
    static func playlist(for s: Season) -> [(file: String, title: String, sub: String)] {
        let names: [String]
        switch s {
        case .spring: names = ["春涧", "茉莉花", "送别", "杏花雨", "纸鸢", "柳岸", "燕归来", "采薇", "春溪鸟语", "春雨"]
        case .xiazhi: names = ["夏至", "日长", "蒲扇", "槐荫", "荷风", "莲舟", "晚凉", "流萤", "小满", "蝉鸣"]
        case .summer: names = ["荷风", "竹影", "渔歌", "莲舟", "晚凉", "流萤", "夏至", "小满", "夏夜蛙鸣", "蝉鸣"]
        case .autumn: names = ["桂月", "秋水", "雁字", "霜林", "重阳", "月下", "丰年", "寒露", "秋夜虫声", "松风"]
        case .winter: names = ["踏雪", "新年好", "友谊地久天长", "梅香", "瑞雪", "守岁", "寒江", "冬夜", "雪夜风铃", "围炉夜话"]
        case .christmas: names = ["Joy to the World", "The First Noel", "Good King Wenceslas", "O Christmas Tree", "友谊地久天长", "壁炉炉火", "雪橇铃声"]
        case .springFestival: names = ["新年好", "迎春", "拜年", "舞狮", "春联", "团圆饭", "守岁", "踏雪", "远处爆竹", "围炉夜话"]
        case .lantern: names = ["花灯", "闹元宵", "猜灯谜", "汤圆", "月上柳梢", "火树银花", "龙灯", "茉莉花", "远处爆竹", "礼花夜空"]
        case .qingming: names = ["清明雨", "踏青", "寒食", "思故人", "杏花雨", "柳岸", "纸鸢", "燕归来", "采薇", "送别", "春涧", "春雨", "春溪鸟语"]
        case .dragonBoat: names = ["龙舟竞渡", "艾草香", "粽叶青", "汨罗江", "五彩绳", "渔歌", "竹影", "荷风", "龙舟鼓", "夏夜蛙鸣"]
        case .qixi: names = ["鹊桥", "银河", "乞巧", "星语", "牵牛织女", "相思", "流萤", "晚凉", "荷风", "夏夜蛙鸣", "秋夜虫声"]
        case .midAutumn: names = ["团圆", "玉兔", "桂花香", "嫦娥", "望月", "桂月", "月下", "秋水", "秋夜虫声", "松风"]
        case .national: names = ["欢庆", "华诞", "锦绣", "礼花", "山河", "金秋", "江山如画", "丰年", "茉莉花", "礼花夜空", "松风"]
        case .doubleNinth: names = ["登高", "茱萸", "菊酒", "南山", "重阳", "霜林", "寒露", "雁字", "松风", "秋夜虫声"]
        case .dongzhi: names = ["冬至", "一阳生", "数九", "饺子香", "九九消寒", "冬阳", "梅香", "寒江", "冬夜", "围炉夜话"]
        case .laba: names = ["腊八粥", "腊梅", "灶火", "年关", "腊鼓", "祭灶", "瑞雪", "踏雪", "雪夜风铃", "围炉夜话"]
        }
        return names.map { n in
            if let p = pieces.first(where: { $0.file == n }) { return (n + ".m4a", p.title, p.credit + " · 程序合成") }
            if ambiences.contains(where: { $0.name == n }) { return (n + ".m4a", n, "环境声 · 程序合成") }
            return (n + ".m4a", n, "原创 · 程序作曲")
        }
    }

    // MARK: 运行时合成与缓存：曲目在首次播放时于本机合成，存到「缓存」目录，安装包不必附带上百首音频
    static let cacheVersion = "v4"
    static var cacheDir: URL {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.hugh.huaxia-seasons").appendingPathComponent("music-" + cacheVersion)
    }
    static func cacheURL(_ file: String) -> URL { cacheDir.appendingPathComponent(file) }
    static func canSynthesize(_ file: String) -> Bool {
        let n = (file as NSString).deletingPathExtension
        return allPieces.contains { $0.file == n } || ambiences.contains { $0.name == n }
    }
    private static let queue = DispatchQueue(label: "music-synth", qos: .utility)
    nonisolated(unsafe) private static var pending: [String: [(URL?) -> Void]] = [:]
    private static let lock = NSLock()

    /// 确保某首曲目已合成；完成后在主线程回调（失败给 nil）
    static func ensure(_ file: String, _ done: @escaping (URL?) -> Void = { _ in }) {
        let url = cacheURL(file)
        if FileManager.default.fileExists(atPath: url.path) { DispatchQueue.main.async { done(url) }; return }
        lock.lock()
        if pending[file] != nil { pending[file]!.append(done); lock.unlock(); return }
        pending[file] = [done]; lock.unlock()
        queue.async {
            var ok = false
            let n = (file as NSString).deletingPathExtension
            let mix: Mix? = allPieces.first { $0.file == n }.map(render) ?? ambiences.first { $0.name == n }.map { ambience($0.kind) }
            if let m = mix {
                try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
                if let olds = try? FileManager.default.contentsOfDirectory(at: cacheDir.deletingLastPathComponent(), includingPropertiesForKeys: nil) {   // 作曲方式更新后删掉旧缓存
                    for u in olds where u.lastPathComponent.hasPrefix("music-") && u.lastPathComponent != cacheDir.lastPathComponent { try? FileManager.default.removeItem(at: u) }
                }
                let tmp = cacheDir.appendingPathComponent(".\(UUID().uuidString).m4a")
                let isAmb = ambiences.contains { $0.name == n }
                if (try? m.write(tmp, fade: isAmb ? 3 : 3.5, loudness: isAmb ? -22 : -18)) != nil {
                    try? FileManager.default.removeItem(at: url)
                    ok = (try? FileManager.default.moveItem(at: tmp, to: url)) != nil
                }
            }
            lock.lock(); let cbs = pending.removeValue(forKey: file) ?? []; lock.unlock()
            DispatchQueue.main.async { for c in cbs { c(ok ? url : nil) } }
        }
    }

    // MARK: 程序作曲：起承转合四句，每句四小节，五声音阶上级进为主，句尾落在调式的属音或主音
    struct LCG {
        var s: UInt64
        mutating func d() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double(s >> 11) / Double(UInt64(1) << 53) }
        mutating func pick<T>(_ a: [T]) -> T { a[min(a.count - 1, Int(d() * Double(a.count)))] }
    }

    /// 民乐旋律模板作曲：起承转合四句，每句四小节。
    /// 起句立一个一小节的动机并做模进；承句先原样重复（好记），再变化落到主音附近；
    /// 转句换动机、升高音区、下行模进形成对比；合句回到起句动机收束到调式主音。
    /// 句与句之间用「鱼咬尾」衔接（下一句的头音就是上一句的尾音），全部在五声音阶上进行。
    static func compose(seed: UInt64, final f: Int, meter: Int, lively: Bool) -> String {
        var r = LCG(s: seed &* 2654435761 &+ 97)
        let pos: [(Int, Int)] = [(5, -1), (6, -1), (1, 0), (2, 0), (3, 0), (5, 0), (6, 0), (1, 1), (2, 1), (3, 1), (5, 1)]
        let home = [1: 2, 2: 3, 3: 4, 5: 5, 6: 6][f] ?? 2           // 调式主音在五声序列里的位置
        let half = [1: 5, 2: 6, 3: 6, 5: 3, 6: 4][f] ?? 5           // 半终止（上属 / 下属方向）
        typealias Motif = (rh: [Double], off: [Int])
        let lib: [Motif] = meter == 3
            ? [([2, 1], [0, 1]), ([1, 1, 1], [0, 1, 2]), ([1.5, 0.5, 1], [0, 1, -1]), ([1, 0.5, 0.5, 1], [0, 1, 0, -1]), ([0.5, 0.5, 1, 1], [0, 1, 2, 1]), ([1, 1, 1], [0, -1, 1]), ([2, 1], [0, -1])]
            : lively
            ? [([0.5, 0.5, 1, 0.5, 0.5, 1], [0, 1, 2, 1, 0, -1]), ([1, 0.5, 0.5, 1, 1], [0, 1, 0, 2, 1]), ([0.5, 0.5, 0.5, 0.5, 1, 1], [0, 1, 2, 3, 2, 1]),
               ([1, 1, 0.5, 0.5, 1], [0, 2, 1, 0, 1]), ([1.5, 0.5, 1, 1], [0, 1, 2, 0]), ([0.5, 0.5, 1, 1, 1], [0, -1, 0, 2, 1]), ([1, 0.5, 0.5, 0.5, 0.5, 1], [0, 2, 1, 0, 1, 2])]
            : [([1.5, 0.5, 1, 1], [0, 1, 0, -1]), ([1, 0.5, 0.5, 2], [0, 1, 2, 1]), ([2, 1, 1], [0, -1, -2]), ([1, 1, 2], [0, 2, 1]), ([1.5, 0.5, 2], [0, -1, 0]),
               ([0.5, 0.5, 1, 2], [0, 1, 2, 1]), ([3, 1], [0, 1]), ([1, 1, 1, 1], [0, 1, 2, 3]), ([2, 0.5, 0.5, 1], [0, 1, 0, -1])]
        typealias Bar = [(Int, Double)]
        func clamp(_ v: Int) -> Int { max(0, min(10, v)) }
        func play(_ m: Motif, _ anchor: Int, invert: Bool = false) -> Bar { let a = max(2, min(8, anchor)); return zip(m.rh, m.off).map { (clamp(a + (invert ? -$0.1 : $0.1)), $0.0) } }
        func varied(_ m: Motif) -> Motif {                             // 同节奏、换后半的走向（加花）
            var o = m.off; for i in (o.count / 2)..<o.count { o[i] += r.pick([-1, 1, 1, 2]) }; return (m.rh, o)
        }
        let cadR: [[Double]] = meter == 3 ? [[1, 2], [3], [0.5, 0.5, 2]] : lively ? [[1, 1, 2], [0.5, 0.5, 1, 2], [1, 3]] : [[1, 3], [2, 2], [1, 1, 2], [4]]
        func cadence(from: Int, to t0: Int, final: Bool = false) -> Bar {   // 落音选离上一音最近的八度，从同侧级进落下，最后一个音拉长
            let cands = [t0 - 5, t0, t0 + 5].filter { $0 >= 0 && $0 <= 10 }
            let t = final && abs(from - t0) <= 4 ? t0 : cands.min { abs($0 - from) < abs($1 - from) || (abs($0 - from) == abs($1 - from) && $0 == t0) }!
            let rh = r.pick(cadR), n = rh.count, side = from >= t ? 1 : -1
            return rh.enumerated().map { i, d in (clamp(t + side * (n - 1 - i)), d) }
        }
        let M = r.pick(lib)
        var N = r.pick(lib); for _ in 0..<6 where N.rh == M.rh { N = r.pick(lib) }
        let seq = r.pick([1, -1, 1])                                   // 模进方向
        let s0 = clamp(home + r.pick([0, 1, 2]))
        // 起
        let q1 = play(M, s0), q2 = play(M, s0 + seq), q3 = play(varied(M), s0 + seq * 2)
        let qi = [q1, q2, q3, cadence(from: q3.last!.0, to: half)]
        // 承：鱼咬尾 + 重复起句前两小节
        let c1 = play(M, qi[3].last!.0)
        let c3 = play(M, s0 - 1, invert: true)
        let cheng = [c1, q2, c3, cadence(from: c3.last!.0, to: r.d() < 0.5 ? home : clamp(home + 2))]
        // 转：高音区新动机，下行模进
        let hi = clamp(max(home + 3, cheng[3].last!.0))
        let z1 = play(N, hi), z2 = play(N, hi - 1), z3 = play(varied(N), hi - 2)
        let zhuan = [z1, z2, z3, cadence(from: z3.last!.0, to: half)]
        // 合：回到动机，收在主音
        let h1 = play(M, zhuan[3].last!.0), h2 = play(M, s0), h3 = play(N, clamp(home + 1), invert: true)
        let he = [h1, h2, h3, cadence(from: h3.last!.0, to: home, final: true)]
        func tok(_ n: (Int, Double)) -> String {
            let (d, o) = pos[n.0], mark = o < 0 ? String(repeating: ",", count: -o) : String(repeating: "'", count: o)
            switch n.1 {
            case 0.5: return "\(d)\(mark)_"
            case 1.5: return "\(d)\(mark)."
            case 2: return "\(d)\(mark) -"
            case 3: return "\(d)\(mark) - -"
            case 4: return "\(d)\(mark) - - -"
            default: return "\(d)\(mark)"
            }
        }
        return (qi + cheng + zhuan + he).map { $0.map(tok).joined(separator: " ") }.joined(separator: " | ")
    }

    static let allPieces: [Piece] = {
        pieces + composed.map { c in
            let seed = c.title.unicodeScalars.reduce(UInt64(7)) { $0 &* 131 &+ UInt64($1.value) }
            return Piece(file: c.title, title: c.title, key: c.key, bpm: c.bpm, score: compose(seed: seed, final: c.final, meter: c.meter, lively: c.bpm >= 96),
                         flute: c.lead == 1 ? 0 : 0.5, bell: c.lead == 2 ? 0 : 0.12, low: 0, meter: c.meter, lead: c.lead)
        }
    }()

    struct Note { let beat: Double, dur: Double, degree: Int?, oct: Int }

    static func parse(_ s: String) -> (notes: [Note], beats: Double) {
        var out: [Note] = [], b = 0.0
        for tok in s.split(whereSeparator: { $0.isWhitespace }) where tok != "|" {
            if tok == "-" { if let l = out.popLast() { out.append(Note(beat: l.beat, dur: l.dur + 1, degree: l.degree, oct: l.oct)) }; b += 1; continue }
            var d = 1.0, o = 0, deg: Int?
            for ch in tok { switch ch { case "_": d *= 0.5; case ".": d *= 1.5; case "'": o += 1; case ",": o -= 1; default: deg = Int(String(ch)) } }
            out.append(Note(beat: b, dur: d, degree: deg == 0 ? nil : deg, oct: o)); b += d
        }
        return (out, b)
    }

    static func midi(_ deg: Int, _ oct: Int, _ key: Int) -> Double { Double(key + [0, 0, 2, 4, 5, 7, 9, 11][deg] + 12 * oct) }
    static func hz(_ m: Double) -> Double { 440 * pow(2, (m - 69) / 12) }

    final class Mix {
        var l: [Float], r: [Float], rng = SystemRandomNumberGenerator()
        init(_ sec: Double) { let n = Int(sec * sr); l = .init(repeating: 0, count: n); r = l }
        func put(_ i: Int, _ v: Double, _ pan: Double) { guard i >= 0, i < l.count else { return }; l[i] += Float(v * (1 - pan)); r[i] += Float(v * pan) }

        func pluck(_ t: Double, _ f: Double, _ amp: Double, _ len: Double, pan: Double, bright: Double = 0.5) {
            let period = sr / f, n = Int(period), frac = period - Double(n) - 0.5
            guard n > 3 else { return }
            var buf = (0..<n).map { _ in Double.random(in: -1...1) }
            for _ in 0..<(bright > 0.6 ? 1 : 3) { var p = buf[n - 1]; for i in 0..<n { let c = buf[i]; buf[i] = 0.5 * (c + p); p = c } }
            let total = Int(len * sr), start = Int(t * sr), damp = pow(0.001, 1 / (f * max(0.6, len * 0.95)))
            var i0 = 0, prev = 0.0, ap = 0.0, apIn = 0.0
            let a = (1 - max(0, min(1, frac + 0.5))) / (1 + max(0, min(1, frac + 0.5)))
            for k in 0..<total {
                let x = buf[i0], lp = 0.5 * (x + prev); prev = x
                let y = a * (lp - ap) + apIn; apIn = lp; ap = y
                buf[i0] = y * damp; i0 = (i0 + 1) % n
                let fade = min(1, Double(total - k) / 2200)
                put(start + k, x * amp * fade, pan)
            }
        }
        func flute(_ t: Double, _ f: Double, _ amp: Double, _ len: Double, pan: Double) {
            let total = Int((len + 0.12) * sr), start = Int(t * sr); var ph = 0.0, nz = 0.0
            for k in 0..<total {
                let s = Double(k) / sr, env = min(1, s / 0.09) * min(1, max(0, (len + 0.12 - s) / 0.16)), vib = 1 + 0.005 * sin(2 * .pi * 5.1 * s) * min(1, s / 0.5)
                ph += 2 * .pi * f * vib / sr; nz = 0.92 * nz + 0.08 * Double.random(in: -1...1)
                put(start + k, (sin(ph) + 0.22 * sin(2 * ph) + 0.07 * sin(3 * ph) + nz * 0.3) * env * amp, pan)
            }
        }
        func bell(_ t: Double, _ f: Double, _ amp: Double, _ len: Double, pan: Double) {
            let total = Int(len * sr), start = Int(t * sr)
            for k in 0..<total { let s = Double(k) / sr, e = exp(-4.5 * s / len) * min(1, s / 0.004), p = 2 * .pi * f * s; put(start + k, (sin(p) + 0.4 * sin(2.76 * p) * exp(-3 * s) + 0.2 * sin(5.4 * p) * exp(-7 * s)) * e * amp, pan) }
        }
        func reverb(_ wet: Float) {
            func run(_ x: [Float], _ combs: [Int]) -> [Float] {
                var out = [Float](repeating: 0, count: x.count)
                for c in combs { var b = [Float](repeating: 0, count: c), i = 0, lp: Float = 0; for k in 0..<x.count { let y = b[i]; lp = 0.7 * y + 0.3 * lp; b[i] = x[k] + lp * 0.83; out[k] += y * 0.25; i = (i + 1) % c } }
                for c in [556, 225] { var b = [Float](repeating: 0, count: c), i = 0; for k in 0..<x.count { let y = b[i], v = out[k] + y * 0.5; b[i] = v; out[k] = y - v * 0.5; i = (i + 1) % c } }
                return out
            }
            let a = run(l, [1557, 1617, 1491, 1422]), b = run(r, [1580, 1640, 1514, 1445])
            for i in 0..<l.count { l[i] += a[i] * wet; r[i] += b[i] * wet }
        }
        func write(_ url: URL, fade: Double, loudness: Double) throws {
            // 按平均响度对齐各曲（loudness 为目标 dBFS），超过 0.7 的峰值柔和压缩，避免切歌时忽大忽小
            var e = 0.0; for i in stride(from: 0, to: l.count, by: 4) { e += Double(l[i] * l[i] + r[i] * r[i]) / 2 }
            let rms = max(1e-6, (e / Double(max(1, l.count / 4))).squareRoot()), g = Float(pow(10, loudness / 20) / rms), n = l.count, f = Int(fade * sr)
            func lim(_ y: Float) -> Float { let a = abs(y); return a <= 0.7 ? y : (y < 0 ? -1 : 1) * (0.7 + 0.29 * tanh((a - 0.7) / 0.29)) }
            let fmt = AVAudioFormat(standardFormatWithSampleRate: sr, channels: 2)!
            let file = try AVAudioFile(forWriting: url, settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: sr, AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 112_000], commonFormat: .pcmFormatFloat32, interleaved: false)
            let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(n))!; buf.frameLength = AVAudioFrameCount(n)
            for i in 0..<n { let e = min(1, Float(i) / 800, Float(n - i) / Float(max(1, f))); buf.floatChannelData![0][i] = lim(l[i] * g) * e; buf.floatChannelData![1][i] = lim(r[i] * g) * e }
            try file.write(from: buf)
        }
    }

    static func render(_ p: Piece) -> Mix {
        let (notes, beats) = parse(p.score), q = 60 / p.bpm, passes = p.bpm > 100 ? 3 : 2, mt = Double(p.meter), intro = 2 * mt
        let m = Mix((intro + beats * Double(passes) + 4) * q + 4)
        func chord(_ d: Int) -> [(Int, Int)] { switch d { case 4: return [(4, -2), (1, -1), (4, -1), (6, -1)]; case 2, 5, 7: return [(5, -2), (2, -1), (5, -1), (2, 0)]; case 3, 6: return [(6, -2), (3, -1), (6, -1), (1, 0)]; default: return [(1, -1), (5, -1), (1, 0), (3, 0)] } }
        func accomp(_ bar: Double, _ d: Int, _ amp: Double) {
            let c = chord(d), t = bar * q
            m.pluck(t, hz(midi(c[0].0, c[0].1, p.key)), amp * 1.3, 4.5 * q, pan: 0.46)
            for (i, k) in (p.meter == 3 ? [1, 2, 3, 2, 1] : [1, 2, 3, 2, 1, 2, 3]).enumerated() { m.pluck(t + (Double(i) + 1) * 0.5 * q + .random(in: 0...0.012), hz(midi(c[k].0, c[k].1, p.key)), amp * (i % 2 == 0 ? 0.7 : 0.85), 2.2, pan: 0.36) }
        }
        accomp(0, 1, 0.16); accomp(mt, 5, 0.18)
        for pass in 0..<passes {
            let base = intro + beats * Double(pass)
            var bar = 0.0
            while bar < beats - 0.01 { let d = notes.last { $0.beat <= bar + 0.01 && $0.degree != nil }?.degree ?? 1; accomp(base + bar, bar + mt >= beats ? (p.file == "荷风" ? 6 : 1) : d, p.lead == 0 ? 0.19 : 0.15); bar += mt }
            for n in notes { guard let d = n.degree else { continue }
                let t = (base + n.beat) * q + .random(in: 0...0.01), f = hz(midi(d, n.oct, p.key))
                let lead = pass == 1 ? 0.30 : 0.46, len = n.dur * q
                switch p.lead {
                case 1:                                                       // 箫：长音吹奏，古筝轻点
                    m.flute(t, f * (p.key >= 64 ? 1 : 2), pass == 1 ? 0.20 : 0.30, len, pan: 0.58)
                    m.pluck(t, f, 0.12, min(3, len + 1), pan: 0.44, bright: 0.8)
                    continue
                case 2:                                                       // 编钟：低一个八度的钟声，余音长
                    m.bell(t, f, pass == 1 ? 0.20 : 0.28, min(6, len + 2.5), pan: 0.52)
                    m.pluck(t, f * 2, 0.10, 1.4, pan: 0.6, bright: 0.8)
                    continue
                case 3:                                                       // 琵琶：一拍以上的音用轮指
                    if n.dur >= 1 { var k = 0.0; while k < len - 0.04 { m.pluck(t + k, f, lead * (k == 0 ? 0.9 : 0.42), 0.5, pan: 0.6, bright: 0.9); k += 0.055 } }
                    else { m.pluck(t, f, lead, 1.2, pan: 0.6, bright: 0.9) }
                    continue
                case 4:                                                       // 八音盒：高八度的清脆钟片 + 竖琴
                    m.bell(t, f * 2, pass == 1 ? 0.16 : 0.22, min(3, len + 1.2), pan: 0.56)
                    m.pluck(t, f, 0.22, min(3, len + 1), pan: 0.46, bright: 0.7)
                    if pass >= 1 && p.flute > 0 { m.flute(t, f, 0.08 * p.flute, len, pan: 0.62) }
                    continue
                default: break
                }
                m.pluck(t, f, lead, min(4, len + 1.6), pan: 0.56, bright: 0.8)
                if n.dur >= 2 && pass != 1 { var k = 1.0; while k < n.dur * 4 - 1 && k < 9 { m.pluck(t + k * q / 4, f, lead * 0.34, 0.9, pan: 0.6, bright: 0.8); k += 1 } }   // 摇指
                if pass >= 1 { m.flute(t, f * (p.key >= 65 ? 1 : 2), 0.10 * p.flute, n.dur * q, pan: 0.62) }
                if p.bell > 0, n.beat.truncatingRemainder(dividingBy: p.bpm > 100 ? 1 : 4) == 0 { m.bell(t, f * 2, 0.13 * p.bell, 2, pan: 0.3) }
            }
        }
        for (i, d) in [1, 2, 3, 5, 6].enumerated() { m.pluck((intro + beats * Double(passes) + Double(i) * 0.14) * q, hz(midi(d, 0, p.key)), 0.2, 4, pan: 0.5) }
        m.bell((intro + beats * Double(passes) + 0.9) * q, hz(midi(1, 1, p.key)), 0.08, 4, pan: 0.5)
        m.reverb(0.34)
        return m
    }

    static func ambience(_ i: Int) -> Mix {
        let len = 80.0, m = Mix(len), n = Int(len * sr)
        for ch in 0..<2 {                                                    // 底噪：溪水 / 夜风
            var lo = 0.0, hi = 0.0, ph = 0.0
            let (cut, hp, amp) = [(0.22, 0.05, 0.16), (0.02, 0.002, 0.05), (0.035, 0.002, 0.30), (0.028, 0.002, 0.50),
                                  (0.55, 0.03, 0.20), (0.02, 0.002, 0.04), (0.03, 0.002, 0.55), (0.012, 0.001, 0.30), (0.03, 0.002, 0.30),
                                  (0.02, 0.002, 0.20), (0.10, 0.02, 0.18), (0.02, 0.002, 0.10)][i]
            for k in 0..<n {
                let s = Double(k) / sr, w = Double.random(in: -1...1); ph = 0.5 + 0.5 * sin(s * 0.21 + Double(ch)) * sin(s * 0.083 + 1)
                lo += (w - lo) * cut * (0.7 + 0.6 * ph); hi += (lo - hi) * hp
                let g = i == 0 ? 0.8 + 0.2 * sin(s * 3.1 + 2 * sin(s * 0.9)) : i == 4 || i == 7 ? 0.85 + 0.15 * ph : 0.35 + 0.65 * ph
                if ch == 0 { m.l[k] += Float((lo - hi) * amp * g) } else { m.r[k] += Float((lo - hi) * amp * g) }
            }
        }
        func chirp(_ t: Double, _ f0: Double, _ f1: Double, _ d: Double, _ a: Double, _ pan: Double, _ trem: Double = 0) {
            var ph = 0.0; for k in 0..<Int(d * sr) { let u = Double(k) / (d * sr); ph += 2 * .pi * (f0 + (f1 - f0) * sin(u * .pi / 2)) / sr; m.put(Int(t * sr) + k, sin(ph) * sin(u * .pi) * a * (trem > 0 ? 0.5 + 0.5 * sin(2 * .pi * trem * u * d) : 1), pan) }
        }
        var t = 1.0
        switch i {
        case 0: while t < len - 4 { let p = Double.random(in: 0.15...0.85), b = Double.random(in: 2300...3600); for k in 0..<Int.random(in: 3...7) { chirp(t + Double(k) * 0.16, b * (k % 2 == 0 ? 1 : 1.25), b * (k % 2 == 0 ? 1.35 : 0.95), 0.11, 0.030, p) }; t += .random(in: 1.6...4.6) }
        case 1:
            for v in 0..<3 { t = Double(v) * 0.4; let f = [4200.0, 4650, 3900][v]; while t < len - 1 { for k in 0..<4 { chirp(t + Double(k) * 0.055, f, f, 0.04, 0.016, [0.2, 0.5, 0.8][v]) }; t += 0.62 + Double(v) * 0.11 + .random(in: 0...0.1) } }
            t = 2; while t < len - 3 { let p = Double.random(in: 0.1...0.9), f = Double.random(in: 300...520); for k in 0..<Int.random(in: 2...5) { chirp(t + Double(k) * 0.42, f, f * 1.12, 0.24, 0.09, p, 34) }; t += .random(in: 1.8...5) }
        case 2: t = 0.5; while t < len - 2 { let p = Double.random(in: 0.1...0.9), f = Double.random(in: 3300...4100); for k in 0..<Int.random(in: 5...11) { chirp(t + Double(k) * 0.10, f, f * 1.01, 0.075, 0.018, p) }; t += .random(in: 0.7...2.2) }
            for k in 0..<5 { m.bell(6 + Double(k) * 15, 196, 0.16, 8, pan: 0.5) }; m.reverb(0.5)
        case 4:                                                               // 春雨：细雨底噪 + 屋檐滴水
            while t < len - 1 {
                let f = Double.random(in: 1400...4200), a = Double.random(in: 0.01...0.05), p = Double.random(in: 0.05...0.95), st = Int(t * sr)
                for k in 0..<Int(0.03 * sr) { let u = Double(k) / sr; m.put(st + k, sin(2 * .pi * f * u * (1 - u * 6)) * exp(-u * 160) * a, p) }
                if Double.random(in: 0...1) < 0.06 { m.bell(t, Double.random(in: 520...760), 0.02, 0.4, pan: p) }
                t += Double.random(in: 0.04...0.32)
            }
            m.reverb(0.3)
        case 5:                                                               // 蝉鸣：几只蝉此起彼伏
            for v in 0..<3 {
                t = Double(v) * 3.5
                while t < len - 4 {
                    let d = Double.random(in: 5...11), f = Double.random(in: 5200...6600), am = Double.random(in: 70...110), p = [0.25, 0.7, 0.5][v], st = Int(t * sr)
                    for k in 0..<Int(d * sr) { let u = Double(k) / sr, e = sin(.pi * u / d); m.put(st + k, sin(2 * .pi * f * u) * (0.55 + 0.45 * sin(2 * .pi * am * u)) * e * e * 0.035, p) }
                    t += d + Double.random(in: 2...7)
                }
            }
        case 6:                                                               // 松风：林间风声 + 远寺钟
            t = 4; while t < len - 8 { m.bell(t, Double.random(in: 0...1) < 0.5 ? 98 : 131, 0.22, 10, pan: 0.42); t += Double.random(in: 15...24) }
            m.reverb(0.5)
        case 7:                                                               // 炉火：噼啪声
            while t < len - 0.5 {
                let a = pow(Double.random(in: 0...1), 3) * 0.35 + 0.01, d = Double.random(in: 0.001...0.006), p = Double.random(in: 0.3...0.7), st = Int(t * sr)
                var lp = 0.0; let c = Double.random(in: 0.2...0.9)
                for k in 0..<Int(d * sr) { lp += (Double.random(in: -1...1) - lp) * c; m.put(st + k, lp * a * exp(-Double(k) / (d * sr) * 3), p) }
                t += -log(Double.random(in: 0.001...1)) / 9
            }
            m.reverb(0.2)
        case 8:                                                               // 雪橇铃：风雪里远远近近地走过
            t = 2
            while t < len - 8 {
                let d = Double.random(in: 3.5...6.5), p0 = Double.random(in: 0.1...0.4)
                var u = 0.0
                while u < d { let env = sin(.pi * u / d); for _ in 0..<5 { m.bell(t + u + .random(in: 0...0.02), .random(in: 2600...5200), 0.022 * env, 0.32, pan: p0 + (1 - 2 * p0) * u / d) }; u += .random(in: 0.17...0.24) }
                t += d + Double.random(in: 4...9)
            }
            m.reverb(0.45)
        case 9:                                                               // 远处爆竹：一阵一阵的噼啪连响，偶有二踢脚
            t = 2
            while t < len - 6 {
                let p = Double.random(in: 0.15...0.85), n = Int.random(in: 30...110), far = Double.random(in: 0.3...1)
                var u = 0.0
                for _ in 0..<n {
                    let a = Double.random(in: 0.05...0.22) * far, st = Int((t + u) * sr), d = Double.random(in: 0.006...0.02)
                    var lp = 0.0; for k in 0..<Int(d * sr) { lp += (Double.random(in: -1...1) - lp) * 0.5; m.put(st + k, lp * a * exp(-Double(k) / (d * sr) * 4), p) }
                    u += Double.random(in: 0.025...0.09)
                }
                if Double.random(in: 0...1) < 0.4 { let st = Int((t + u + 0.6) * sr); var lp = 0.0; for k in 0..<Int(0.5 * sr) { lp += (Double.random(in: -1...1) - lp) * 0.08; m.put(st + k, lp * 0.6 * far * exp(-Double(k) / sr * 9), p) } }
                t += u + Double.random(in: 3...9)
            }
            m.reverb(0.55)
        case 10:                                                              // 龙舟鼓：江面水声上咚咚的号子鼓，夹着锣
            var beat = 0
            t = 1.5
            while t < len - 3 {
                let accent = beat % 4 == 0, st = Int(t * sr)
                for k in 0..<Int(0.35 * sr) { let u = Double(k) / sr; m.put(st + k, sin(2 * .pi * (62 + 40 * exp(-u * 30)) * u) * exp(-u * 9) * (accent ? 0.55 : 0.34), 0.45) }
                if beat % 16 == 0 { m.bell(t, 330, 0.10, 2.4, pan: 0.6); m.bell(t, 347, 0.06, 2.4, pan: 0.6) }
                t += beat % 32 < 24 ? 0.42 : 0.26; beat += 1
                if beat % 48 == 0 { t += 4 }
            }
            m.reverb(0.35)
        case 11:                                                              // 礼花夜空：升空哨声、炸开的闷响与碎响
            t = 2
            while t < len - 6 {
                let p = Double.random(in: 0.2...0.8), st = Int(t * sr), f0 = Double.random(in: 900...1400)
                var ph = 0.0; for k in 0..<Int(0.9 * sr) { let u = Double(k) / sr; ph += 2 * .pi * (f0 + 700 * u) / sr; m.put(st + k, sin(ph) * 0.03 * sin(.pi * u / 0.9), p) }
                let bs = Int((t + 1.0) * sr); var lp = 0.0
                for k in 0..<Int(1.2 * sr) { lp += (Double.random(in: -1...1) - lp) * 0.06; m.put(bs + k, lp * 0.9 * exp(-Double(k) / sr * 5), p) }
                for _ in 0..<Int.random(in: 20...60) { let cs = bs + Int(Double.random(in: 0.3...2.2) * sr), a = Double.random(in: 0.02...0.08); for k in 0..<Int(0.008 * sr) { m.put(cs + k, Double.random(in: -1...1) * a * exp(-Double(k) / (0.008 * sr) * 3), p + Double.random(in: -0.15...0.15)) } }
                t += Double.random(in: 2.5...6)
            }
            m.reverb(0.5)
        default: while t < len - 5 { for _ in 0..<Int.random(in: 1...5) { let d = [1, 2, 3, 5, 6].randomElement()!; m.bell(t, hz(midi(d, Int.random(in: 1...2), 72)), .random(in: 0.02...0.05), 3.4, pan: .random(in: 0.2...0.8)); t += .random(in: 0.08...0.5) }; t += .random(in: 1.4...4.6) }; m.reverb(0.6)
        }
        return m
    }

    static func renderAll(to dir: String) {
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        for p in allPieces { save(render(p), "\(dir)/\(p.file).m4a", 3.5, -18) }
        for a in ambiences { save(ambience(a.kind), "\(dir)/\(a.name).m4a", 3, -22) }
    }
    private static func save(_ m: Mix, _ path: String, _ fade: Double, _ lufs: Double) {
        do { try m.write(URL(fileURLWithPath: path), fade: fade, loudness: lufs); print("♪ \(path)") } catch { print("✗ \(path) \(error)") }
    }
}
