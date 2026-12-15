import Cocoa
import SpriteKit

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: OverlayWindow!
    var scene: SnowScene!
    var statusItem: NSStatusItem!
    var statusIconView: RotatingSnowflakeView?
    var settingsPanel: SettingsPanel?
    var globalClickMonitor: Any?
    var localEventMonitor: Any?
    var statsTimer: Timer?
    var fullscreenTimer: Timer?
    var idleTimer: Timer?
    let auroraSaver = AuroraScreensaverController()
    var hiddenForFullscreen = false
    var stopRequested = false
    var pauseGeneration = 0
    private var lastStatusClickT: TimeInterval = 0
    private var speedPreviewTimer: Timer?
    nonisolated static let loginLabel = "com.hugh.huaxia-seasons.login"

    // Dashboard controls
    private var statusBadgeLabel: NSTextField?
    private var statusDot: NSView?
    private var pausePill: PillButton?
    private var flakesStatChip: NSTextField?
    private var snowmenStatChip: NSTextField?
    private var tripsStatChip: NSTextField?

    private var winToggle: StripTogglePill?
    private var dockToggle: StripTogglePill?
    private var plowToggle: StripTogglePill?
    private var ballsToggle: StripTogglePill?

    private var trackTitleLabel: NSTextField?
    private var trackSubLabel: NSTextField?
    private var trackListStack: NSStackView?
    private var trackScroll: NSScrollView?
    private var trackRowViews: [PillButton] = []
    private var playPausePill: PillButton?
    private var shufflePill: PillButton?
    private var volumeSlider: FestiveSliderView?

    private var snowfallSlider: FestiveSliderView?
    private var snowfallBadge: NSTextField?
    private var flakeSizeSlider: FestiveSliderView?
    private var flakeSizeBadge: NSTextField?
    private var windSlider: FestiveSliderView?
    private var windBadge: NSTextField?
    private var driftSlider: FestiveSliderView?
    private var driftBadge: NSTextField?

    private var garlandSwitch: ToggleSwitchView?
    private var presetPills: [PresetPill] = []
    private var twinkleSlider: FestiveSliderView?
    private var twinkleBadge: NSTextField?

    private var jinglePill: PillButton?
    private var santaPill: PillButton?
    private var deerIntervalPills: [PillButton] = []
    private let reindeerOptions: [Int] = [1, 5, 10, 30]
    private var treeSwitch: ToggleSwitchView?
    private var treePlacementPills: [PillButton] = []
    private var buddySwitch: ToggleSwitchView?
    private var buddyHeaderLabel: NSTextField?
    private var buddyChips: [BuddyStepperChip] = []
    private var dockDropSwitch: ToggleSwitchView?

    private var plowStylePills: [PresetPill] = []
    private var plowPreviewPill: PillButton?
    private var plowSpeedSlider: FestiveSliderView?
    private var plowSpeedBadge: NSTextField?
    private var sweepIntervalPills: [PillButton] = []
    private let sweepOptions: [Int] = [1, 3, 5, 10]
    private var fullscreenSwitch: ToggleSwitchView?

    private var axPill: PillButton?
    private var decorPill: PillButton?
    private var decorAbovePill: PillButton?
    private var words: SeasonWords { Season.current.theme.words }
    private var tipLabel: NSTextField?
    private var batteryPill: PillButton?
    private var loginPill: PillButton?
    private var saverIdlePill: PillButton?

    nonisolated var loginPlistURL: URL {
        let dir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents", isDirectory: true)
        return dir.appendingPathComponent("\(AppDelegate.loginLabel).plist")
    }

    nonisolated func loginEnabled() -> Bool {
        FileManager.default.fileExists(atPath: loginPlistURL.path)
    }

    nonisolated func setLogin(_ on: Bool) {
        let fm = FileManager.default
        let plist = loginPlistURL
        if on {
            try? fm.createDirectory(at: plist.deletingLastPathComponent(), withIntermediateDirectories: true)
            var exe = Bundle.main.executablePath ?? ""
            if exe.hasPrefix("/Volumes/") {
                let sysAppExe = "/Applications/Mac新装.app/Contents/MacOS/FestiveMac"
                let userAppExe = fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications/Mac新装.app/Contents/MacOS/FestiveMac").path
                if fm.isExecutableFile(atPath: sysAppExe) { exe = sysAppExe }
                else if fm.isExecutableFile(atPath: userAppExe) { exe = userAppExe }
            }
            let xml = """
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
            <plist version="1.0">
            <dict>
            	<key>Label</key>
            	<string>\(AppDelegate.loginLabel)</string>
            	<key>ProgramArguments</key>
            	<array>
            		<string>\(xmlEscaped(exe))</string>
            	</array>
            	<key>RunAtLoad</key>
            	<true/>
            	<key>KeepAlive</key>
            	<false/>
            	<key>LimitLoadToSessionType</key>
            	<string>Aqua</string>
            </dict>
            </plist>
            """
            try? xml.write(to: plist, atomically: true, encoding: .utf8)
            launchctl(["enable", "gui/\(getuid())/\(AppDelegate.loginLabel)"])
            launchctl(["bootstrap", "gui/\(getuid())", plist.path])
        } else {
            launchctl(["disable", "gui/\(getuid())/\(AppDelegate.loginLabel)"])
            try? fm.removeItem(at: plist)
        }
    }

    nonisolated func xmlEscaped(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    nonisolated func launchctl(_ args: [String]) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        p.arguments = args
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        do { try p.run(); p.waitUntilExit() } catch {}
    }

    private func targetFrameRate() -> Int {
        if Cfg.saveBattery { return 30 }
        let screenFPS = NSScreen.screens.first?.maximumFramesPerSecond ?? 60
        return max(60, screenFPS)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 改名迁移：开机自启的配置若还指向旧版「华夏四季.app」或旧程序名 MacXinZhuang，改成当前程序路径
        if let exe = Bundle.main.executablePath, exe.hasPrefix("/Applications/"),
           let xml = try? String(contentsOf: loginPlistURL, encoding: .utf8), !xml.contains(xmlEscaped(exe)) {
            let fixed = xml.replacingOccurrences(of: "/Applications/华夏四季.app/Contents/MacOS/HuaxiaSeasons", with: xmlEscaped(exe))
                           .replacingOccurrences(of: "/Applications/Mac新装.app/Contents/MacOS/MacXinZhuang", with: xmlEscaped(exe))
            try? fixed.write(to: loginPlistURL, atomically: true, encoding: .utf8)
        }
        guard let screen = NSScreen.screens.first else { return }
        Cfg.load()
        window = OverlayWindow(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                               backing: .buffered, defer: false)
        window.hidesOnDeactivate = false
        window.becomesKeyOnlyIfNeeded = true
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.sharingType = Cfg.allowCapture ? .readOnly : .none      // 默认不出现在截图里；打开「可录屏」后可录制
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.statusWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]

        let view = OverlaySKView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.allowsTransparency = true
        view.preferredFramesPerSecond = targetFrameRate()
        view.ignoresSiblingOrder = true
        scene = SnowScene(size: screen.frame.size)
        scene.scaleMode = .resizeFill
        scene.onFullscreenChange = { [weak self] isFS in
            self?.handleFullscreenState(isFS)
        }
        scene.onDockStatusChange = { [weak self] in
            if self?.settingsShown == true { self?.refreshSettingsView() }
        }
        view.presentScene(scene)
        window.contentView = view
        window.setFrame(screen.frame, display: true)
        window.orderFrontRegardless()

        HolidayPlayer.shared.onStateChange = { [weak self] in
            if self?.settingsShown == true { self?.refreshMusicUI() }
        }

        setupStatusItem()
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)

        let ws = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.screensDidSleepNotification, NSWorkspace.sessionDidResignActiveNotification] {
            ws.addObserver(self, selector: #selector(suspendRendering), name: name, object: nil)
        }
        for name in [NSWorkspace.screensDidWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
            ws.addObserver(self, selector: #selector(resumeRendering), name: name, object: nil)
        }
        ws.addObserver(self, selector: #selector(spaceChanged),
                       name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { Wallpaper.apply() }       // 启动时按当前主题换上壁纸
        idleTimer = Timer.scheduledTimer(timeInterval: 5.0, target: self, selector: #selector(checkIdleScreensaver), userInfo: nil, repeats: true)
    }

    @objc func checkIdleScreensaver() {
        if Season.followsCalendar, !auroraSaver.isActive, Season.automatic() != Season.current { applySeason(Season.automatic(), auto: true) }
        guard Cfg.screensaverIdleSeconds > 0, !auroraSaver.isActive else { return }
        let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
        if idle >= Double(Cfg.screensaverIdleSeconds) {
            closeSettings()
            auroraSaver.start()
        }
    }

    /// 一键换季：场景、挂饰、伙伴、面板、音乐、菜单栏图标一起换装
    func applySeason(_ s: Season, auto: Bool) {
        let changed = s != Season.current
        Season.followsCalendar = auto
        Season.current = s
        Season.persist()
        Cfg.save()
        if changed {
            DispatchQueue.main.async { Wallpaper.apply(for: s) }
            scene.applySeason()
            HolidayPlayer.shared.reloadForSeason()
            statusIconView?.reloadSymbol()
        }
        rebuildPanelContent()
    }

    func rebuildPanelContent() {
        guard let p = settingsPanel else { return }
        let top = p.frame.maxY, midX = p.frame.midX
        let fit = fitPanel(p, buildSettingsView())
        p.setFrame(NSRect(x: round(midX - fit.width / 2), y: round(top - fit.height), width: fit.width, height: fit.height), display: true)
        p.invalidateShadow()
    }

    /// 屏幕放不下时（如 13 寸笔记本）整块面板可滚动
    private func fitPanel(_ p: NSPanel, _ content: NSView) -> NSSize {
        content.layoutSubtreeIfNeeded()
        let fit = content.fittingSize
        let room = ((statusItem?.button?.window?.screen ?? NSScreen.main)?.visibleFrame.height ?? 2000) - 12
        guard fit.height > room else { p.contentView = content; return fit }
        let sv = NSScrollView(frame: NSRect(x: 0, y: 0, width: fit.width, height: room))
        sv.drawsBackground = false
        sv.hasVerticalScroller = true
        sv.scrollerStyle = .overlay
        sv.wantsLayer = true; sv.layer?.cornerRadius = 17; sv.layer?.masksToBounds = true
        sv.documentView = content
        NSLayoutConstraint.activate([content.topAnchor.constraint(equalTo: sv.contentView.topAnchor), content.leadingAnchor.constraint(equalTo: sv.contentView.leadingAnchor)])
        p.contentView = sv
        sv.layoutSubtreeIfNeeded()
        content.scroll(NSPoint(x: 0, y: fit.height))
        return NSSize(width: fit.width, height: room)
    }

    @objc func pickSeasonFromMenu(_ item: NSMenuItem) {
        if item.tag < 0 { applySeason(Season.automatic(), auto: true) } else if let s = Season(rawValue: item.tag) { applySeason(s, auto: false) }
    }

    func applicationWillTerminate(_ notification: Notification) {
        Cfg.save()
        auroraSaver.stop()
        Stats.shared.flush()
    }

    @objc func spaceChanged() {
        scene.noteSpaceChange()
        scene.dockAcc = 1.0
        guard !scene.isPaused, !stopRequested, !hiddenForFullscreen else { return }
        window.orderFrontRegardless()
        (window.contentView as? SKView)?.isPaused = false
        refreshStatusTitle()
    }

    @objc func suspendRendering() {
        (window.contentView as? SKView)?.isPaused = true
    }

    @objc func resumeRendering() {
        guard !scene.isPaused, !stopRequested, !hiddenForFullscreen else { return }
        (window.contentView as? SKView)?.isPaused = false
        refreshStatusTitle()
    }

    func handleFullscreenState(_ isFullscreen: Bool) {
        if !Cfg.showOverFullscreen && isFullscreen && !stopRequested {
            guard !hiddenForFullscreen else { return }
            hiddenForFullscreen = true
            (window.contentView as? SKView)?.isPaused = true
            window.orderOut(nil)
            startFullscreenMonitor()
            refreshStatusTitle()
            if settingsShown { refreshSettingsView() }
        } else if (!isFullscreen || Cfg.showOverFullscreen) && hiddenForFullscreen {
            hiddenForFullscreen = false
            stopFullscreenMonitor()
            if !stopRequested {
                scene.isPaused = false
                (window.contentView as? SKView)?.isPaused = false
                window.orderFrontRegardless()
            }
            refreshStatusTitle()
            if settingsShown { refreshSettingsView() }
        }
    }

    func startFullscreenMonitor() {
        fullscreenTimer?.invalidate()
        fullscreenTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                let fs = self.detectFullscreenWindow()
                if !fs || Cfg.showOverFullscreen {
                    self.handleFullscreenState(fs)
                }
            }
        }
    }

    func stopFullscreenMonitor() {
        fullscreenTimer?.invalidate()
        fullscreenTimer = nil
    }

    func detectFullscreenWindow() -> Bool {
        let myDisplay = CGDisplayBounds(CGMainDisplayID())
        let myPID = getpid()
        let autoHideDock = DockTracker.isAutoHideEnabled()
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return false
        }
        var menuBarVisible = false
        var dockWindowOnScreen = false
        for w in info {
            guard let layerN = w[kCGWindowLayer as String] as? NSNumber,
                  let bd = w[kCGWindowBounds as String] as? NSDictionary,
                  let b = CGRect(dictionaryRepresentation: bd as CFDictionary) else { continue }
            let onscreen = (w[kCGWindowIsOnscreen as String] as? Bool) ?? true
            let alpha = (w[kCGWindowAlpha as String] as? NSNumber)?.doubleValue ?? 1
            let owner = (w[kCGWindowOwnerName as String] as? String) ?? ""
            let layer = layerN.intValue
            if onscreen && layer == 24 && alpha >= 0.5 && owner == "Window Server" && b.intersects(myDisplay) && b.minY <= myDisplay.minY + 2 {
                menuBarVisible = true
            } else if onscreen && layer == 20 && (owner == "Dock" || owner == "程序坞") && b.intersects(myDisplay) {
                dockWindowOnScreen = true
            }
        }
        let notchSafeTop = max(56.0, myDisplay.height * 0.055)
        for w in info {
            guard let layerN = w[kCGWindowLayer as String] as? NSNumber, layerN.intValue == 0,
                  let pidN = w[kCGWindowOwnerPID as String] as? NSNumber, pidN.int32Value != myPID,
                  let bd = w[kCGWindowBounds as String] as? NSDictionary,
                  let b = CGRect(dictionaryRepresentation: bd as CFDictionary) else { continue }
            if let onscreen = w[kCGWindowIsOnscreen as String] as? Bool, !onscreen { continue }
            let alpha = (w[kCGWindowAlpha as String] as? NSNumber)?.doubleValue ?? 1
            if alpha < 0.05 { continue }
            let reachesBottom = b.maxY >= myDisplay.maxY - 2.0
            let reachesTop = (b.minY - myDisplay.minY) <= notchSafeTop
            let isNativeFS = b.intersects(myDisplay) && b.width >= myDisplay.width * 0.99 && reachesBottom && reachesTop
                && (b.height >= myDisplay.height * 0.99 || !autoHideDock || !dockWindowOnScreen || !menuBarVisible)
            if isNativeFS {
                let app = NSRunningApplication(processIdentifier: pidN.int32Value)
                let bid = app?.bundleIdentifier ?? ""
                let owner = (w[kCGWindowOwnerName as String] as? String) ?? ""
                let isDesktopShell = ((bid == "com.apple.finder" || owner == "Finder" || owner == "访达") && menuBarVisible && dockWindowOnScreen)
                    || bid == "com.apple.dock" || bid.contains("wallpaper") || bid == "com.apple.WindowManager"
                    || bid == "com.apple.screencaptureui" || bid.lowercased().contains("quicklook")
                    || owner == "Dock" || owner == "程序坞" || owner == "Wallpaper"
                if !isDesktopShell && (app?.activationPolicy == .regular || app == nil) { return true }
            }
        }
        return false
    }

    // MARK: - 菜单栏图标与设置面板

    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: 26)
        if let btn = statusItem.button {
            btn.title = ""
            btn.target = self
            btn.action = #selector(statusClicked)
            btn.sendAction(on: [.leftMouseDown, .rightMouseDown])
            let icon = RotatingSnowflakeView(frame: btn.bounds)
            icon.autoresizingMask = [.width, .height]
            btn.addSubview(icon)
            statusIconView = icon
        }
        refreshStatusTitle()

        let content = buildSettingsView()
        content.layoutSubtreeIfNeeded()
        let size = content.fittingSize

        let p = SettingsPanel(contentRect: NSRect(origin: .zero, size: size),
                              styleMask: [.borderless, .nonactivatingPanel],
                              backing: .buffered, defer: false)
        p.isFloatingPanel = true
        p.becomesKeyOnlyIfNeeded = true
        p.level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + 1)
        p.hidesOnDeactivate = false
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.isReleasedWhenClosed = false
        p.animationBehavior = .none
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .transient]
        p.contentView = content
        settingsPanel = p
        installDismissMonitors()
    }

    var settingsShown: Bool { settingsPanel?.isVisible == true }

    func isPointOverSettings(_ pt: NSPoint) -> Bool {
        guard let p = settingsPanel, p.isVisible else { return false }
        return p.frame.contains(pt)
    }

    @objc func statusClicked() {
        let now = CACurrentMediaTime()
        let event = NSApp.currentEvent
        let isRightClick = event?.type == .rightMouseDown
        let isDoubleClick = (event?.clickCount ?? 1) >= 2 || (now - lastStatusClickT) < max(0.48, NSEvent.doubleClickInterval)
        if isRightClick || isDoubleClick {
            lastStatusClickT = 0
            closeSettings()
            showStatusQuickMenu()
            return
        }
        lastStatusClickT = now
        if settingsShown { closeSettings() } else { openSettings() }
    }

    func showStatusQuickMenu() {
        let menu = NSMenu()
        for s in Season.selectable {
            let it = NSMenuItem(title: "\(s.theme.icon)  \(s.theme.name)", action: #selector(pickSeasonFromMenu(_:)), keyEquivalent: "")
            it.tag = s.rawValue; it.target = self; it.state = s == Season.current ? .on : .off
            menu.addItem(it)
        }
        menu.addItem(.separator())
        let autoItem = NSMenuItem(title: "📅  跟随日历自动换装", action: #selector(pickSeasonFromMenu(_:)), keyEquivalent: "")
        autoItem.tag = -1; autoItem.target = self; autoItem.state = Season.followsCalendar ? .on : .off
        menu.addItem(autoItem)
        menu.addItem(.separator())
        let pauseItem = NSMenuItem(title: stopRequested ? "▶ 继续飘落" : "⏸ 暂停特效", action: #selector(togglePause), keyEquivalent: "")
        pauseItem.target = self
        menu.addItem(pauseItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "退出Mac新装", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let btn = self.statusItem.button else { return }
            self.statusItem.menu = menu
            btn.performClick(nil)
            self.statusItem.menu = nil
        }
    }

    func openSettings() {
        guard let p = settingsPanel, let button = statusItem.button, let bw = button.window else { return }
        refreshSettingsView()
        rebuildPanelContent()      // 节气倒计时与音乐列表保持最新
        let b = bw.convertToScreen(button.convert(button.bounds, to: nil))
        let screen = bw.screen ?? NSScreen.main
        let vis = screen?.visibleFrame ?? .zero
        let size = p.frame.size
        var x = b.midX - size.width / 2
        if vis.width > 0 { x = max(vis.minX + 6, min(x, vis.maxX - size.width - 6)) }
        var y = b.minY - 6 - size.height
        if vis.height > 0 { y = max(vis.minY + 6, y) }
        p.setFrameOrigin(NSPoint(x: round(x), y: round(y)))

        p.alphaValue = 1
        p.orderFrontRegardless()
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.statusItem.button?.highlight(self.settingsShown)
        }
        statsTimer?.invalidate()
        statsTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshStatsLabels()
            }
        }
    }

    func closeSettings() {
        statsTimer?.invalidate()
        statsTimer = nil
        statusItem.button?.highlight(false)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.statusItem.button?.highlight(self.settingsShown)
        }
        guard let p = settingsPanel, p.isVisible else { return }
        Cfg.save()
        p.orderOut(nil)
    }

    func installDismissMonitors() {
        removeDismissMonitors()
        let mouseDown: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        globalClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: mouseDown) { [weak self] _ in
            guard let self = self, self.settingsShown else { return }
            self.closeSettings()
        }
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: mouseDown) { [weak self] event in
            if let self = self, self.settingsShown, let w = event.window, w === self.window {
                self.closeSettings()
            }
            return event
        }
    }

    func removeDismissMonitors() {
        if let m = globalClickMonitor { NSEvent.removeMonitor(m); globalClickMonitor = nil }
        if let m = localEventMonitor { NSEvent.removeMonitor(m); localEventMonitor = nil }
    }

    // MARK: - 原创「暖夜圣诞」Bento 面板构建

    private func sliderRow(title: String, min: Double, max: Double, value: Double,
                           leftHint: String, rightHint: String,
                           symbol: String, colors: [NSColor], iconTint: NSColor,
                           centered: Bool = false, hasSnow: Bool = false,
                           onChange: @escaping (Double) -> Void) -> (NSView, FestiveSliderView, NSTextField) {
        let wrap = NSStackView()
        wrap.orientation = .vertical
        wrap.alignment = .leading
        wrap.spacing = 2.5
        wrap.translatesAutoresizingMaskIntoConstraints = false

        let top = NSStackView()
        top.orientation = .horizontal
        top.alignment = .centerY
        top.translatesAutoresizingMaskIntoConstraints = false
        let name = makeLabel(title, size: 11, weight: .semibold)
        let badge = makeLabel("", size: 9.5, weight: .semibold, color: colors.last ?? PanelTheme.accentGold)
        badge.alignment = .right
        badge.wantsLayer = true
        badge.layer?.backgroundColor = (colors.last ?? PanelTheme.accentGold).withAlphaComponent(0.18).cgColor
        badge.layer?.cornerRadius = 5
        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        top.addArrangedSubview(name)
        top.addArrangedSubview(spacer)
        top.addArrangedSubview(badge)

        let slider = FestiveSliderView(min: min, max: max, value: value, symbol: symbol,
                                       colors: colors, iconTint: iconTint,
                                       centered: centered, hasSnowInTrack: hasSnow)
        slider.onChange = onChange

        let hints = NSStackView()
        hints.orientation = .horizontal
        hints.translatesAutoresizingMaskIntoConstraints = false
        let lh = makeLabel(leftHint, size: 8.5, color: PanelTheme.subText)
        let rh = makeLabel(rightHint, size: 8.5, color: PanelTheme.subText)
        let hSpacer = NSView()
        hSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        hints.addArrangedSubview(lh)
        hints.addArrangedSubview(hSpacer)
        hints.addArrangedSubview(rh)

        wrap.addArrangedSubview(top)
        wrap.addArrangedSubview(slider)
        wrap.addArrangedSubview(hints)
        NSLayoutConstraint.activate([
            top.widthAnchor.constraint(equalTo: wrap.widthAnchor),
            slider.widthAnchor.constraint(equalTo: wrap.widthAnchor),
            hints.widthAnchor.constraint(equalTo: wrap.widthAnchor),
        ])
        return (wrap, slider, badge)
    }

    private func inlineStatChip(icon: String) -> (CardView, NSTextField) {
        let chip = CardView(radius: 9, bg: NSColor(calibratedWhite: 1, alpha: 0.06),
                            border: PanelTheme.accentGold.withAlphaComponent(0.18))
        let ic = makeLabel(icon, size: 10)
        let num = makeLabel("0", size: 10, weight: .bold)
        let row = NSStackView(views: [ic, num])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 4
        row.edgeInsets = NSEdgeInsets(top: 3, left: 6.5, bottom: 3, right: 7.5)
        row.translatesAutoresizingMaskIntoConstraints = false
        chip.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: chip.topAnchor),
            row.bottomAnchor.constraint(equalTo: chip.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: chip.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: chip.trailingAnchor),
        ])
        return (chip, num)
    }

    func buildSettingsView() -> NSView {
        let outer = PanelBackdropView(frame: .zero)
        let theme = Season.current.theme, w = theme.words, xmas = Season.current.isChristmas

        let root = NSStackView()
        root.orientation = .vertical
        root.alignment = .leading
        root.spacing = 8
        root.edgeInsets = NSEdgeInsets(top: 24, left: 13, bottom: 11, right: 13)
        root.translatesAutoresizingMaskIntoConstraints = false
        outer.addSubview(root)
        NSLayoutConstraint.activate([
            outer.widthAnchor.constraint(equalToConstant: 538),
            root.topAnchor.constraint(equalTo: outer.topAnchor),
            root.bottomAnchor.constraint(equalTo: outer.bottomAnchor),
            root.leadingAnchor.constraint(equalTo: outer.leadingAnchor),
            root.trailingAnchor.constraint(equalTo: outer.trailingAnchor),
        ])

        // 1. 顶部圣诞贺卡标题栏（标题 + 统计 + 暂停/继续 + 退出）
        let heroCard = CardView(radius: 12,
                                bg: Season.current.theme.hero,
                                border: PanelTheme.accentGold.withAlphaComponent(0.42))
        let heroRow = NSStackView()
        heroRow.orientation = .horizontal
        heroRow.alignment = .centerY
        heroRow.spacing = 8
        heroRow.edgeInsets = NSEdgeInsets(top: 8.5, left: 11, bottom: 8.5, right: 10)
        heroRow.translatesAutoresizingMaskIntoConstraints = false
        heroCard.addSubview(heroRow)
        NSLayoutConstraint.activate([
            heroRow.topAnchor.constraint(equalTo: heroCard.topAnchor),
            heroRow.bottomAnchor.constraint(equalTo: heroCard.bottomAnchor),
            heroRow.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor),
            heroRow.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor),
        ])

        let titleTf = makeLabel("\(theme.icon) Mac新装", size: 15.5, weight: .bold)
        let sDot = NSView()
        sDot.wantsLayer = true
        sDot.layer?.cornerRadius = 3.5
        sDot.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([sDot.widthAnchor.constraint(equalToConstant: 7), sDot.heightAnchor.constraint(equalToConstant: 7)])
        statusDot = sDot
        let sLbl = makeLabel(statusText, size: 10, weight: .medium, color: PanelTheme.subText)
        statusBadgeLabel = sLbl
        let statusLine = NSStackView(views: [sDot, sLbl])
        statusLine.orientation = .horizontal
        statusLine.alignment = .centerY
        statusLine.spacing = 5
        let titleCol = NSStackView(views: [titleTf, statusLine])
        titleCol.orientation = .vertical
        titleCol.alignment = .leading
        titleCol.spacing = 1.5

        let (c1, n1) = inlineStatChip(icon: Season.current.base == .winter || Season.current.base == .christmas ? "❄️" : theme.icon)
        let (c2, n2) = inlineStatChip(icon: w.figureIcon)
        let (c3, n3) = inlineStatChip(icon: "🚜")
        flakesStatChip = n1; snowmenStatChip = n2; tripsStatChip = n3
        let chipRow = NSStackView(views: [c1, c2, c3])
        chipRow.orientation = .horizontal
        chipRow.spacing = 5

        let pauseBtn = PillButton(title: "⏸ 暂停", size: 11, weight: .semibold,
                                  textColor: .white,
                                  bg: PanelTheme.accentRed.withAlphaComponent(0.92),
                                  activeBg: PanelTheme.accentMint.withAlphaComponent(0.92),
                                  radius: 13, height: 26)
        pauseBtn.onTap = { [weak self] in self?.togglePause() }
        pausePill = pauseBtn

        let quitBtn = PillButton(title: "✖", size: 11, weight: .bold,
                                 bg: NSColor(calibratedWhite: 1, alpha: 0.09),
                                 radius: 13, height: 26)
        quitBtn.onTap = { [weak self] in self?.quitApp() }

        let hSpacer = NSView()
        hSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        heroRow.addArrangedSubview(titleCol)
        heroRow.addArrangedSubview(chipRow)
        heroRow.addArrangedSubview(hSpacer)
        heroRow.addArrangedSubview(pauseBtn)
        heroRow.addArrangedSubview(quitBtn)
        root.addArrangedSubview(heroCard)
        heroCard.widthAnchor.constraint(equalTo: root.widthAnchor, constant: -26).isActive = true

        // 1.5 换主题：十二个节日 + 跟随日历（7 + 6，「跟随日历」占两格）
        let themes = Season.selectable
        var firstCell: NSView?, sameWidth: [NSView] = []
        for (r, row) in [Array(themes.prefix(7)), Array(themes.dropFirst(7))].enumerated() {
            let fr = NSStackView(); fr.orientation = .horizontal; fr.distribution = r == 0 ? .fillEqually : .fill; fr.spacing = 6
            for s in row {
                let b = PillButton(title: "\(s.theme.icon) \(s.theme.short)", size: 11.5, weight: .bold,
                                   bg: s.theme.hero.a(0.55), activeBg: s.theme.accent.a(0.40), radius: 10, height: 28)
                b.isSelectedState = s == Season.current
                b.toolTip = s.theme.name
                b.onTap = { [weak self] in DispatchQueue.main.async { self?.applySeason(s, auto: false) } }
                fr.addArrangedSubview(b)
                if r == 1 { sameWidth.append(b) } else if firstCell == nil { firstCell = b }
            }
            if r == 1 {
                let autoBtn = PillButton(title: "📅 跟随日历", size: 11, weight: .semibold,
                                         activeBg: PanelTheme.accentMint.withAlphaComponent(0.36), showDot: true, radius: 10, height: 28)
                autoBtn.isSelectedState = Season.followsCalendar
                autoBtn.toolTip = "按本地日历自动换装：每到一个节日换上它的主题，一直用到下一个节日"
                autoBtn.onTap = { [weak self] in
                    DispatchQueue.main.async { Season.followsCalendar ? self?.applySeason(Season.current, auto: false) : self?.applySeason(Season.automatic(), auto: true) }
                }
                fr.addArrangedSubview(autoBtn)
            }
            root.addArrangedSubview(fr)
            fr.widthAnchor.constraint(equalTo: root.widthAnchor, constant: -26).isActive = true
        }
        if let f = firstCell { for b in sameWidth { b.widthAnchor.constraint(equalTo: f.widthAnchor).isActive = true } }   // 第二行与第一行对齐

        // 2. 四列垂直对齐开关+动作条：每列上方是开关，正下方是对应动作
        let pairGrid = NSStackView()
        pairGrid.orientation = .horizontal
        pairGrid.distribution = .fillEqually
        pairGrid.spacing = 7

        func makePairColumn(_ toggle: StripTogglePill, _ actionBtn: ActionStripButton) -> NSStackView {
            let col = NSStackView(views: [toggle, actionBtn])
            col.orientation = .vertical
            col.alignment = .centerX
            col.spacing = 5
            toggle.widthAnchor.constraint(equalTo: col.widthAnchor).isActive = true
            actionBtn.widthAnchor.constraint(equalTo: col.widthAnchor).isActive = true
            return col
        }

        let winTog = StripTogglePill(icon: "🏠", title: "窗口\(w.pile)", accent: PanelTheme.accentCyan)
        winTog.onTap = { [weak self] in self?.toggleSnowOnWindows() }
        let wAct = ActionStripButton(icon: "💨", title: "摇落\(w.pile)", accent: PanelTheme.accentCyan)
        wAct.onTap = { [weak self] in self?.shakeItOffNow() }

        let dTog = StripTogglePill(icon: xmas ? "🏔️" : theme.icon, title: "Dock \(w.pile)", accent: PanelTheme.accentRed)
        dTog.onTap = { [weak self] in self?.toggleSnowOnDock() }
        let dAct = ActionStripButton(icon: w.burstIcon, title: w.burst, accent: PanelTheme.accentRed)
        dAct.onTap = { [weak self] in self?.snowBurstNow() }

        let pTog = StripTogglePill(icon: "🚜", title: "自动\(w.sweeping)", accent: PanelTheme.accentGold)
        pTog.onTap = { [weak self] in self?.toggleAutoClear() }
        let pAct = ActionStripButton(icon: "🚜", title: "立即\(w.sweeping)", accent: PanelTheme.accentGold)
        pAct.onTap = { [weak self] in self?.sweepNow() }

        let bTog = StripTogglePill(icon: w.figureIcon, title: xmas ? "雪球雪人" : "\(w.ball)互动", accent: PanelTheme.accentMint)
        bTog.onTap = { [weak self] in self?.toggleSnowballs() }
        let bAct = ActionStripButton(icon: w.figureIcon, title: "堆个\(w.figure)", accent: PanelTheme.accentMint)
        bAct.onTap = { [weak self] in self?.buildSnowmanNow() }

        winToggle = winTog; dockToggle = dTog; plowToggle = pTog; ballsToggle = bTog
        for col in [makePairColumn(winTog, wAct),
                    makePairColumn(dTog, dAct),
                    makePairColumn(pTog, pAct),
                    makePairColumn(bTog, bAct)] {
            pairGrid.addArrangedSubview(col)
        }
        root.addArrangedSubview(pairGrid)
        pairGrid.widthAnchor.constraint(equalTo: root.widthAnchor, constant: -26).isActive = true

        // 3. 双栏主体（左 248pt：圣诞八音盒 + 圣诞派对伙伴；右 253pt：天气微调 + 铲雪车 + 彩灯全屏）
        let columns = NSStackView()
        columns.orientation = .horizontal
        columns.alignment = .top
        columns.spacing = 9
        columns.translatesAutoresizingMaskIntoConstraints = false

        // --- 左栏 (248pt) ---
        let leftCol = NSStackView()
        leftCol.orientation = .vertical
        leftCol.alignment = .leading
        leftCol.spacing = 8
        leftCol.translatesAutoresizingMaskIntoConstraints = false
        leftCol.widthAnchor.constraint(equalToConstant: 248).isActive = true

        // 3.0 节气时令卡：当季小景 + 节气 / 节日倒计时（撑满左栏余量）
        let almanac = AlmanacCardView()
        leftCol.addArrangedSubview(almanac)
        almanac.widthAnchor.constraint(equalTo: leftCol.widthAnchor).isActive = true

        // 3A. 圣诞八音盒卡片（正版 CC-BY 圣诞音乐 + 鸣谢 + 本地导入）
        let musicCard = CardView()
        let musicStack = NSStackView()
        musicStack.orientation = .vertical
        musicStack.alignment = .leading
        musicStack.spacing = 7
        musicStack.edgeInsets = NSEdgeInsets(top: 9, left: 10, bottom: 9, right: 10)
        musicStack.translatesAutoresizingMaskIntoConstraints = false
        musicCard.addSubview(musicStack)
        NSLayoutConstraint.activate([
            musicStack.topAnchor.constraint(equalTo: musicCard.topAnchor),
            musicStack.bottomAnchor.constraint(equalTo: musicCard.bottomAnchor),
            musicStack.leadingAnchor.constraint(equalTo: musicCard.leadingAnchor),
            musicStack.trailingAnchor.constraint(equalTo: musicCard.trailingAnchor),
        ])

        let mHeader = NSStackView()
        mHeader.orientation = .horizontal
        mHeader.alignment = .centerY
        mHeader.spacing = 5
        let mTag = makeLabel("\(xmas ? "🎵 圣诞八音盒" : Season.current.isFestival ? "🎵 \(Season.current.theme.short)雅乐" : "🎵 四季雅乐") · \(HolidayPlayer.shared.tracks.count)首", size: 11, weight: .bold, color: PanelTheme.accentGold)
        let creditsBtn = PillButton(title: "鸣谢", size: 9.5, weight: .medium,
                                    bg: NSColor(calibratedWhite: 1, alpha: 0.06),
                                    radius: 8, height: 19)
        creditsBtn.onTap = { [weak self] in self?.showMusicCredits() }
        let addBtn = PillButton(title: "+ 本地", size: 9.5, weight: .semibold,
                                bg: PanelTheme.accentMint.withAlphaComponent(0.24),
                                radius: 8, height: 19)
        addBtn.onTap = { [weak self] in self?.importLocalMusic() }
        let mSp = NSView()
        mSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        mHeader.addArrangedSubview(mTag)
        mHeader.addArrangedSubview(mSp)
        mHeader.addArrangedSubview(creditsBtn)
        mHeader.addArrangedSubview(addBtn)
        musicStack.addArrangedSubview(mHeader)
        mHeader.widthAnchor.constraint(equalTo: musicStack.widthAnchor, constant: -20).isActive = true

        let tTitle = makeLabel("", size: 12, weight: .bold)
        let tSub = makeLabel("", size: 9.5, color: PanelTheme.subText)
        trackTitleLabel = tTitle
        trackSubLabel = tSub
        let tBox = NSStackView(views: [tTitle, tSub])
        tBox.orientation = .vertical
        tBox.alignment = .leading
        tBox.spacing = 1
        musicStack.addArrangedSubview(tBox)
        tTitle.widthAnchor.constraint(equalTo: musicStack.widthAnchor, constant: -20).isActive = true

        let listStack = NSStackView()
        listStack.orientation = .vertical
        listStack.alignment = .leading
        listStack.spacing = 3.5
        listStack.translatesAutoresizingMaskIntoConstraints = false
        trackListStack = listStack
        // 曲目多：固定显示约 5 行，其余滚动查看
        let listScroll = NSScrollView()
        listScroll.translatesAutoresizingMaskIntoConstraints = false
        listScroll.drawsBackground = false
        listScroll.hasVerticalScroller = true
        listScroll.scrollerStyle = .overlay
        listScroll.autohidesScrollers = true
        let flip = FlippedView()
        flip.translatesAutoresizingMaskIntoConstraints = false
        flip.addSubview(listStack)
        listScroll.documentView = flip
        NSLayoutConstraint.activate([
            listStack.topAnchor.constraint(equalTo: flip.topAnchor), listStack.bottomAnchor.constraint(equalTo: flip.bottomAnchor),
            listStack.leadingAnchor.constraint(equalTo: flip.leadingAnchor), listStack.trailingAnchor.constraint(equalTo: flip.trailingAnchor),
            flip.widthAnchor.constraint(equalTo: listScroll.contentView.widthAnchor),
            listScroll.heightAnchor.constraint(equalToConstant: 5 * 22 + 4 * 3.5),
        ])
        trackScroll = listScroll
        musicStack.addArrangedSubview(listScroll)
        listScroll.widthAnchor.constraint(equalTo: musicStack.widthAnchor, constant: -20).isActive = true
        rebuildTrackList()

        let controlsRow = NSStackView()
        controlsRow.orientation = .horizontal
        controlsRow.alignment = .centerY
        controlsRow.spacing = 7
        let prevBtn = PillButton(title: "⏮", size: 10.5, weight: .bold, radius: 12, height: 24)
        prevBtn.onTap = { HolidayPlayer.shared.prevTrack() }
        let playBtn = PillButton(title: "▶", size: 11.5, weight: .bold,
                                 textColor: NSColor(calibratedWhite: 0.08, alpha: 1.0),
                                 bg: PanelTheme.accentGold,
                                 activeBg: PanelTheme.accentMint,
                                 radius: 14, height: 28)
        playBtn.onTap = { HolidayPlayer.shared.togglePlay() }
        playPausePill = playBtn
        let nextBtn = PillButton(title: "⏭", size: 10.5, weight: .bold, radius: 12, height: 24)
        nextBtn.onTap = { HolidayPlayer.shared.nextTrack() }
        let shufBtn = PillButton(title: "🔀", size: 10.5, weight: .medium,
                                 activeBg: PanelTheme.accentMint.withAlphaComponent(0.35),
                                 radius: 12, height: 24)
        shufBtn.onTap = { [weak self] in self?.toggleShuffle() }
        shufflePill = shufBtn
        let cSpL = NSView()
        cSpL.setContentHuggingPriority(.defaultLow, for: .horizontal)
        let cSpR = NSView()
        cSpR.setContentHuggingPriority(.defaultLow, for: .horizontal)
        controlsRow.addArrangedSubview(cSpL)
        controlsRow.addArrangedSubview(prevBtn)
        controlsRow.addArrangedSubview(playBtn)
        controlsRow.addArrangedSubview(nextBtn)
        controlsRow.addArrangedSubview(shufBtn)
        controlsRow.addArrangedSubview(cSpR)
        musicStack.addArrangedSubview(controlsRow)
        controlsRow.widthAnchor.constraint(equalTo: musicStack.widthAnchor, constant: -20).isActive = true

        let volRow = NSStackView()
        volRow.orientation = .horizontal
        volRow.alignment = .centerY
        volRow.spacing = 6
        let volLo = makeLabel("🔈", size: 10, color: PanelTheme.subText)
        let volS = FestiveSliderView(min: 0, max: 1, value: Double(HolidayPlayer.shared.volume),
                                     symbol: "music.note",
                                     colors: [PanelTheme.accentAmber, PanelTheme.accentGold],
                                     iconTint: NSColor(calibratedRed: 0.25, green: 0.16, blue: 0.04, alpha: 1))
        volS.onChange = { v in HolidayPlayer.shared.volume = Float(v) }
        volumeSlider = volS
        let volHi = makeLabel("🔊", size: 10, color: PanelTheme.subText)
        volRow.addArrangedSubview(volLo)
        volRow.addArrangedSubview(volS)
        volRow.addArrangedSubview(volHi)
        musicStack.addArrangedSubview(volRow)
        volRow.widthAnchor.constraint(equalTo: musicStack.widthAnchor, constant: -20).isActive = true

        leftCol.addArrangedSubview(musicCard)
        musicCard.widthAnchor.constraint(equalTo: leftCol.widthAnchor).isActive = true

        // 3B. 圣诞伙伴与场景装饰卡片（驯鹿 + 圣诞老人驾车 + 圣诞树 + 6 位桌面宠伙伴）
        let partyCard = CardView()
        let partyStack = NSStackView()
        partyStack.orientation = .vertical
        partyStack.alignment = .leading
        partyStack.spacing = 6.0
        partyStack.edgeInsets = NSEdgeInsets(top: 8, left: 10, bottom: 8, right: 10)
        partyStack.translatesAutoresizingMaskIntoConstraints = false
        partyCard.addSubview(partyStack)
        NSLayoutConstraint.activate([
            partyStack.topAnchor.constraint(equalTo: partyCard.topAnchor),
            partyStack.bottomAnchor.constraint(equalTo: partyCard.bottomAnchor),
            partyStack.leadingAnchor.constraint(equalTo: partyCard.leadingAnchor),
            partyStack.trailingAnchor.constraint(equalTo: partyCard.trailingAnchor),
        ])
        let partyHeader = NSStackView()
        partyHeader.orientation = .horizontal
        partyHeader.alignment = .centerY
        let partyTag = makeLabel(xmas ? "🎅 圣诞伙伴与装饰" : "\(w.grandIcon) 伙伴与景致", size: 11, weight: .bold, color: PanelTheme.accentGold)
        let santaAutoBtn = PillButton(title: xmas ? "定时附带圣诞老人" : "定时\(w.grand)", size: 9.2, weight: .medium,
                                      activeBg: PanelTheme.accentRed.withAlphaComponent(0.38),
                                      showDot: true, radius: 8, height: 19)
        santaAutoBtn.onTap = { [weak self] in self?.toggleSantaWithReindeer() }
        santaPill = santaAutoBtn
        let phSp = NSView()
        phSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        partyHeader.addArrangedSubview(partyTag)
        partyHeader.addArrangedSubview(phSp)
        partyHeader.addArrangedSubview(santaAutoBtn)
        partyStack.addArrangedSubview(partyHeader)
        partyHeader.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        let deerTop = NSStackView()
        deerTop.orientation = .horizontal
        deerTop.spacing = 4.5
        deerTop.alignment = .centerY
        let summonSantaBtn = PillButton(title: "\(w.grandIcon) \(w.grand)", size: 10, weight: .semibold,
                                        bg: PanelTheme.accentRed.withAlphaComponent(0.85),
                                        radius: 10, height: 23)
        summonSantaBtn.onTap = { [weak self] in self?.summonSantaNow() }
        let flyBtn = PillButton(title: "\(w.smallIcon) \(xmas ? "放飞" : w.small)", size: 10, weight: .semibold,
                                bg: NSColor(calibratedWhite: 1, alpha: 0.10),
                                radius: 10, height: 23)
        flyBtn.onTap = { [weak self] in self?.flyNow() }
        let jingleBtn = PillButton(title: xmas ? "🔔 铃" : "🔔 琴", size: 10, weight: .medium,
                                   activeBg: PanelTheme.accentGold.withAlphaComponent(0.35),
                                   showDot: true, radius: 10, height: 23)
        jingleBtn.onTap = { [weak self] in self?.toggleJingle() }
        jinglePill = jingleBtn
        let dSpacer = NSView()
        dSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        deerTop.addArrangedSubview(summonSantaBtn)
        deerTop.addArrangedSubview(flyBtn)
        deerTop.addArrangedSubview(dSpacer)
        deerTop.addArrangedSubview(jingleBtn)
        partyStack.addArrangedSubview(deerTop)
        deerTop.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        let intervalRow = NSStackView()
        intervalRow.orientation = .horizontal
        intervalRow.spacing = 4
        intervalRow.alignment = .centerY
        let intLbl = makeLabel("飞过间隔", size: 9.5, color: PanelTheme.subText)
        intLbl.setContentHuggingPriority(.required, for: .horizontal)
        intervalRow.addArrangedSubview(intLbl)
        let intPillsRow = NSStackView()
        intPillsRow.orientation = .horizontal
        intPillsRow.distribution = .fillEqually
        intPillsRow.spacing = 4
        deerIntervalPills.removeAll()
        for (idx, mins) in reindeerOptions.enumerated() {
            let p = PillButton(title: "\(mins)分", size: 9.5, weight: .medium,
                               bg: NSColor(calibratedWhite: 1, alpha: 0.05),
                               activeBg: PanelTheme.accentCyan.withAlphaComponent(0.42),
                               radius: 7, height: 19)
            p.onTap = { [weak self] in self?.selectReindeerInterval(idx) }
            intPillsRow.addArrangedSubview(p)
            deerIntervalPills.append(p)
        }
        intervalRow.addArrangedSubview(intPillsRow)
        partyStack.addArrangedSubview(intervalRow)
        intervalRow.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        // 圣诞树开关 + 增加/逐一清除按钮 + 位置选项（Dock / 底部 / 全部）
        let treeTopRow = NSStackView()
        treeTopRow.orientation = .horizontal
        treeTopRow.alignment = .centerY
        treeTopRow.spacing = 4
        let treeLbl = makeLabel("\(w.treeIcon) \(w.tree)", size: 10.5, weight: .semibold)
        let addTreeBtn = PillButton(title: "+ 一株", size: 9, weight: .semibold,
                                    bg: PanelTheme.accentMint.withAlphaComponent(0.28),
                                    radius: 7, height: 19)
        addTreeBtn.onTap = { [weak self] in self?.addTreeNow() }
        let clearTreeBtn = PillButton(title: "清除", size: 9, weight: .medium,
                                      bg: PanelTheme.accentRed.withAlphaComponent(0.26),
                                      radius: 7, height: 19)
        clearTreeBtn.onTap = { [weak self] in self?.clearTreesNow() }
        let tSp = NSView()
        tSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        let tSw = ToggleSwitchView()
        tSw.onTint = PanelTheme.accentMint
        tSw.isOn = Cfg.christmasTreesEnabled
        tSw.onTap = { [weak self] in self?.toggleChristmasTrees() }
        treeSwitch = tSw
        treeTopRow.addArrangedSubview(treeLbl)
        treeTopRow.addArrangedSubview(tSp)
        treeTopRow.addArrangedSubview(addTreeBtn)
        treeTopRow.addArrangedSubview(clearTreeBtn)
        treeTopRow.addArrangedSubview(tSw)
        partyStack.addArrangedSubview(treeTopRow)
        treeTopRow.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        let treePosRow = NSStackView()
        treePosRow.orientation = .horizontal
        treePosRow.spacing = 4
        treePosRow.alignment = .centerY
        let posLbl = makeLabel("摆放位置", size: 9.5, color: PanelTheme.subText)
        posLbl.setContentHuggingPriority(.required, for: .horizontal)
        treePosRow.addArrangedSubview(posLbl)
        let treePillsRow = NSStackView()
        treePillsRow.orientation = .horizontal
        treePillsRow.distribution = .fillEqually
        treePillsRow.spacing = 4
        treePlacementPills.removeAll()
        for (idx, label) in ["Dock", "底部", "全部"].enumerated() {
            let p = PillButton(title: label, size: 9.5, weight: .medium,
                               bg: NSColor(calibratedWhite: 1, alpha: 0.05),
                               activeBg: PanelTheme.accentMint.withAlphaComponent(0.45),
                               radius: 7, height: 19)
            p.onTap = { [weak self] in self?.selectChristmasTreePlacement(idx) }
            treePillsRow.addArrangedSubview(p)
            treePlacementPills.append(p)
        }
        treePosRow.addArrangedSubview(treePillsRow)
        partyStack.addArrangedSubview(treePosRow)
        treePosRow.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        // 圣诞伙伴团总开关 + 6 位角色自由留/加增减胶囊（点 − 移出 / 点中切留去 / 点 + 增员）
        let pupRow = NSStackView()
        pupRow.orientation = .horizontal
        pupRow.alignment = .centerY
        pupRow.spacing = 6
        let totalB = Cfg.buddyCounts.reduce(0, +)
        let pupT1 = makeLabel("🐾 \(w.buddies)（\(totalB)位）", size: 10.5, weight: .semibold)
        buddyHeaderLabel = pupT1
        let pupT2 = makeLabel("点 −/+ 选留加，拖拽甩飞开伞/吸侧壁", size: 8.5, color: PanelTheme.subText)
        let pupTextCol = NSStackView(views: [pupT1, pupT2])
        pupTextCol.orientation = .vertical
        pupTextCol.alignment = .leading
        pupTextCol.spacing = 1
        let pupSw = ToggleSwitchView()
        pupSw.onTint = PanelTheme.accentGold
        pupSw.isOn = Cfg.dockBuddyEnabled
        pupSw.onTap = { [weak self] in self?.toggleDockBuddy() }
        buddySwitch = pupSw
        let pupSp = NSView()
        pupSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        pupRow.addArrangedSubview(pupTextCol)
        pupRow.addArrangedSubview(pupSp)
        pupRow.addArrangedSubview(pupSw)
        partyStack.addArrangedSubview(pupRow)
        pupRow.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        let buddyRowsStack = NSStackView()
        buddyRowsStack.orientation = .vertical
        buddyRowsStack.spacing = 4
        buddyRowsStack.alignment = .leading
        buddyChips.removeAll()
        let kinds: [SnowScene.BuddyKind] = [.puppy, .penguin, .reindeer, .gingerbread, .polarBear, .elf]
        let buddyGroups = [Array(kinds[0..<3]), Array(kinds[3..<6])]
        for group in buddyGroups {
            let row = NSStackView()
            row.orientation = .horizontal
            row.distribution = .fillEqually
            row.spacing = 4
            for kind in group {
                let cnt = Cfg.buddyCounts.indices.contains(kind.rawValue) ? Cfg.buddyCounts[kind.rawValue] : 1
                let chip = BuddyStepperChip(icon: theme.buddyIcons[kind.rawValue], count: cnt)
                chip.toolTip = theme.buddyNames[kind.rawValue]
                chip.onDelta = { [weak self] delta in self?.adjustBuddy(kind, delta: delta) }
                row.addArrangedSubview(chip)
                buddyChips.append(chip)
            }
            buddyRowsStack.addArrangedSubview(row)
            row.widthAnchor.constraint(equalTo: buddyRowsStack.widthAnchor).isActive = true
        }
        partyStack.addArrangedSubview(buddyRowsStack)
        defer { refreshDecorPills() }
        func decorBtn(_ t: String, _ tip: String, dot: Bool = true, _ tap: @escaping () -> Void) -> PillButton {
            let b = PillButton(title: t, size: 9.5, weight: .medium, bg: NSColor(calibratedWhite: 1, alpha: dot ? 0.05 : 0.12),
                               activeBg: PanelTheme.accentGold.withAlphaComponent(0.34), showDot: dot, radius: 8, height: 21)
            b.toolTip = tip; b.onTap = tap
            return b
        }
        let dp = decorBtn(xmas ? "冬青" : "景致", "屏幕四角的花枝、荷塘、圆月、灯笼") { [weak self] in Cfg.decorEnabled.toggle(); self?.applyDecor() }
        let da = decorBtn("置顶", "景致浮在窗口上方；关闭时，窗口盖住的景致会自动淡出") { [weak self] in Cfg.decorAboveWindows.toggle(); self?.applyDecor() }
        decorPill = dp; decorAbovePill = da
        let decorRow = NSStackView(views: [dp, da])
        decorRow.orientation = .horizontal
        decorRow.distribution = .fillEqually
        decorRow.spacing = 4
        partyStack.addArrangedSubview(decorRow)
        decorRow.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true
        buddyRowsStack.widthAnchor.constraint(equalTo: partyStack.widthAnchor, constant: -20).isActive = true

        leftCol.addArrangedSubview(partyCard)
        partyCard.widthAnchor.constraint(equalTo: leftCol.widthAnchor).isActive = true

        // --- 右栏 (253pt)：天气微调 + 铲雪车样式速度 + 顶部彩灯/全屏 ---
        let rightCol = NSStackView()
        rightCol.orientation = .vertical
        rightCol.alignment = .leading
        rightCol.spacing = 8
        rightCol.translatesAutoresizingMaskIntoConstraints = false
        rightCol.widthAnchor.constraint(equalToConstant: 253).isActive = true

        let weatherCard = CardView()
        let weatherStack = NSStackView()
        weatherStack.orientation = .vertical
        weatherStack.alignment = .leading
        weatherStack.spacing = 6.5
        weatherStack.edgeInsets = NSEdgeInsets(top: 9, left: 10, bottom: 9, right: 10)
        weatherStack.translatesAutoresizingMaskIntoConstraints = false
        weatherCard.addSubview(weatherStack)
        NSLayoutConstraint.activate([
            weatherStack.topAnchor.constraint(equalTo: weatherCard.topAnchor),
            weatherStack.bottomAnchor.constraint(equalTo: weatherCard.bottomAnchor),
            weatherStack.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor),
            weatherStack.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor),
        ])
        weatherStack.addArrangedSubview(makeLabel("\(w.burstIcon) \(xmas ? "天气" : "飘落")微调", size: 11, weight: .bold, color: PanelTheme.accentGold))

        let (sfRow, sfSlider, sfBadge) = sliderRow(
            title: "\(w.fall)强度", min: 40, max: 950, value: Double(Cfg.targetFlakes),
            leftHint: w.levels[0], rightHint: w.levels[4],
            symbol: theme.symbol,
            colors: Season.current.isSnowy ? [C(0.36, 0.68, 0.90), C(0.78, 0.90, 0.98)] : [theme.pileShade.a(1), theme.pileBody.a(1)],
            iconTint: NSColor(calibratedRed: 0.14, green: 0.34, blue: 0.68, alpha: 1),
            hasSnow: true
        ) { [weak self] v in self?.applySnowfall(v) }
        snowfallSlider = sfSlider; snowfallBadge = sfBadge
        weatherStack.addArrangedSubview(sfRow)

        let (fszRow, fszSlider, fszBadge) = sliderRow(
            title: "\(w.fall)大小", min: 0.55, max: 1.65, value: Double(Cfg.flakeSizeScale),
            leftHint: w.sizes[0], rightHint: w.sizes[4],
            symbol: "circle.hexagongrid.fill",
            colors: [PanelTheme.accentViolet, PanelTheme.accentCyan],
            iconTint: NSColor(calibratedRed: 0.22, green: 0.26, blue: 0.64, alpha: 1)
        ) { [weak self] v in self?.applyFlakeSize(v) }
        flakeSizeSlider = fszSlider; flakeSizeBadge = fszBadge
        weatherStack.addArrangedSubview(fszRow)

        let (wdRow, wdSlider, wdBadge) = sliderRow(
            title: "风力风向", min: -1.0, max: 1.0, value: Double(Cfg.windBias),
            leftHint: "← 左风", rightHint: "右风 →",
            symbol: "wind",
            colors: [PanelTheme.accentMint, PanelTheme.accentCyan],
            iconTint: NSColor(calibratedRed: 0.08, green: 0.42, blue: 0.52, alpha: 1),
            centered: true
        ) { [weak self] v in self?.applyWind(v) }
        windSlider = wdSlider; windBadge = wdBadge
        weatherStack.addArrangedSubview(wdRow)

        let (ddRow, ddSlider, ddBadge) = sliderRow(
            title: "\(w.pile)厚度", min: 10, max: 48, value: Double(Cfg.driftDepth),
            leftHint: w.depth.0, rightHint: w.depth.1,
            symbol: "mountain.2.fill",
            colors: Season.current.isSnowy ? [C(0.62, 0.80, 0.96), .white] : [theme.pileBody.a(1), theme.glint],
            iconTint: NSColor(calibratedRed: 0.14, green: 0.30, blue: 0.60, alpha: 1)
        ) { [weak self] v in self?.applyDrift(v) }
        driftSlider = ddSlider; driftBadge = ddBadge
        weatherStack.addArrangedSubview(ddRow)

        for r in [sfRow, fszRow, wdRow, ddRow] {
            r.widthAnchor.constraint(equalTo: weatherStack.widthAnchor, constant: -20).isActive = true
        }
        rightCol.addArrangedSubview(weatherCard)
        weatherCard.widthAnchor.constraint(equalTo: rightCol.widthAnchor).isActive = true

        // 铲雪小推车自定义卡片（4 款圣诞涂装 + 推车速度 + 清扫间隔）
        let plowCard = CardView()
        let plowStack = NSStackView()
        plowStack.orientation = .vertical
        plowStack.alignment = .leading
        plowStack.spacing = 6.5
        plowStack.edgeInsets = NSEdgeInsets(top: 9, left: 10, bottom: 9, right: 10)
        plowStack.translatesAutoresizingMaskIntoConstraints = false
        plowCard.addSubview(plowStack)
        NSLayoutConstraint.activate([
            plowStack.topAnchor.constraint(equalTo: plowCard.topAnchor),
            plowStack.bottomAnchor.constraint(equalTo: plowCard.bottomAnchor),
            plowStack.leadingAnchor.constraint(equalTo: plowCard.leadingAnchor),
            plowStack.trailingAnchor.constraint(equalTo: plowCard.trailingAnchor),
        ])
        let plowHeader = NSStackView()
        plowHeader.orientation = .horizontal
        plowHeader.alignment = .centerY
        let plowTitle = makeLabel("🚜 \(w.sweeper)涂装与速度", size: 11, weight: .bold, color: PanelTheme.accentGold)
        let previewBtn = PillButton(title: "调配实时出车", size: 9.2, weight: .medium,
                                    activeBg: PanelTheme.accentMint.withAlphaComponent(0.28),
                                    showDot: true, radius: 8, height: 19)
        previewBtn.onTap = { [weak self] in self?.togglePlowLivePreview() }
        plowPreviewPill = previewBtn
        let plSp = NSView()
        plSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        plowHeader.addArrangedSubview(plowTitle)
        plowHeader.addArrangedSubview(plSp)
        plowHeader.addArrangedSubview(previewBtn)
        plowStack.addArrangedSubview(plowHeader)
        plowHeader.widthAnchor.constraint(equalTo: plowStack.widthAnchor, constant: -20).isActive = true

        let plowStylesRow = NSStackView()
        plowStylesRow.orientation = .horizontal
        plowStylesRow.distribution = .fillEqually
        plowStylesRow.spacing = 5
        let plowAccents = [PanelTheme.accentGold, PanelTheme.accentRed, PanelTheme.accentMint, PanelTheme.accentCyan]
        let plowDefs = (0..<4).map { (theme.plowNames[$0], [theme.plowColors[$0].0, theme.plowColors[$0].1, theme.plowColors[$0].2], plowAccents[$0]) }
        plowStylePills.removeAll()
        for (idx, item) in plowDefs.enumerated() {
            let p = PresetPill(title: item.0, dots: item.1, activeColor: item.2)
            p.onTap = { [weak self] in self?.selectPlowStyle(idx) }
            plowStylesRow.addArrangedSubview(p)
            plowStylePills.append(p)
        }
        plowStack.addArrangedSubview(plowStylesRow)
        plowStylesRow.widthAnchor.constraint(equalTo: plowStack.widthAnchor, constant: -20).isActive = true

        let (psRow, psSlider, psBadge) = sliderRow(
            title: "推车速度", min: 0.5, max: 2.2, value: Double(Cfg.plowSpeedScale),
            leftHint: "悠闲", rightHint: "疾风",
            symbol: {
                if #available(macOS 14.0, *) { return "gauge.with.dots.needle.67percent" }
                return "speedometer"
            }(),
            colors: [PanelTheme.accentRed, PanelTheme.accentGold],
            iconTint: NSColor(calibratedRed: 0.55, green: 0.16, blue: 0.10, alpha: 1)
        ) { [weak self] v in self?.applyPlowSpeed(v) }
        plowSpeedSlider = psSlider; plowSpeedBadge = psBadge
        plowStack.addArrangedSubview(psRow)
        psRow.widthAnchor.constraint(equalTo: plowStack.widthAnchor, constant: -20).isActive = true

        let sweepRow = NSStackView()
        sweepRow.orientation = .horizontal
        sweepRow.spacing = 4
        sweepRow.alignment = .centerY
        let swLbl = makeLabel("自动间隔", size: 9.5, color: PanelTheme.subText)
        swLbl.setContentHuggingPriority(.required, for: .horizontal)
        sweepRow.addArrangedSubview(swLbl)
        let swPillsRow = NSStackView()
        swPillsRow.orientation = .horizontal
        swPillsRow.distribution = .fillEqually
        swPillsRow.spacing = 4
        sweepIntervalPills.removeAll()
        for (idx, mins) in sweepOptions.enumerated() {
            let p = PillButton(title: "\(mins)分", size: 9.5, weight: .medium,
                               bg: NSColor(calibratedWhite: 1, alpha: 0.05),
                               activeBg: PanelTheme.accentGold.withAlphaComponent(0.45),
                               radius: 7, height: 19)
            p.onTap = { [weak self] in self?.selectSweepInterval(idx) }
            swPillsRow.addArrangedSubview(p)
            sweepIntervalPills.append(p)
        }
        sweepRow.addArrangedSubview(swPillsRow)
        plowStack.addArrangedSubview(sweepRow)
        sweepRow.widthAnchor.constraint(equalTo: plowStack.widthAnchor, constant: -20).isActive = true

        rightCol.addArrangedSubview(plowCard)
        plowCard.widthAnchor.constraint(equalTo: rightCol.widthAnchor).isActive = true

        // 顶部彩灯 + 全屏设置卡片
        let garlandCard = CardView()
        let garlandStack = NSStackView()
        garlandStack.orientation = .vertical
        garlandStack.alignment = .leading
        garlandStack.spacing = 6.5
        garlandStack.edgeInsets = NSEdgeInsets(top: 9, left: 10, bottom: 9, right: 10)
        garlandStack.translatesAutoresizingMaskIntoConstraints = false
        garlandCard.addSubview(garlandStack)
        NSLayoutConstraint.activate([
            garlandStack.topAnchor.constraint(equalTo: garlandCard.topAnchor),
            garlandStack.bottomAnchor.constraint(equalTo: garlandCard.bottomAnchor),
            garlandStack.leadingAnchor.constraint(equalTo: garlandCard.leadingAnchor),
            garlandStack.trailingAnchor.constraint(equalTo: garlandCard.trailingAnchor),
        ])

        let gHeader = NSStackView()
        gHeader.orientation = .horizontal
        gHeader.alignment = .centerY
        let gTitle = makeLabel("✨ \(w.garland)", size: 11, weight: .bold, color: PanelTheme.accentGold)
        let gSpacer = NSView()
        gSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        let gSwitch = ToggleSwitchView()
        gSwitch.onTint = PanelTheme.accentGold
        gSwitch.isOn = Cfg.garlandsEnabled
        gSwitch.onTap = { [weak self] in self?.toggleGarlands() }
        garlandSwitch = gSwitch
        gHeader.addArrangedSubview(gTitle)
        gHeader.addArrangedSubview(gSpacer)
        gHeader.addArrangedSubview(gSwitch)
        garlandStack.addArrangedSubview(gHeader)
        gHeader.widthAnchor.constraint(equalTo: garlandStack.widthAnchor, constant: -20).isActive = true

        let presetsRow = NSStackView()
        presetsRow.orientation = .horizontal
        presetsRow.distribution = .fillEqually
        presetsRow.spacing = 5
        let presetDefs = (0..<4).map { (theme.garlandNames[$0], theme.garlandPalettes[$0]) }
        presetPills.removeAll()
        for (idx, item) in presetDefs.enumerated() {
            let pill = PresetPill(title: item.0, dots: item.1, activeColor: PanelTheme.accentCyan)
            pill.onTap = { [weak self] in self?.selectGarlandPreset(idx) }
            presetsRow.addArrangedSubview(pill)
            presetPills.append(pill)
        }
        garlandStack.addArrangedSubview(presetsRow)
        presetsRow.widthAnchor.constraint(equalTo: garlandStack.widthAnchor, constant: -20).isActive = true

        let (twRow, twSlider, twBadge) = sliderRow(
            title: "闪烁频率", min: 0.0, max: 1.0, value: Double(Cfg.garlandTwinkle),
            leftHint: "慢呼吸", rightHint: "派对",
            symbol: "sparkles",
            colors: [NSColor(calibratedRed: 0.98, green: 0.52, blue: 0.24, alpha: 1), PanelTheme.accentGold],
            iconTint: NSColor(calibratedRed: 0.55, green: 0.24, blue: 0.04, alpha: 1)
        ) { [weak self] v in self?.applyTwinkle(v) }
        twinkleSlider = twSlider; twinkleBadge = twBadge
        garlandStack.addArrangedSubview(twRow)
        twRow.widthAnchor.constraint(equalTo: garlandStack.widthAnchor, constant: -20).isActive = true

        let fsRow = NSStackView()
        fsRow.orientation = .horizontal
        fsRow.alignment = .centerY
        fsRow.spacing = 6
        let fsT1 = makeLabel("🎬 全屏上方飘落", size: 10.5, weight: .semibold)
        let fsT2 = makeLabel("关掉看视频更省电", size: 8.5, color: PanelTheme.subText)
        let fsTextCol = NSStackView(views: [fsT1, fsT2])
        fsTextCol.orientation = .vertical
        fsTextCol.alignment = .leading
        fsTextCol.spacing = 0.5
        let fsSw = ToggleSwitchView()
        fsSw.onTint = PanelTheme.accentCyan
        fsSw.isOn = Cfg.showOverFullscreen
        fsSw.onTap = { [weak self] in self?.toggleShowOverFullscreen() }
        fullscreenSwitch = fsSw
        let fsSp = NSView()
        fsSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        fsRow.addArrangedSubview(fsTextCol)
        fsRow.addArrangedSubview(fsSp)
        fsRow.addArrangedSubview(fsSw)
        garlandStack.addArrangedSubview(fsRow)
        fsRow.widthAnchor.constraint(equalTo: garlandStack.widthAnchor, constant: -20).isActive = true

        // Dock 放大是否震落积雪与雪球开关（默认关闭，防止鼠标轻触 Dock 误震落雪球）
        let ddDockRow = NSStackView()
        ddDockRow.orientation = .horizontal
        ddDockRow.alignment = .centerY
        ddDockRow.spacing = 6
        let ddt1 = makeLabel("🧲 Dock 放大震落\(w.pile)", size: 10.5, weight: .semibold)
        let ddt2 = makeLabel("关闭后触碰 Dock 不掉\(w.ball)", size: 8.5, color: PanelTheme.subText)
        let ddCol = NSStackView(views: [ddt1, ddt2])
        ddCol.orientation = .vertical
        ddCol.alignment = .leading
        ddCol.spacing = 0.5
        let ddSw = ToggleSwitchView()
        ddSw.onTint = PanelTheme.accentViolet
        ddSw.isOn = Cfg.dockHoverDropSnow
        ddSw.onTap = { [weak self] in self?.toggleDockHoverDropSnow() }
        dockDropSwitch = ddSw
        let ddSp = NSView()
        ddSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        ddDockRow.addArrangedSubview(ddCol)
        ddDockRow.addArrangedSubview(ddSp)
        ddDockRow.addArrangedSubview(ddSw)
        garlandStack.addArrangedSubview(ddDockRow)
        ddDockRow.widthAnchor.constraint(equalTo: garlandStack.widthAnchor, constant: -20).isActive = true

        rightCol.addArrangedSubview(garlandCard)
        garlandCard.widthAnchor.constraint(equalTo: rightCol.widthAnchor).isActive = true

        columns.addArrangedSubview(leftCol)
        columns.addArrangedSubview(rightCol)
        leftCol.bottomAnchor.constraint(equalTo: rightCol.bottomAnchor).isActive = true
        for c in [musicCard, partyCard, weatherCard, plowCard, garlandCard] {
            let st = c.subviews[0] as! NSStackView
            st.setHuggingPriority(.required, for: .vertical)
        }
        listStack.setHuggingPriority(.required, for: .vertical)
        root.addArrangedSubview(columns)

        // 4. 底栏（省电模式 + 开机自启 + 辅助功能精确贴合 Dock 提示）
        let footer = NSStackView()
        footer.orientation = .horizontal
        footer.alignment = .centerY
        footer.spacing = 7
        let batBtn = PillButton(title: "🍃 省电", size: 10, weight: .medium,
                                activeBg: PanelTheme.accentMint.withAlphaComponent(0.32),
                                showDot: true, radius: 12, height: 23)
        batBtn.onTap = { [weak self] in self?.toggleSaveBattery() }
        batteryPill = batBtn

        let logBtn = PillButton(title: "⏻ 自启", size: 10, weight: .medium,
                                activeBg: PanelTheme.accentMint.withAlphaComponent(0.32),
                                showDot: true, radius: 12, height: 23)
        logBtn.onTap = { [weak self] in self?.toggleLogin() }
        loginPill = logBtn

        let saverBtn = PillButton(title: "\(theme.icon) 屏保", size: 10, weight: .semibold,
                                  bg: PanelTheme.accentViolet.withAlphaComponent(0.34),
                                  radius: 12, height: 23)
        saverBtn.onTap = { [weak self] in self?.startAuroraScreensaverNow() }
        saverBtn.toolTip = "立即进入「\(w.saver)」"

        let idleBtn = PillButton(title: "⏱ 关", size: 9.5, weight: .medium,
                                 activeBg: PanelTheme.accentCyan.withAlphaComponent(0.32),
                                 showDot: true, radius: 12, height: 23)
        idleBtn.onTap = { [weak self] in self?.cycleScreensaverIdle() }
        saverIdlePill = idleBtn

        let axBtn = PillButton(title: "🎯 Dock 授权", size: 10, weight: .semibold,
                               textColor: NSColor(calibratedWhite: 0.08, alpha: 1.0),
                               bg: PanelTheme.accentGold.withAlphaComponent(0.95),
                               activeBg: PanelTheme.accentMint.withAlphaComponent(0.26),
                               showDot: true, radius: 12, height: 23)
        axBtn.onTap = { [weak self] in
            guard let self = self else { return }
            if self.scene.dockTracker.refreshTrust() {
                self.scene.dockAcc = 1.0
                self.refreshSettingsView()
            } else {
                self.scene.dockTracker.requestTrustAndOpenSettings()
                self.closeSettings()
            }
        }
        axBtn.toolTip = "授权辅助功能后，积雪与伙伴能精确贴合 Dock 的外形"
        axPill = axBtn

        let tipTf = makeLabel("拖动\(w.ball)叠三层可成\(w.figure)", size: 9.5, color: PanelTheme.subText)
        tipLabel = tipTf

        let fSp = NSView()
        fSp.setContentHuggingPriority(.defaultLow, for: .horizontal)
        footer.addArrangedSubview(batBtn)
        footer.addArrangedSubview(logBtn)
        footer.addArrangedSubview(saverBtn)
        footer.addArrangedSubview(idleBtn)
        let wpBtn = PillButton(title: "🖼 壁纸", size: 10, weight: .medium,
                               activeBg: PanelTheme.accentMint.withAlphaComponent(0.32), showDot: true, radius: 12, height: 23)
        wpBtn.isSelectedState = Cfg.wallpaperSync
        wpBtn.toolTip = "换主题时同步更换桌面壁纸；关闭后还原为原来的壁纸"
        wpBtn.onTap = { [weak wpBtn] in
            Cfg.wallpaperSync.toggle(); Cfg.save(); wpBtn?.isSelectedState = Cfg.wallpaperSync
            if Cfg.wallpaperSync { Wallpaper.apply() } else { Wallpaper.restore() }
        }
        footer.addArrangedSubview(wpBtn)
        let capBtn = PillButton(title: "🎬 录屏", size: 10, weight: .medium,
                                activeBg: PanelTheme.accentMint.withAlphaComponent(0.32), showDot: true, radius: 12, height: 23)
        capBtn.isSelectedState = Cfg.allowCapture
        capBtn.toolTip = "打开后，系统截屏和录屏（⌘⇧5、QuickTime、OBS 等）能拍到桌面特效；平时建议关闭"
        capBtn.onTap = { [weak self, weak capBtn] in
            Cfg.allowCapture.toggle(); Cfg.save(); capBtn?.isSelectedState = Cfg.allowCapture
            self?.window.sharingType = Cfg.allowCapture ? .readOnly : .none
        }
        footer.addArrangedSubview(capBtn)
        footer.addArrangedSubview(fSp)
        footer.toolTip = tipTf.stringValue                                   // 提示文字挪到悬停提示，底栏给开关留位置
        footer.addArrangedSubview(axBtn)
        for v in footer.arrangedSubviews where v !== fSp { v.setContentCompressionResistancePriority(.required, for: .horizontal) }   // 开关文字不被挤成省略号
        root.addArrangedSubview(footer)
        footer.widthAnchor.constraint(equalTo: root.widthAnchor, constant: -26).isActive = true

        // 覆盖全屏面板的透明雪点星尘与飘雪层（透传鼠标，不遮挡点击，让整张面板充满冬日氛围）
        let snowOverlay = PanelSnowOverlayView(frame: .zero)
        outer.addSubview(snowOverlay)
        NSLayoutConstraint.activate([
            snowOverlay.topAnchor.constraint(equalTo: outer.topAnchor),
            snowOverlay.bottomAnchor.constraint(equalTo: outer.bottomAnchor),
            snowOverlay.leadingAnchor.constraint(equalTo: outer.leadingAnchor),
            snowOverlay.trailingAnchor.constraint(equalTo: outer.trailingAnchor),
        ])

        refreshSettingsView()
        return outer
    }

    private var statusText: String { "\(words.raining) · \(Almanac.currentTerm().name)" }

    // MARK: - 控件状态同步

    func refreshSettingsView() {
        if stopRequested {
            statusBadgeLabel?.stringValue = "已暂停"
            statusDot?.layer?.backgroundColor = NSColor.systemGray.cgColor
            pausePill?.setTitle("▶ 继续")
            pausePill?.isSelectedState = true
        } else if hiddenForFullscreen {
            statusBadgeLabel?.stringValue = "全屏省电中"
            statusDot?.layer?.backgroundColor = PanelTheme.accentGold.cgColor
            pausePill?.setTitle("⏸ 暂停")
            pausePill?.isSelectedState = false
        } else {
            statusBadgeLabel?.stringValue = statusText
            statusDot?.layer?.backgroundColor = PanelTheme.accentMint.cgColor
            pausePill?.setTitle("⏸ 暂停")
            pausePill?.isSelectedState = false
        }

        winToggle?.isOn = Cfg.snowOnWindows
        dockToggle?.isOn = Cfg.snowOnDock
        plowToggle?.isOn = Cfg.autoClear
        ballsToggle?.isOn = Cfg.snowballsEnabled

        snowfallSlider?.doubleValue = Double(Cfg.targetFlakes)
        snowfallBadge?.stringValue = " \(snowfallLabel(Cfg.targetFlakes)) "

        flakeSizeSlider?.doubleValue = Double(Cfg.flakeSizeScale)
        flakeSizeBadge?.stringValue = " \(flakeSizeLabel(Cfg.flakeSizeScale)) "

        windSlider?.doubleValue = Double(Cfg.windBias)
        windBadge?.stringValue = " \(windLabel(Cfg.windBias)) "

        driftSlider?.doubleValue = Double(Cfg.driftDepth)
        driftBadge?.stringValue = " \(Int(round(Cfg.driftDepth))) pt "

        for (idx, pill) in plowStylePills.enumerated() {
            pill.isSelectedState = (idx == Cfg.plowStyle)
        }
        plowPreviewPill?.isSelectedState = Cfg.plowLivePreview
        plowSpeedSlider?.doubleValue = Double(Cfg.plowSpeedScale)
        plowSpeedBadge?.stringValue = String(format: " %.1fx ", Cfg.plowSpeedScale)

        garlandSwitch?.isOn = Cfg.garlandsEnabled
        for (idx, pill) in presetPills.enumerated() {
            pill.isSelectedState = (idx == Cfg.garlandPreset)
        }
        twinkleSlider?.doubleValue = Double(Cfg.garlandTwinkle)
        twinkleBadge?.stringValue = " \(twinkleLabel(Cfg.garlandTwinkle)) "

        jinglePill?.isSelectedState = Cfg.jingle
        santaPill?.isSelectedState = Cfg.santaWithReindeer
        for (idx, pill) in sweepIntervalPills.enumerated() {
            pill.isSelectedState = (CGFloat(sweepOptions[idx] * 60) == Cfg.sweepInterval)
        }
        for (idx, pill) in deerIntervalPills.enumerated() {
            pill.isSelectedState = (CGFloat(reindeerOptions[idx] * 60) == Cfg.reindeerInterval)
        }
        treeSwitch?.isOn = Cfg.christmasTreesEnabled
        for (idx, pill) in treePlacementPills.enumerated() {
            pill.isSelectedState = (idx == Cfg.christmasTreePlacement)
        }
        buddySwitch?.isOn = Cfg.dockBuddyEnabled
        refreshBuddyUI()
        dockDropSwitch?.isOn = Cfg.dockHoverDropSnow
        fullscreenSwitch?.isOn = Cfg.showOverFullscreen

        let trusted = scene.dockTracker.refreshTrust()
        let needDockAX = (Cfg.snowOnDock || Cfg.christmasTreesEnabled || Cfg.dockBuddyEnabled)
        axPill?.isHidden = !needDockAX
        tipLabel?.isHidden = needDockAX
        if trusted || !scene.dockIsEstimated {
            axPill?.setTitle("✅ Dock")
            axPill?.setTextColor(PanelTheme.titleText)
            axPill?.isSelectedState = true
        } else {
            axPill?.setTitle("🎯 Dock 授权")
            axPill?.setTextColor(NSColor(calibratedWhite: 0.08, alpha: 1.0))
            axPill?.isSelectedState = false
        }

        batteryPill?.isSelectedState = Cfg.saveBattery
        loginPill?.isSelectedState = loginEnabled()
        saverIdlePill?.setTitle(idleLabel(Cfg.screensaverIdleSeconds))
        saverIdlePill?.isSelectedState = Cfg.screensaverIdleSeconds > 0
        refreshMusicUI()
        refreshStatsLabels()
    }

    func rebuildTrackList() {
        guard let stack = trackListStack else { return }
        for v in stack.arrangedSubviews {
            stack.removeArrangedSubview(v)
            v.removeFromSuperview()
        }
        trackRowViews.removeAll()
        let tracks = HolidayPlayer.shared.tracks
        for idx in tracks.indices {
            let t = tracks[idx]
            let row = PillButton(title: "\(idx + 1). \(t.title)", size: 10.5, weight: .medium,
                                 bg: NSColor(calibratedWhite: 1, alpha: 0.04),
                                 activeBg: PanelTheme.accentCyan.withAlphaComponent(0.24),
                                 showDot: true, radius: 7, height: 22)
            row.onTap = { HolidayPlayer.shared.playTrack(at: idx) }
            stack.addArrangedSubview(row)
            row.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
            trackRowViews.append(row)
        }
    }

    func refreshMusicUI() {
        let p = HolidayPlayer.shared
        let track = p.currentTrack
        trackTitleLabel?.stringValue = track.title
        trackSubLabel?.stringValue = p.isSynthesizing ? "正在本机合成… · \(track.subtitle)" : p.isPlaying ? "正在播放 · \(track.subtitle)" : track.subtitle
        playPausePill?.setTitle(p.isPlaying ? "⏸" : "▶")
        playPausePill?.isSelectedState = p.isPlaying
        shufflePill?.isSelectedState = p.isShuffle
        volumeSlider?.doubleValue = Double(p.volume)
        if trackRowViews.count != p.tracks.count {
            rebuildTrackList()
        }
        for (idx, row) in trackRowViews.enumerated() where p.tracks.indices.contains(idx) {
            row.setTitle("\(idx + 1). \(p.tracks[idx].title)")
            row.isSelectedState = (idx == p.currentIndex)
        }
        if trackRowViews.indices.contains(p.currentIndex), let sv = trackScroll, let doc = sv.documentView {
            sv.layoutSubtreeIfNeeded()
            let row = trackRowViews[p.currentIndex]
            let r = row.convert(row.bounds, to: doc), clip = sv.contentView.bounds
            if r.minY < clip.minY || r.maxY > clip.maxY {
                let y = max(0, min(r.midY - clip.height / 2, doc.frame.height - clip.height))   // 文档是翻转坐标，0 即顶部
                sv.contentView.scroll(to: NSPoint(x: 0, y: y))
                sv.reflectScrolledClipView(sv.contentView)
            }
        }
    }

    func refreshStatsLabels() {
        let fmt = NumberFormatter()
        fmt.numberStyle = .decimal
        flakesStatChip?.stringValue = fmt.string(from: NSNumber(value: Stats.shared.flakesToday)) ?? "\(Stats.shared.flakesToday)"
        snowmenStatChip?.stringValue = fmt.string(from: NSNumber(value: Stats.shared.snowmenBuilt)) ?? "\(Stats.shared.snowmenBuilt)"
        tripsStatChip?.stringValue = fmt.string(from: NSNumber(value: Stats.shared.plowTrips)) ?? "\(Stats.shared.plowTrips)"
    }

    private func snowfallLabel(_ n: Int) -> String {
        switch n {
        case ..<140: return words.levels[0]
        case ..<280: return words.levels[1]
        case ..<460: return words.levels[2]
        case ..<700: return words.levels[3]
        default: return words.levels[4]
        }
    }

    private func flakeSizeLabel(_ s: CGFloat) -> String {
        switch s {
        case ..<0.75: return words.sizes[0]
        case ..<0.95: return words.sizes[1]
        case ..<1.18: return words.sizes[2]
        case ..<1.42: return words.sizes[3]
        default: return words.sizes[4]
        }
    }

    private func windLabel(_ w: CGFloat) -> String {
        if abs(w) < 0.08 { return "无风" }
        let dir = w < 0 ? "左风" : "右风"
        return abs(w) > 0.55 ? "强\(dir)" : dir
    }

    private func twinkleLabel(_ t: CGFloat) -> String {
        switch t {
        case ..<0.25: return "慢呼吸"
        case ..<0.55: return "微暖"
        case ..<0.80: return "欢快"
        default: return "派对"
        }
    }

    // MARK: - 交互动作

    private func refreshDecorPills() {
        decorPill?.isSelectedState = Cfg.decorEnabled
        decorAbovePill?.isSelectedState = Cfg.decorAboveWindows
    }

    func applyDecor() {
        scene.rebuildDecor()
        refreshDecorPills()
    }

    func applySnowfall(_ v: Double) {
        let oldSpeed = Cfg.fallSpeed
        Cfg.targetFlakes = Int(round(v))
        snowfallBadge?.stringValue = " \(snowfallLabel(Cfg.targetFlakes)) "
        scene.rescaleFlakeSpeeds(from: oldSpeed, to: Cfg.fallSpeed)
    }

    func applyFlakeSize(_ v: Double) {
        Cfg.flakeSizeScale = CGFloat(v)
        flakeSizeBadge?.stringValue = " \(flakeSizeLabel(Cfg.flakeSizeScale)) "
    }

    func applyWind(_ raw: Double) {
        var v = CGFloat(raw)
        if abs(v) < 0.05 { v = 0; windSlider?.doubleValue = 0 }
        Cfg.windBias = v
        windBadge?.stringValue = " \(windLabel(v)) "
    }

    func applyDrift(_ v: Double) {
        Cfg.driftDepth = CGFloat(round(v))
        driftBadge?.stringValue = " \(Int(Cfg.driftDepth)) pt "
        scene.syncDriftDepth()
    }

    func applyTwinkle(_ v: Double) {
        Cfg.garlandTwinkle = CGFloat(v)
        twinkleBadge?.stringValue = " \(twinkleLabel(Cfg.garlandTwinkle)) "
    }

    func applyPlowSpeed(_ v: Double) {
        Cfg.plowSpeedScale = CGFloat(v)
        plowSpeedBadge?.stringValue = String(format: " %.1fx ", Cfg.plowSpeedScale)
        if Cfg.plowLivePreview && !scene.isPaused {
            scene.updatePlowSpeedLive(spawnIfIdle: false)
            speedPreviewTimer?.invalidate()
            speedPreviewTimer = Timer.scheduledTimer(withTimeInterval: 0.32, repeats: false) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self = self, Cfg.plowLivePreview, !self.scene.isPaused else { return }
                    self.scene.updatePlowSpeedLive(spawnIfIdle: true)
                    self.refreshStatsLabels()
                }
            }
        }
    }

    func addTreeNow() {
        guard !scene.isPaused else { return }
        scene.addExtraTree()
        treeSwitch?.isOn = true
    }

    func clearTreesNow() {
        scene.clearTreesOneByOne()
    }

    func toggleDockHoverDropSnow() {
        Cfg.dockHoverDropSnow.toggle()
        dockDropSwitch?.isOn = Cfg.dockHoverDropSnow
    }

    func startAuroraScreensaverNow() {
        closeSettings()
        auroraSaver.start()
    }

    private func idleLabel(_ sec: Int) -> String {
        if sec <= 0 { return "⏱ 关" }
        return sec < 60 ? "⏱ \(sec)秒" : "⏱ \(sec / 60)分"
    }

    func cycleScreensaverIdle() {
        let options = [0, 30, 60, 180, 300, 600]
        let idx = options.firstIndex(of: Cfg.screensaverIdleSeconds) ?? 0
        Cfg.screensaverIdleSeconds = options[(idx + 1) % options.count]
        saverIdlePill?.setTitle(idleLabel(Cfg.screensaverIdleSeconds))
        saverIdlePill?.isSelectedState = Cfg.screensaverIdleSeconds > 0
    }

    func selectPlowStyle(_ idx: Int) {
        Cfg.plowStyle = max(0, min(3, idx))
        for (i, pill) in plowStylePills.enumerated() { pill.isSelectedState = (i == Cfg.plowStyle) }
        if Cfg.plowLivePreview && !scene.isPaused {
            scene.previewPlowStyle()
            refreshStatsLabels()
        }
    }

    func togglePlowLivePreview() {
        Cfg.plowLivePreview.toggle()
        plowPreviewPill?.isSelectedState = Cfg.plowLivePreview
    }

    func toggleSantaWithReindeer() {
        Cfg.santaWithReindeer.toggle()
        santaPill?.isSelectedState = Cfg.santaWithReindeer
    }

    func toggleChristmasTrees() {
        Cfg.christmasTreesEnabled.toggle()
        treeSwitch?.isOn = Cfg.christmasTreesEnabled
        scene.setChristmasTrees(Cfg.christmasTreesEnabled, placement: Cfg.christmasTreePlacement)
    }

    func selectChristmasTreePlacement(_ idx: Int) {
        Cfg.christmasTreePlacement = max(0, min(2, idx))
        if !Cfg.christmasTreesEnabled {
            Cfg.christmasTreesEnabled = true
            treeSwitch?.isOn = true
        }
        for (i, pill) in treePlacementPills.enumerated() {
            pill.isSelectedState = (i == Cfg.christmasTreePlacement)
        }
        scene.setChristmasTrees(Cfg.christmasTreesEnabled, placement: Cfg.christmasTreePlacement)
    }

    func refreshBuddyUI() {
        let activeTotal = Cfg.dockBuddyEnabled ? Cfg.buddyCounts.reduce(0, +) : 0
        buddyHeaderLabel?.stringValue = "🐾 \(words.buddies)（\(activeTotal)位）"
        buddySwitch?.isOn = Cfg.dockBuddyEnabled
        for (idx, chip) in buddyChips.enumerated() where Cfg.buddyCounts.indices.contains(idx) {
            chip.count = Cfg.dockBuddyEnabled ? Cfg.buddyCounts[idx] : 0
        }
    }

    func adjustBuddy(_ kind: SnowScene.BuddyKind, delta: Int) {
        if delta < -1 {
            // 中间一键清零该角色
            let cur = Cfg.buddyCounts[kind.rawValue]
            for _ in 0..<cur { scene.adjustBuddyCount(kind: kind, delta: -1) }
        } else {
            scene.adjustBuddyCount(kind: kind, delta: delta)
        }
        refreshBuddyUI()
    }

    func toggleDockBuddy() {
        Cfg.dockBuddyEnabled.toggle()
        scene.setDockBuddyEnabled(Cfg.dockBuddyEnabled)
        refreshBuddyUI()
    }

    private func activateApp() {
        if #available(macOS 14.0, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    func showMusicCredits() {
        closeSettings()
        let alert = NSAlert()
        alert.messageText = "内置曲目与开源鸣谢"
        alert.informativeText = HolidayPlayer.creditsText
        alert.addButton(withTitle: "好的")
        activateApp()
        alert.runModal()
    }

    func toggleShuffle() {
        HolidayPlayer.shared.isShuffle.toggle()
        shufflePill?.isSelectedState = HolidayPlayer.shared.isShuffle
    }

    func importLocalMusic() {
        closeSettings()
        let panel = NSOpenPanel()
        panel.title = "选择本地歌曲（MP3 / M4A / WAV）"
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.mp3, .mpeg4Audio, .wav, .aiff, .audio]
        activateApp()
        panel.begin { res in
            if res == .OK && !panel.urls.isEmpty {
                HolidayPlayer.shared.addLocalFiles(panel.urls)
            }
        }
    }

    func toggleGarlands() {
        Cfg.garlandsEnabled.toggle()
        garlandSwitch?.isOn = Cfg.garlandsEnabled
        scene.rebuildGarlands()
    }

    func selectGarlandPreset(_ idx: Int) {
        Cfg.garlandPreset = idx
        if !Cfg.garlandsEnabled {
            Cfg.garlandsEnabled = true
            garlandSwitch?.isOn = true
        }
        for (i, pill) in presetPills.enumerated() { pill.isSelectedState = (i == idx) }
        scene.rebuildGarlands()
    }

    func toggleSnowOnWindows() {
        let next = !Cfg.snowOnWindows
        scene.setSnowOnWindows(next)
        winToggle?.isOn = next
    }

    func toggleSnowOnDock() {
        let next = !Cfg.snowOnDock
        scene.setSnowOnDock(next)
        dockToggle?.isOn = next
        refreshSettingsView()
    }

    func toggleAutoClear() {
        Cfg.autoClear.toggle()
        plowToggle?.isOn = Cfg.autoClear
    }

    func toggleSnowballs() {
        Cfg.snowballsEnabled.toggle()
        ballsToggle?.isOn = Cfg.snowballsEnabled
    }

    func buildSnowmanNow() {
        guard !scene.isPaused else { return }
        scene.buildRandomSnowman()
        refreshStatsLabels()
    }

    func shakeItOffNow() {
        guard !scene.isPaused else { return }
        scene.shakeItOff()
    }

    func snowBurstNow() {
        guard !scene.isPaused else { return }
        scene.snowBurst()
    }

    func selectSweepInterval(_ idx: Int) {
        guard sweepOptions.indices.contains(idx) else { return }
        Cfg.sweepInterval = CGFloat(sweepOptions[idx] * 60)
        for (i, pill) in sweepIntervalPills.enumerated() { pill.isSelectedState = (i == idx) }
    }

    func selectReindeerInterval(_ idx: Int) {
        guard reindeerOptions.indices.contains(idx) else { return }
        Cfg.reindeerInterval = CGFloat(reindeerOptions[idx] * 60)
        for (i, pill) in deerIntervalPills.enumerated() { pill.isSelectedState = (i == idx) }
    }

    func toggleShowOverFullscreen() {
        Cfg.showOverFullscreen.toggle()
        fullscreenSwitch?.isOn = Cfg.showOverFullscreen
        handleFullscreenState(scene.hasFullscreenApp)
    }

    func toggleSaveBattery() {
        Cfg.saveBattery.toggle()
        batteryPill?.isSelectedState = Cfg.saveBattery
        (window.contentView as? SKView)?.preferredFramesPerSecond = targetFrameRate()
    }

    @objc func quitApp() {
        Stats.shared.flush()
        closeSettings()
        NSApp.terminate(nil)
    }

    @objc func toggleLogin() {
        let on = !loginEnabled()
        loginPill?.isSelectedState = on
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            self.setLogin(on)
            DispatchQueue.main.async {
                self.loginPill?.isSelectedState = self.loginEnabled()
            }
        }
    }

    func refreshStatusTitle() {
        let spinning = !stopRequested && !hiddenForFullscreen
        statusIconView?.setSpinning(spinning, dimmed: stopRequested)
    }

    @objc func togglePause() {
        pauseGeneration += 1
        let generation = pauseGeneration
        if !scene.isPaused && !stopRequested {
            stopRequested = true
            scene.snowfallEnabled = false
            scene.clearAll()
            (window.contentView as? SKView)?.isPaused = false
            refreshStatusTitle()
            refreshSettingsView()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
                guard let self = self,
                      self.pauseGeneration == generation,
                      self.stopRequested else { return }
                self.scene.clearAll()
                self.scene.isPaused = true
                (self.window.contentView as? SKView)?.isPaused = true
                self.window.orderOut(nil)
            }
        } else {
            stopRequested = false
            hiddenForFullscreen = false
            stopFullscreenMonitor()
            scene.clearAll()
            scene.snowfallEnabled = true
            scene.isPaused = false
            (window.contentView as? SKView)?.isPaused = false
            window.orderFrontRegardless()
            refreshStatusTitle()
            refreshSettingsView()
        }
    }

    @objc func sweepNow() {
        guard !scene.isPaused, !scene.cleanupActive else { return }
        scene.startCleanup(force: true)
        refreshStatsLabels()
    }

    @objc func flyNow() {
        guard !scene.isPaused else { return }
        scene.startReindeer()
    }

    @objc func summonSantaNow() {
        guard !scene.isPaused else { return }
        scene.startReindeer(forceWithSanta: true)
    }

    @objc func toggleJingle() {
        Cfg.jingle.toggle()
        jinglePill?.isSelectedState = Cfg.jingle
    }

    @objc func screensChanged() {
        guard let screen = NSScreen.screens.first else { return }
        window.setFrame(screen.frame, display: true)
        (window.contentView as? SKView)?.preferredFramesPerSecond = targetFrameRate()
    }
}
