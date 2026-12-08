import AppKit
import QuartzCore

extension NSColor {
    convenience init(hex: UInt32) {
        self.init(
            srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
    }
    private static func adaptive(_ name: String, light: UInt32, dark: UInt32) -> NSColor {
        NSColor(name: NSColor.Name(name)) { appearance in
            NSColor(hex: appearance.isPasteboardDark ? dark : light)
        }
    }
    static let pasteboardInk = adaptive("Ink", light: 0x242629, dark: 0xECEEF3)
    static let pasteboardAccent = adaptive("Accent", light: 0x3456C8, dark: 0x97ADFF)
    static let pasteboardAction = adaptive("Action", light: 0x3456C8, dark: 0x4564D9)
    static let pasteboardCanvas = adaptive("Canvas", light: 0xF8F8F6, dark: 0x191B1F)
    static let pasteboardMuted = adaptive("Muted", light: 0x656A73, dark: 0xA1A7B3)
    static let pasteboardChrome = adaptive("Chrome", light: 0xF2F2F0, dark: 0x202228)
    static let pasteboardSurface = adaptive("Surface", light: 0xFFFFFF, dark: 0x2A2D35)
    static let pasteboardBorder = adaptive("Border", light: 0xE2E3DF, dark: 0x353840)
    static let pasteboardGrid = adaptive("Grid", light: 0xDDDFDB, dark: 0x30333B)
    static let pasteboardSelection = adaptive("Selection", light: 0xE6EBFB, dark: 0x303C5C)
    // Artwork remains paper coloured in either appearance, including exports.
    static let pasteboardReady = adaptive("Ready", light: 0x24774E, dark: 0x8AD2B2)
    static let pasteboardNoteInk = NSColor(hex: 0x242629)
}

extension NSAppearance {
    var isPasteboardDark: Bool { bestMatch(from: [.aqua, .darkAqua]) == .darkAqua }
}

enum PasteboardAppearance: String, CaseIterable {
    case system, light, dark
    static let defaultsKey = "PasteboardAppearance"
    static var current: Self {
        Self(rawValue: UserDefaults.standard.string(forKey: defaultsKey) ?? "") ?? .system
    }
    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    var appearance: NSAppearance? {
        switch self {
        case .system: return nil
        case .light: return NSAppearance(named: .aqua)
        case .dark: return NSAppearance(named: .darkAqua)
        }
    }
    func apply() { NSApp.appearance = appearance }
    func select() {
        UserDefaults.standard.set(rawValue, forKey: Self.defaultsKey)
        apply()
    }
}

enum PasteboardArtwork {
    // A single vector original supplies the sidebar, empty state, and every
    // AppIcon size. Coordinates below use a 1024-point, top-left-origin tile.
    static func draw(in context: CGContext, rect: CGRect) {
        context.saveGState()
        defer { context.restoreGState() }
        context.translateBy(x: rect.minX, y: rect.minY)
        context.scaleBy(x: rect.width / 1024, y: rect.height / 1024)
        let tile = CGPath(
            roundedRect: CGRect(x: 64, y: 64, width: 896, height: 896), cornerWidth: 200, cornerHeight: 200,
            transform: nil)
        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: 9), blur: 14, color: CGColor(gray: 0, alpha: 0.13))
        context.addPath(tile)
        context.setFillColor(NSColor(hex: 0x3456C8).cgColor)
        context.fillPath()
        context.restoreGState()
        context.saveGState()
        context.addPath(tile)
        context.clip()
        let colors = [NSColor(hex: 0x4D6DE1).cgColor, NSColor(hex: 0x2F49B3).cgColor] as CFArray
        let gradient = CGGradient(
            colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0, 1])!
        context.drawLinearGradient(
            gradient, start: CGPoint(x: 180, y: 64), end: CGPoint(x: 820, y: 960), options: [])
        context.restoreGState()
        context.addPath(tile)
        context.setLineWidth(2)
        context.setStrokeColor(CGColor(gray: 1, alpha: 0.16))
        context.strokePath()
        context.saveGState()
        context.translateBy(x: 435, y: 477)
        context.rotate(by: -0.16)
        let back = CGRect(x: -175, y: -246, width: 350, height: 474)
        context.setShadow(offset: CGSize(width: 0, height: 8), blur: 16, color: CGColor(gray: 0, alpha: 0.14))
        context.addPath(CGPath(roundedRect: back, cornerWidth: 28, cornerHeight: 28, transform: nil))
        context.setFillColor(NSColor(hex: 0xB9C9FA).cgColor)
        context.fillPath()
        context.restoreGState()
        let front = CGMutablePath()
        front.move(to: CGPoint(x: 404, y: 310))
        front.addLine(to: CGPoint(x: 638, y: 310))
        front.addLine(to: CGPoint(x: 750, y: 422))
        front.addLine(to: CGPoint(x: 750, y: 774))
        front.addQuadCurve(to: CGPoint(x: 726, y: 798), control: CGPoint(x: 750, y: 798))
        front.addLine(to: CGPoint(x: 404, y: 798))
        front.addQuadCurve(to: CGPoint(x: 380, y: 774), control: CGPoint(x: 380, y: 798))
        front.addLine(to: CGPoint(x: 380, y: 334))
        front.addQuadCurve(to: CGPoint(x: 404, y: 310), control: CGPoint(x: 380, y: 310))
        front.closeSubpath()
        context.saveGState()
        context.setShadow(
            offset: CGSize(width: 0, height: 12), blur: 18, color: CGColor(gray: 0.05, alpha: 0.18))
        context.addPath(front)
        context.setFillColor(NSColor.white.cgColor)
        context.fillPath()
        context.restoreGState()
        let fold = CGMutablePath()
        fold.move(to: CGPoint(x: 638, y: 310))
        fold.addLine(to: CGPoint(x: 638, y: 398))
        fold.addQuadCurve(to: CGPoint(x: 662, y: 422), control: CGPoint(x: 638, y: 422))
        fold.addLine(to: CGPoint(x: 750, y: 422))
        fold.closeSubpath()
        context.addPath(fold)
        context.setFillColor(NSColor(hex: 0xDDE5FD).cgColor)
        context.fillPath()
        context.setFillColor(NSColor(hex: 0x3456C8).cgColor)
        context.addPath(
            CGPath(
                roundedRect: CGRect(x: 430, y: 642, width: 62, height: 62), cornerWidth: 10, cornerHeight: 10,
                transform: nil))
        context.fillPath()
        for (y, width) in [(652.0, 153.0), (682, 106)] {
            context.addPath(
                CGPath(
                    roundedRect: CGRect(x: 516, y: y, width: width, height: 10), cornerWidth: 5,
                    cornerHeight: 5, transform: nil))
            context.fillPath()
        }
    }
    static func icon(pixels: Int) -> CGImage {
        let context = CGContext(
            data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: pixels * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.translateBy(x: 0, y: CGFloat(pixels))
        context.scaleBy(x: 1, y: -1)
        draw(in: context, rect: CGRect(x: 0, y: 0, width: pixels, height: pixels))
        return context.makeImage()!
    }
    static let smallIcon = NSImage(cgImage: icon(pixels: 128), size: CGSize(width: 32, height: 32))
}

/// Presentation-only motion. Hit regions, board coordinates and undo state never animate.
enum PasteboardMotion {
    static var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    static let navigationKey = "pasteboard.navigation"
    static let arrivalKey = "pasteboard.arrival"

    static func reveal(_ view: NSView, direction: CGFloat = 0, reduced: Bool = reduceMotion) {
        view.wantsLayer = true
        guard let layer = view.layer else { return }
        layer.removeAnimation(forKey: navigationKey)
        guard !reduced, view.window?.isVisible == true else { return }
        let opacity = CABasicAnimation(keyPath: "opacity")
        opacity.fromValue = 0.3
        opacity.toValue = 1
        let translation = CABasicAnimation(keyPath: "transform.translation.x")
        translation.fromValue = direction * 16
        translation.toValue = 0
        let animation = CAAnimationGroup()
        animation.animations = [opacity, translation]
        animation.duration = 0.22
        animation.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 0.7, 0.2, 1)
        layer.add(animation, forKey: navigationKey)
    }

    static func arrive(_ layer: CALayer, zoom: CGFloat, reduced: Bool = reduceMotion) {
        layer.removeAnimation(forKey: arrivalKey)
        guard !reduced else { return }
        let opacity = CABasicAnimation(keyPath: "opacity")
        opacity.fromValue = 0
        opacity.toValue = 1
        let translation = CABasicAnimation(keyPath: "transform.translation.y")
        translation.fromValue = 7 / max(0.1, zoom)
        translation.toValue = 0
        let animation = CAAnimationGroup()
        animation.animations = [opacity, translation]
        animation.duration = 0.24
        animation.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 0.7, 0.2, 1)
        layer.add(animation, forKey: arrivalKey)
    }

    static func hover(_ view: NSView) {
        guard !reduceMotion else { return }
        view.wantsLayer = true
        let fade = CATransition()
        fade.type = .fade
        fade.duration = 0.12
        view.layer?.add(fade, forKey: "pasteboard.hover")
    }

    static func press(_ view: NSView) {
        guard !reduceMotion else { return }
        view.wantsLayer = true
        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = [1, 0.975, 1]
        scale.keyTimes = [0, 0.35, 1]
        scale.duration = 0.18
        scale.timingFunctions = [.init(name: .easeOut), .init(name: .easeOut)]
        view.layer?.add(scale, forKey: "pasteboard.press")
    }
}

class PasteboardHoverButton: NSButton {
    private(set) var hovering = false
    private var hoverTracking: NSTrackingArea?
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let hoverTracking { removeTrackingArea(hoverTracking) }
        let area = NSTrackingArea(
            rect: .zero, options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self)
        addTrackingArea(area)
        hoverTracking = area
    }
    override func mouseEntered(with event: NSEvent) {
        PasteboardMotion.hover(self)
        hovering = true
        needsDisplay = true
    }
    override func mouseExited(with event: NSEvent) {
        PasteboardMotion.hover(self)
        hovering = false
        needsDisplay = true
    }
    override func mouseDown(with event: NSEvent) {
        if isEnabled { PasteboardMotion.press(self) }
        super.mouseDown(with: event)
    }
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }
    override func becomeFirstResponder() -> Bool {
        needsDisplay = true
        return super.becomeFirstResponder()
    }
    override func resignFirstResponder() -> Bool {
        needsDisplay = true
        return super.resignFirstResponder()
    }
}

final class PasteboardToolbarButton: PasteboardHoverButton {
    var primary = false
    var quiet = false
    var toggled = false { didSet { needsDisplay = true } }
    var chevron = false
    override func draw(_ dirtyRect: NSRect) {
        let pressed = cell?.isHighlighted == true
        let foreground: NSColor = primary ? .white : toggled ? .pasteboardAccent : .pasteboardInk
        let radius = min(16, bounds.height / 2)
        let panel = NSBezierPath(
            roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: radius, yRadius: radius)
        let fill: NSColor
        if primary {
            let opacity: CGFloat = pressed ? 0.8 : (hovering ? 0.9 : 1)
            fill = NSColor.pasteboardAction.withAlphaComponent(opacity)
        } else if toggled {
            fill = effectiveAppearance.isPasteboardDark ? .pasteboardSelection : .pasteboardSurface
        } else if pressed || (hovering && isEnabled) {
            fill = .pasteboardSelection
        } else {
            fill = quiet ? .clear : NSColor.pasteboardSurface.withAlphaComponent(isEnabled ? 1 : 0.4)
        }
        fill.setFill()
        panel.fill()
        if !primary && !quiet {
            NSColor.pasteboardBorder.setStroke()
            panel.lineWidth = 1
            panel.stroke()
        }
        let textFont = font ?? NSFont.systemFont(ofSize: 12, weight: .medium)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: textFont, .foregroundColor: foreground.withAlphaComponent(isEnabled ? 1 : 0.4),
        ]
        let text = title.size(withAttributes: attrs)
        let iconWidth: CGFloat = image == nil ? 0 : 15
        let gap: CGFloat = image == nil ? 0 : 6
        let left = (bounds.width - text.width - iconWidth - gap - (chevron ? 15 : 0)) / 2
        if let image {
            let config = NSImage.SymbolConfiguration(pointSize: 12, weight: .medium).applying(
                .init(paletteColors: [foreground.withAlphaComponent(isEnabled ? 1 : 0.4)]))
            (image.withSymbolConfiguration(config) ?? image).draw(
                in: CGRect(x: left, y: bounds.midY - 7.5, width: 15, height: 15))
        }
        title.draw(
            at: CGPoint(x: left + iconWidth + gap, y: bounds.midY - text.height / 2), withAttributes: attrs)
        if chevron {
            let style = NSImage.SymbolConfiguration(pointSize: 8, weight: .medium)
                .applying(.init(paletteColors: [NSColor.pasteboardMuted]))
            NSImage(systemSymbolName: "chevron.down", accessibilityDescription: nil)?
                .withSymbolConfiguration(style)?.draw(
                    in: CGRect(x: bounds.width - 16, y: bounds.midY - 3, width: 8, height: 6))
        }
        if window?.firstResponder === self {
            NSColor.pasteboardAccent.withAlphaComponent(0.5).setStroke()
            let focus = NSBezierPath(
                roundedRect: bounds.insetBy(dx: 2, dy: 2), xRadius: radius - 2, yRadius: radius - 2)
            focus.lineWidth = 2
            focus.stroke()
        }
    }
}

/// A shared surface for floating navigation and compact appearance controls.
final class PasteboardControlBar: NSView {
    var floating = true
    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.shadowColor = NSColor.black.cgColor
        layer?.shadowOpacity = 0.07
        layer?.shadowRadius = 9
        layer?.shadowOffset = CGSize(width: 0, height: -2)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        let panel = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 10, yRadius: 10)
        NSColor.pasteboardSurface.setFill()
        panel.fill()
        NSColor.pasteboardBorder.withAlphaComponent(0.8).setStroke()
        panel.stroke()
    }
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }
}

final class PasteboardAppearanceSelector: NSView {
    var selected = PasteboardAppearance.current { didSet { updateButtons() } }
    var onChange: ((PasteboardAppearance) -> Void)?
    private var buttons: [PasteboardToolbarButton] = []
    override init(frame: NSRect) {
        super.init(frame: frame)
        for (mode, symbol) in [
            (PasteboardAppearance.system, "circle.lefthalf.filled"), (.light, "sun.max"), (.dark, "moon"),
        ] {
            let button = PasteboardToolbarButton(title: "", target: self, action: #selector(choose(_:)))
            button.identifier = .init(mode.rawValue)
            button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: mode.title)
            button.quiet = true
            button.isBordered = false
            button.toolTip = mode == .system ? "Follow your Mac's appearance" : mode.title + " appearance"
            button.setAccessibilityLabel(mode.title + " appearance")
            addSubview(button)
            buttons.append(button)
        }
        updateButtons()
    }
    required init?(coder: NSCoder) { fatalError() }
    private func updateButtons() {
        for button in buttons {
            button.toggled = button.identifier?.rawValue == selected.rawValue
            button.setAccessibilityValue(button.toggled ? "Selected" : "")
        }
        needsDisplay = true
    }
    override func layout() {
        super.layout()
        let width = (bounds.width - 6) / 3
        for (index, button) in buttons.enumerated() {
            button.frame = CGRect(
                x: 3 + CGFloat(index) * width, y: 3, width: width, height: bounds.height - 6)
        }
    }
    override func draw(_ dirtyRect: NSRect) {
        NSColor.pasteboardBorder.withAlphaComponent(0.45).setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 9, yRadius: 9).fill()
    }
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }
    @objc private func choose(_ sender: NSButton) {
        guard let value = sender.identifier?.rawValue, let mode = PasteboardAppearance(rawValue: value) else {
            return
        }
        selected = mode
        onChange?(mode)
    }
}
