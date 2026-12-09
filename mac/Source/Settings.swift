import AppKit

private final class SettingsSurface: NSView {
    override func draw(_ dirtyRect: NSRect) {
        NSColor.pasteboardCanvas.setFill()
        dirtyRect.fill()
    }
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }
}

final class AppearanceOptionButton: PasteboardHoverButton {
    let mode: PasteboardAppearance
    var selected = false {
        didSet {
            state = selected ? .on : .off
            setAccessibilityValue(selected ? "Selected" : "")
            needsDisplay = true
        }
    }
    init(_ mode: PasteboardAppearance, target: AnyObject, action: Selector) {
        self.mode = mode
        super.init(frame: .zero)
        self.target = target
        self.action = action
        title = mode.title
        isBordered = false
        focusRingType = .none
        setAccessibilityLabel(mode.title + " appearance")
        toolTip = mode == .system ? "Follow your Mac’s appearance" : "Use " + mode.title.lowercased() + " mode"
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 14, yRadius: 14)
        NSColor.pasteboardSurface.setFill()
        shape.fill()
        (selected ? NSColor.pasteboardAccent : .pasteboardBorder).setStroke()
        shape.lineWidth = selected ? 2 : 1
        shape.stroke()
        let preview = CGRect(x: 10, y: 10, width: bounds.width - 20, height: 88)
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(roundedRect: preview, xRadius: 8, yRadius: 8).addClip()
        switch mode {
        case .dark: drawPreview(in: preview, dark: true)
        case .light: drawPreview(in: preview, dark: false)
        case .system:
            drawPreview(in: preview, dark: true)
            NSBezierPath(rect: CGRect(x: preview.midX, y: preview.minY, width: preview.width / 2,
                height: preview.height)).addClip()
            drawPreview(in: preview, dark: false)
        }
        NSGraphicsContext.restoreGraphicsState()
        (mode.title as NSString).draw(at: CGPoint(x: 14, y: 112), withAttributes: [
            .font: NSFont.systemFont(ofSize: 13, weight: .semibold),
            .foregroundColor: NSColor.pasteboardInk,
        ])
        let detail = mode == .dark ? "Pasteboard default" : mode == .light ? "A lighter worktable" : "Match macOS"
        (detail as NSString).draw(at: CGPoint(x: 14, y: 135), withAttributes: [
            .font: NSFont.systemFont(ofSize: 10.5), .foregroundColor: NSColor.pasteboardMuted,
        ])
        let symbol = NSImage(systemSymbolName: selected ? "checkmark.circle.fill" : "circle",
            accessibilityDescription: nil)
        let tint: NSColor = selected ? .pasteboardAccent : .pasteboardMuted
        symbol?.withSymbolConfiguration(.init(pointSize: 15, weight: .medium)
            .applying(.init(paletteColors: [tint])))?.draw(
                in: CGRect(x: bounds.width - 31, y: 112, width: 17, height: 17))
        if window?.firstResponder === self {
            NSColor.pasteboardAccent.withAlphaComponent(0.6).setStroke()
            let focus = NSBezierPath(roundedRect: bounds.insetBy(dx: 4, dy: 4), xRadius: 11, yRadius: 11)
            focus.lineWidth = 2
            focus.stroke()
        }
    }
    private func drawPreview(in rect: CGRect, dark: Bool) {
        NSColor(hex: dark ? 0x151820 : 0xF8F8F6).setFill()
        rect.fill()
        let sidebar = CGRect(x: rect.minX, y: rect.minY, width: rect.width * 0.24, height: rect.height)
        NSColor(hex: dark ? 0x1B1F2A : 0xECEDEA).setFill()
        sidebar.fill()
        NSColor(hex: 0x4665D8).setFill()
        NSBezierPath(roundedRect: CGRect(x: sidebar.minX + 5, y: sidebar.minY + 14,
            width: sidebar.width - 10, height: 5), xRadius: 2, yRadius: 2).fill()
        NSColor(hex: dark ? 0x414B62 : 0xCCD0D7).setFill()
        for y in [29.0, 40, 51] {
            NSBezierPath(roundedRect: CGRect(x: sidebar.minX + 5, y: sidebar.minY + y,
                width: sidebar.width - 10, height: 3), xRadius: 1, yRadius: 1).fill()
        }
        let image = CGRect(x: sidebar.maxX + 10, y: rect.minY + 18,
            width: (rect.width - sidebar.width - 26) * 0.56, height: 54)
        NSColor(hex: 0x748EDF).setFill()
        NSBezierPath(roundedRect: image, xRadius: 3, yRadius: 3).fill()
        let note = CGRect(x: image.maxX + 6, y: image.minY, width: rect.maxX - image.maxX - 14, height: 35)
        NSColor(hex: 0xF3E7C5).setFill()
        NSBezierPath(roundedRect: note, xRadius: 3, yRadius: 3).fill()
    }
}

final class SettingsWindowController: NSWindowController {
    private(set) var choices: [AppearanceOptionButton] = []
    private(set) var selected: PasteboardAppearance
    var onChange: ((PasteboardAppearance) -> Void)?
    init(selected: PasteboardAppearance = .current) {
        self.selected = selected
        let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 560, height: 390),
            styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "Pasteboard Settings"
        window.titlebarAppearsTransparent = true
        window.backgroundColor = .pasteboardCanvas
        window.isReleasedWhenClosed = false
        super.init(window: window)
        let root = SettingsSurface(frame: window.contentView!.bounds)
        window.contentView = root
        let header = PasteboardDialog.header(title: "Appearance",
            subtitle: "Dark by default. Make it your own.")
        let options = NSStackView()
        options.spacing = 12
        options.distribution = .fillEqually
        options.alignment = .top
        for mode in [PasteboardAppearance.dark, .light, .system] {
            let button = AppearanceOptionButton(mode, target: self, action: #selector(choose(_:)))
            button.selected = mode == selected
            options.addArrangedSubview(button)
            button.heightAnchor.constraint(equalToConstant: 162).isActive = true
            choices.append(button)
        }
        let detail = PasteboardDialog.label(
            "Images, notes and exports keep their original colours.", size: 12, secondary: true)
        detail.alignment = .center
        let saved = PasteboardDialog.label("Your choice saves automatically on this Mac.",
            size: 11, secondary: true)
        saved.alignment = .center
        for view in [header, options, detail, saved] {
            view.translatesAutoresizingMaskIntoConstraints = false
            root.addSubview(view)
        }
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
            header.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            header.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            options.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 24),
            options.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            options.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            options.heightAnchor.constraint(equalToConstant: 162),
            detail.topAnchor.constraint(equalTo: options.bottomAnchor, constant: 18),
            detail.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            detail.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            saved.topAnchor.constraint(equalTo: detail.bottomAnchor, constant: 8),
            saved.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            saved.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            saved.bottomAnchor.constraint(lessThanOrEqualTo: root.bottomAnchor, constant: -20),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    func present(selected: PasteboardAppearance) {
        select(selected)
        window?.center()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }
    func select(_ mode: PasteboardAppearance) {
        selected = mode
        for choice in choices { choice.selected = choice.mode == mode }
    }
    @objc private func choose(_ sender: AppearanceOptionButton) {
        select(sender.mode)
        onChange?(sender.mode)
    }
}
