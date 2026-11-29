import AppKit

/// Utility windows follow the same system appearance as the macOS sharing panels.
enum PasteboardDialog {
    static func surface(for window: NSWindow) -> NSView {
        let view = NSVisualEffectView(frame: window.contentView!.bounds)
        view.material = .windowBackground
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        view.autoresizingMask = [.width, .height]
        window.contentView = view
        window.backgroundColor = .windowBackgroundColor
        return view
    }

    static func label(
        _ text: String, size: CGFloat = 13, weight: NSFont.Weight = .regular,
        secondary: Bool = false
    ) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = secondary ? .secondaryLabelColor : .labelColor
        return label
    }

    static func header(title: String, subtitle: String, symbol: String? = nil) -> NSView {
        let image = NSImageView()
        if let symbol {
            image.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
                .withSymbolConfiguration(.init(pointSize: 32, weight: .regular))
            image.contentTintColor = .controlAccentColor
        } else {
            image.image = PasteboardArtwork.smallIcon
        }
        image.imageScaling = .scaleProportionallyUpOrDown
        image.widthAnchor.constraint(equalToConstant: 48).isActive = true
        image.heightAnchor.constraint(equalToConstant: 48).isActive = true
        let heading = label(title, size: 20, weight: .semibold)
        let detail = label(subtitle, secondary: true)
        heading.alignment = .center
        detail.alignment = .center
        let stack = NSStackView(views: [image, heading, detail])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 6
        detail.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        return stack
    }

    static func button(_ button: NSButton, primary: Bool = false) {
        button.bezelStyle = .rounded
        button.controlSize = .large
        button.font = .systemFont(ofSize: 13)
        if primary { button.keyEquivalent = "\r" }
    }

    static func inset(_ scroll: NSScrollView) {
        scroll.borderType = .noBorder
        scroll.wantsLayer = true
        scroll.layer?.cornerRadius = 10
        scroll.layer?.masksToBounds = true
        scroll.backgroundColor = .controlBackgroundColor
    }
}

final class PasteboardDialogCard: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 12, yRadius: 12)
        NSColor.controlBackgroundColor.withAlphaComponent(0.75).setFill()
        path.fill()
        NSColor.separatorColor.withAlphaComponent(0.35).setStroke()
        path.lineWidth = 1
        path.stroke()
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }
}
