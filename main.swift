import Cocoa
import ServiceManagement

/// 日本語環境なら ja、それ以外は en を返す
let isJapanese = Locale.preferredLanguages.first?.hasPrefix("ja") ?? false
func L(_ ja: String, _ en: String) -> String { isJapanese ? ja : en }

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var tick: Timer?
    let endKey = "endTime"   // 0 = 無期限

    func applicationDidFinishLaunching(_ n: Notification) {
        menu.delegate = self
        item.menu = menu
        refresh()
        tick = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in self?.refresh() }
    }

    // MARK: 状態
    func sleepDisabled() -> Bool {
        
        run("/usr/bin/pmset", ["-g"]).range(of: #"SleepDisabled\s+1"#, options: .regularExpression) != nil
    }
    func battery() -> (pct: String, onAC: Bool) {
        let s = run("/usr/bin/pmset", ["-g", "batt"])
        let pct = s.range(of: #"\d+%"#, options: .regularExpression).map { String(s[$0]) } ?? "?"
        return (pct, s.contains("AC Power"))
    }
    var endTime: Date? {
        let t = UserDefaults.standard.double(forKey: endKey)
        return t > 0 ? Date(timeIntervalSince1970: t) : nil
    }
    func remaining() -> String? {
        guard let e = endTime else { return nil }
        let s = Int(e.timeIntervalSinceNow)
        if s <= 0 { return nil }
        return String(format: "%d:%02d", s / 3600, (s % 3600) / 60)
    }

    func refresh() {
        let on = sleepDisabled()
        let b = item.button!
        b.image = NSImage(systemSymbolName: on ? "cup.and.saucer.fill" : "moon.zzz",
                          accessibilityDescription: on ? L("スリープしない", "Awake") : L("通常", "Normal"))
        b.image?.isTemplate = true
        b.imagePosition = .imageLeading
        b.title = on ? " " + (remaining() ?? "∞") : ""
    }

    // MARK: メニュー
    func menuNeedsUpdate(_ m: NSMenu) {
        refresh()
        m.removeAllItems()
        let on = sleepDisabled()
        let bat = battery()
        let status: String
        if on {
            if let r = remaining(), let e = endTime {
                let f = DateFormatter(); f.dateFormat = "H:mm"
                status = L("閉じてもスリープしない（残り \(r)・\(f.string(from: e))まで）", "Awake with lid closed (\(r) left, until \(f.string(from: e)))")
            } else {
                status = L("閉じてもスリープしない（無期限）", "Awake with lid closed (indefinitely)")
            }
        } else {
            status = L("通常（閉じるとスリープ）", "Normal (sleeps when lid is closed)")
        }
        add(m, status, nil, enabled: false)
        add(m, L("バッテリー", "Battery") + " \(bat.pct) · " + (bat.onAC ? L("電源接続中", "On AC power") : L("⚠️ 充電器なし", "⚠️ Not charging")), nil, enabled: false)
        m.addItem(.separator())

        let header = NSMenuItem(title: L("閉じてもスリープしない", "Stay awake with lid closed"), action: nil, keyEquivalent: "")
        header.isEnabled = false
        m.addItem(header)
        for (title, sec) in [(L("30分", "30 minutes"), 1800), (L("1時間", "1 hour"), 3600), (L("2時間", "2 hours"), 7200), (L("4時間", "4 hours"), 14400), (L("8時間", "8 hours"), 28800), (L("無期限", "Indefinitely"), 0)] {
            let it = add(m, "   " + title, #selector(start(_:)))
            it.tag = sec
        }
        m.addItem(.separator())
        let stopItem = add(m, L("元に戻す（スリープする）", "Turn off (allow sleep)"), #selector(stop))
        stopItem.isEnabled = on
        m.addItem(.separator())
        let login = add(m, L("ログイン時に起動", "Launch at login"), #selector(toggleLogin))
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        add(m, L("終了", "Quit"), #selector(quit))
    }

    @discardableResult
    func add(_ m: NSMenu, _ t: String, _ a: Selector?, enabled: Bool = true) -> NSMenuItem {
        let it = NSMenuItem(title: t, action: a, keyEquivalent: "")
        it.target = self
        it.isEnabled = enabled
        m.addItem(it)
        return it
    }

    // MARK: 操作
    @objc func start(_ sender: NSMenuItem) {
        let sec = sender.tag
        guard admin("start \(sec)") else { return }
        UserDefaults.standard.set(sec > 0 ? Date().addingTimeInterval(Double(sec)).timeIntervalSince1970 : 0, forKey: endKey)
        refresh()
        if !battery().onAC {
            notify(L("充電器がつながっていません", "Not connected to power"), L("バッテリー \(battery().pct) のまま、閉じても動き続けます。", "Your Mac will keep running on battery (\(battery().pct)) with the lid closed."))
        }
    }
    @objc func stop() {
        guard admin("stop") else { return }
        UserDefaults.standard.set(0, forKey: endKey)
        refresh()
    }
    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch {
            notify(L("ログイン項目を変更できませんでした", "Could not change the login item"), error.localizedDescription)
        }
    }
    @objc func quit() { NSApp.terminate(nil) }

    // MARK: 補助
    func admin(_ args: String) -> Bool {
        guard let script = Bundle.main.path(forResource: "sleepguard", ofType: "sh") else { return false }
        let cmd = "/bin/sh '\(script)' \(args)"
        let esc = cmd.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        var err: NSDictionary?
        NSAppleScript(source: "do shell script \"\(esc)\" with administrator privileges")?.executeAndReturnError(&err)
        return err == nil
    }
    func notify(_ title: String, _ text: String) {
        let a = NSAlert(); a.messageText = title; a.informativeText = text
        NSApp.activate(ignoringOtherApps: true); a.runModal()
    }
    func run(_ path: String, _ args: [String]) -> String {
        let p = Process(); p.executableURL = URL(fileURLWithPath: path); p.arguments = args
        let pipe = Pipe(); p.standardOutput = pipe
        try? p.run(); p.waitUntilExit()
        return String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
