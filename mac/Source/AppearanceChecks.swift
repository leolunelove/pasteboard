import AppKit

func appearanceSettingsTest(directory: URL) throws {
    let suite = "PasteboardAppearanceCheck." + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    let previousAppearance = NSApp.appearance
    let previousMenu = NSApp.mainMenu
    let previousWindowsMenu = NSApp.windowsMenu
    defer {
        defaults.removePersistentDomain(forName: suite)
        NSApp.appearance = previousAppearance
        NSApp.mainMenu = previousMenu
        NSApp.windowsMenu = previousWindowsMenu
    }
    try check(PasteboardAppearance.saved(in: defaults) == .dark)
    defaults.set("light", forKey: PasteboardAppearance.defaultsKey)
    try check(PasteboardAppearance.saved(in: defaults) == .light)
    defaults.set("system", forKey: PasteboardAppearance.defaultsKey)
    try check(PasteboardAppearance.saved(in: defaults) == .system)
    defaults.set("unrecognized", forKey: PasteboardAppearance.defaultsKey)
    try check(PasteboardAppearance.saved(in: defaults) == .dark)
    let settings = SettingsWindowController(selected: .dark)
    defer { settings.close() }
    var changes: [PasteboardAppearance] = []
    settings.onChange = {
        changes.append($0)
        $0.select(in: defaults)
    }
    settings.window?.contentView?.layoutSubtreeIfNeeded()
    try check(settings.choices.allSatisfy { $0.bounds.height >= 160 && $0.bounds.width >= 140 })
    try check(settings.choices.map(\.mode) == [.dark, .light, .system])
    for mode in [PasteboardAppearance.light, .dark, .system] {
        settings.choices.first { $0.mode == mode }!.performClick(nil)
        try check(settings.selected == mode && PasteboardAppearance.saved(in: defaults) == mode)
        try check(settings.choices.filter(\.selected).map(\.mode) == [mode])
    }
    try check(changes == [.light, .dark, .system] && NSApp.appearance == nil)
    let reopened = SettingsWindowController(selected: PasteboardAppearance.saved(in: defaults))
    defer { reopened.close() }
    try check(reopened.selected == .system && reopened.choices.first { $0.mode == .system }!.selected)

    let card = Card(x: -21.25, y: 4.5, width: 220, height: 120, text: "Original colours", tone: 1)
    let export = BoardExport(cards: [card], assets: directory.appendingPathComponent("Assets"), padding: 0)
    PasteboardAppearance.dark.select(in: defaults)
    let darkPNG = try export.png(scale: 2, transparent: true)
    PasteboardAppearance.light.select(in: defaults)
    let lightPNG = try export.png(scale: 2, transparent: true)
    try check(lightPNG == darkPNG)

    let delegate = AppDelegate(directory: directory, presentsWindow: false)
    defer {
        delegate.window.delegate = nil
        delegate.window.close()
    }
    delegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
    let appMenu = NSApp.mainMenu!.items[0].submenu!
    let shortcut = appMenu.items.first { $0.title == "Settings…" }!
    try check(shortcut.action == #selector(AppDelegate.showSettings(_:)) && shortcut.keyEquivalent == ",")
    try check(shortcut.keyEquivalentModifierMask == .command)
    func allViews(_ view: NSView) -> [NSView] { [view] + view.subviews.flatMap(allViews) }
    let buttons = allViews(delegate.window.contentView!).compactMap { $0 as? NSButton }
    try check(buttons.contains { $0.title == "Settings" && $0.action == #selector(AppDelegate.showSettings(_:)) })
    print("PASS: dark default, preserved saved Light/System preferences, actual Settings option actions and persistence, single selection, Command-comma/sidebar access, and identical artwork exports across themes")
}
