import Cocoa
import AVFoundation

@MainActor final class Jingle {
    static let shared = Jingle()
    private var engine: AVAudioEngine?
    private var player: AVAudioPlayerNode?

    private init() {}

    func play() {
        let sampleRate = 44_100.0
        let length = 2.1
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return }
        let frameCount = AVAudioFrameCount(sampleRate * length)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        let notes: [(start: Double, duration: Double)] = [
            (0.00, 0.24), (0.30, 0.24), (0.60, 0.36),
            (1.08, 0.24), (1.38, 0.24), (1.68, 0.36),
        ]
        let seasonal: [Double]? = [.spring: [784, 880, 1047, 880, 1047, 1319], .summer: [523, 659, 784, 659, 523, 880], .autumn: [587, 523, 440, 523, 587, 784], .winter: [784, 784, 1047, 880, 1047, 1319]][Season.current.base]
        for i in 0..<Int(frameCount) {
            let time = Double(i) / sampleRate
            var value = 0.0
            for (k, note) in notes.enumerated() {
                let frequency = seasonal?[k] ?? 659.25
                let age = time - note.start
                guard age >= 0, age < note.duration else { continue }
                let attack = min(1, age / 0.008)
                let decay = exp(-7 * age / note.duration)
                let phase = 2 * Double.pi * frequency * age
                let bell = sin(phase) + 0.38 * sin(phase * 2.03) + 0.18 * sin(phase * 3.91)
                value += 0.11 * attack * decay * bell
            }
            samples[i] = Float(value)
        }

        let audioEngine: AVAudioEngine
        let audioPlayer: AVAudioPlayerNode
        if let engine = engine, let player = player {
            audioEngine = engine
            audioPlayer = player
        } else {
            audioEngine = AVAudioEngine()
            audioPlayer = AVAudioPlayerNode()
            audioEngine.attach(audioPlayer)
            audioEngine.connect(audioPlayer, to: audioEngine.mainMixerNode, format: format)
            engine = audioEngine
            player = audioPlayer
        }
        do {
            if !audioEngine.isRunning { try audioEngine.start() }
            audioPlayer.stop()
            audioPlayer.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
            audioPlayer.play()
        } catch {
            // Audio is optional; unavailable output stays silent.
        }
    }

    /// 圣诞老人登场专属欢快钟琴与雪橇铃铛和弦音效
    func playSantaArrival() {
        let sampleRate = 44100.0
        let duration = 2.4
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = frameCount

        // 欢快圣诞钟琴上行琶音 (C5-E5-G5-C6-E6) + 雪橇金铃轻响
        // 四季：宫商角徵羽上行琶音；圣诞：原版钟琴 + 雪橇铃
        let root: Double = [.spring: 392.0, .summer: 349.2, .autumn: 293.7, .winter: 523.25][Season.current.base] ?? 0
        let chimeNotes: [(start: Double, dur: Double, freq: Double)] = root > 0 ? [1, 1.125, 1.25, 1.5, 1.667, 2, 1.667, 2.5].enumerated().map { (Double($0.offset) * 0.15, 0.95, root * $0.element) } : [
            (0.00, 0.45, 523.25), (0.14, 0.45, 659.25), (0.28, 0.50, 783.99),
            (0.42, 0.65, 1046.50), (0.62, 0.85, 1318.51),
            (0.95, 0.35, 783.99), (1.12, 0.40, 1046.50), (1.30, 0.85, 1567.98),
        ]
        for i in 0..<Int(frameCount) {
            let time = Double(i) / sampleRate
            var v = 0.0
            for n in chimeNotes {
                let age = time - n.start
                guard age >= 0, age < n.dur else { continue }
                let att = min(1.0, age / 0.006)
                let dec = exp(-5.2 * age / n.dur)
                let p = 2 * Double.pi * n.freq * age
                let bell = sin(p) + 0.36 * sin(p * 2.01) + 0.16 * sin(p * 3.96)
                v += 0.10 * att * dec * bell
            }
            // 细碎清脆的雪橇银铃高频泛音
            let jingleEnv = exp(-1.2 * time) * (0.5 + 0.5 * sin(2 * Double.pi * 7.5 * time))
            let shimmer = root > 0 ? 0 : sin(2 * Double.pi * 2637.0 * time) * 0.018 + sin(2 * Double.pi * 3136.0 * time) * 0.014
            samples[i] = Float(max(-0.85, min(0.85, v + shimmer * jingleEnv)))
        }

        let audioEngine: AVAudioEngine
        let audioPlayer: AVAudioPlayerNode
        if let engine = engine, let player = player {
            audioEngine = engine; audioPlayer = player
        } else {
            audioEngine = AVAudioEngine()
            audioPlayer = AVAudioPlayerNode()
            audioEngine.attach(audioPlayer)
            audioEngine.connect(audioPlayer, to: audioEngine.mainMixerNode, format: format)
            engine = audioEngine; player = audioPlayer
        }
        do {
            if !audioEngine.isRunning { try audioEngine.start() }
            audioPlayer.stop()
            audioPlayer.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
            audioPlayer.play()
        } catch {}
    }
}

// MARK: - 圣诞音乐播放器（内置 CC-BY 4.0 原声录制曲目 + 本地音乐导入）

@MainActor final class HolidayPlayer: NSObject, AVAudioPlayerDelegate {
    static let shared = HolidayPlayer()

    struct Track {
        let title: String
        let subtitle: String
        let url: URL?
        let isBuiltIn: Bool
        var synth: String? = nil      // 需在本机合成的曲目文件名
    }

    private(set) var tracks: [Track] = []
    private(set) var currentIndex = 0
    private(set) var isPlaying = false
    private(set) var isSynthesizing = false
    var isShuffle = false
    var volume: Float = 0.68 {
        didSet { filePlayer?.volume = volume }
    }
    var onStateChange: (() -> Void)?

    private var filePlayer: AVAudioPlayer?
    private let savedURLsKey = "wic_local_music_paths"

    private static let christmasDefs: [(file: String, title: String)] = [
        ("We Wish You.mp3", "We Wish You a Merry Christmas"),
        ("Jingle Bells.mp3", "Jingle Bells · 铃儿响叮当"),
        ("Deck the Halls B.mp3", "Deck the Halls · 装饰大厅"),
        ("Silent Night.mp3", "Silent Night · 平安夜"),
        ("Dance Of The Sugar Plum Fairies.mp3", "糖梅仙子舞曲"),
    ]

    private static func defs(for s: Season) -> [(file: String, title: String, sub: String)] {
        let synth = MusicSynth.playlist(for: s)
        guard s.isChristmas else { return synth }
        return christmasDefs.map { ($0.file, $0.title, "Kevin MacLeod · CC-BY 4.0") } + synth
    }

    static let creditsText = """
    【四季曲目】每季 10 首，全部由程序现场合成，不含采样：
    • 本项目原创：《春涧》《荷风》《桂月》《踏雪》，以及按季节调式程序作曲的二十四首（《杏花雨》《竹影》《秋水》《梅香》等）
    • 公有领域旋律：《茉莉花》（江南民歌）、《送别》（J. P. Ordway 曲）、《新年好》、《友谊地久天长》（苏格兰民谣）
    • 环境声：溪水鸟语、春雨、蛙鸣、蝉鸣、虫声、松风、风铃、炉火

    【圣诞曲目】
    Kevin MacLeod（incompetech.com），知识共享署名 4.0（CC BY 4.0）：
    We Wish You a Merry Christmas、Jingle Bells、Deck the Halls B、Silent Night、Dance of the Sugar Plum Fairies
    https://creativecommons.org/licenses/by/4.0/
    程序合成的公有领域颂歌：Joy to the World、The First Noel、Good King Wenceslas、O Christmas Tree，以及炉火、雪橇铃环境声

    【画面引擎】
    桌面堆积物理与伙伴 AI 基于开源项目 SnowTale（MIT 许可）。

    您也可以点击「+ 本地」导入自己电脑上的 MP3 / M4A / WAV 音频。
    """

    private override init() {
        super.init()
        loadTracks()
    }

    /// 换季：曲目表跟着换；正在播放时自动接上新一季的第一首
    func reloadForSeason() {
        let was = isPlaying
        filePlayer?.stop(); filePlayer = nil
        isPlaying = false
        currentIndex = 0
        loadTracks()
        if was { playCurrent() } else { onStateChange?() }
    }

    private func loadTracks() {
        tracks = Self.defs(for: Season.current).compactMap { d in
            if let u = Self.resolveBuiltInURL(fileName: d.file) { return Track(title: d.title, subtitle: d.sub, url: u, isBuiltIn: true) }
            guard MusicSynth.canSynthesize(d.file) else { return nil }
            return Track(title: d.title, subtitle: d.sub, url: MusicSynth.cacheURL(d.file), isBuiltIn: true, synth: d.file)
        }
        if tracks.isEmpty {
            tracks.append(Track(title: "未找到内置音频资源", subtitle: "请运行 build.sh 或点击「+ 本地歌曲」", url: nil, isBuiltIn: true))
        }
        if let paths = UserDefaults.standard.stringArray(forKey: savedURLsKey) {
            for p in paths where FileManager.default.fileExists(atPath: p) {
                let u = URL(fileURLWithPath: p)
                tracks.append(Track(title: u.deletingPathExtension().lastPathComponent,
                                    subtitle: "本地音乐", url: u, isBuiltIn: false))
            }
        }
    }

    private static func resolveBuiltInURL(fileName: String) -> URL? {
        let fm = FileManager.default
        if let res = Bundle.main.resourceURL {
            let bundled = res.appendingPathComponent("Music").appendingPathComponent(fileName)
            if fm.fileExists(atPath: bundled.path) { return bundled }
        }
        if let exeDir = Bundle.main.executableURL?.deletingLastPathComponent() {
            let local1 = exeDir.appendingPathComponent("assets/music").appendingPathComponent(fileName)
            if fm.fileExists(atPath: local1.path) { return local1 }
        }
        let cwdLocal = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("assets/music").appendingPathComponent(fileName)
        if fm.fileExists(atPath: cwdLocal.path) { return cwdLocal }
        return nil
    }

    var currentTrack: Track { tracks[max(0, min(currentIndex, tracks.count - 1))] }

    func togglePlay() {
        if isPlaying { pause() } else { playCurrent() }
    }

    func playTrack(at index: Int) {
        guard tracks.indices.contains(index) else { return }
        currentIndex = index
        playCurrent()
    }

    func pause() {
        isPlaying = false
        filePlayer?.pause()
        onStateChange?()
    }

    func nextTrack() {
        guard !tracks.isEmpty else { return }
        if isShuffle && tracks.count > 1 {
            var next = Int.random(in: 0..<tracks.count)
            if next == currentIndex { next = (currentIndex + 1) % tracks.count }
            currentIndex = next
        } else {
            currentIndex = (currentIndex + 1) % tracks.count
        }
        if isPlaying { playCurrent() } else { onStateChange?() }
    }

    func prevTrack() {
        guard !tracks.isEmpty else { return }
        currentIndex = (currentIndex - 1 + tracks.count) % tracks.count
        if isPlaying { playCurrent() } else { onStateChange?() }
    }

    func addLocalFiles(_ urls: [URL]) {
        var existing = Set(tracks.compactMap { $0.url?.path })
        var addedFirst: Int?
        for u in urls where !existing.contains(u.path) {
            existing.insert(u.path)
            if addedFirst == nil { addedFirst = tracks.count }
            tracks.append(Track(title: u.deletingPathExtension().lastPathComponent,
                                subtitle: "本地音乐", url: u, isBuiltIn: false))
        }
        UserDefaults.standard.set(tracks.filter { !$0.isBuiltIn }.compactMap { $0.url?.path }, forKey: savedURLsKey)
        if let first = addedFirst {
            currentIndex = first
            playCurrent()
        } else {
            onStateChange?()
        }
    }

    func playCurrent() {
        guard !tracks.isEmpty, let url = currentTrack.url else {
            isPlaying = false
            onStateChange?()
            return
        }
        if let file = currentTrack.synth, !FileManager.default.fileExists(atPath: url.path) {
            // 首次播放：先在后台合成（约 1–2 秒），好了再接着播；顺便把本主题其余曲目也排队合成
            let idx = currentIndex
            filePlayer?.stop(); filePlayer = nil
            isPlaying = true; isSynthesizing = true
            onStateChange?()
            MusicSynth.ensure(file) { [weak self] u in
                guard let self = self else { return }
                self.isSynthesizing = false
                guard u != nil, self.isPlaying, self.currentIndex == idx else { self.onStateChange?(); return }
                self.playCurrent()
            }
            prewarm()
            return
        }
        isSynthesizing = false
        if let p = filePlayer, p.url == url, !p.isPlaying {
            p.volume = volume
            p.play()
            isPlaying = true
            onStateChange?()
            return
        }
        filePlayer?.stop()
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.delegate = self
            p.volume = volume
            p.prepareToPlay()
            filePlayer = p
            p.play()
            isPlaying = true
        } catch {
            isPlaying = false
        }
        onStateChange?()
    }

    /// 按播放顺序把本主题的其余曲目排队合成（串行、低优先级，只在用户开始听音乐后进行）
    private func prewarm() {
        let order = tracks.indices.map { (currentIndex + $0) % tracks.count }
        for i in order { if let f = tracks[i].synth { MusicSynth.ensure(f) } }
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self] in
            guard let self = self, self.isPlaying else { return }
            self.nextTrack()
        }
    }
}
