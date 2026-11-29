import AppKit

/// A stable snapshot: navigation and selection changes cannot alter a pending export.
struct BoardOutput {
    let cards: [Card]
    let assets: URL
    let name: String
    let selectionOnly: Bool
    var artwork: BoardExport { BoardExport(cards: cards, assets: assets, padding: selectionOnly ? 0 : 24) }
    var shareScale: CGFloat {
        let area = artwork.bounds
        guard !area.isNull, area.width > 0, area.height > 0 else { return 1 }
        return min(
            2, 15999 / area.width, 15999 / area.height,
            sqrt(63_000_000 / (area.width * area.height)))
    }
    func png() throws -> Data { try artwork.png(scale: shareScale, transparent: true) }
    func prepareShare(in temporaryRoot: URL = FileManager.default.temporaryDirectory) throws -> URL {
        let data = try png()
        let directory = temporaryRoot.appendingPathComponent("PasteboardShare-" + UUID().uuidString)
        try FileManager.default.createDirectory(
            at: directory, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        do {
            let cleaned = name.components(
                separatedBy: CharacterSet.alphanumerics.union(.whitespaces).inverted
            )
            .filter { !$0.isEmpty }.joined(separator: " ").trimmingCharacters(in: .whitespaces)
            let compact = cleaned.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
            let filename = String((compact.isEmpty ? "Pasteboard" : compact).prefix(80)) + ".png"
            let file = directory.appendingPathComponent(filename)
            try data.write(to: file, options: .atomic)
            return file
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
    }
}

/// Retains the temporary PNG until macOS finishes or cancels the sharing service.
final class BoardShareSession: NSObject, NSSharingServicePickerDelegate, NSSharingServiceDelegate {
    let file: URL
    private weak var source: NSView?
    private var picker: NSSharingServicePicker?
    private var service: NSSharingService?
    private var finished = false
    var completion: ((String?, Error?) -> Void)?
    init(file: URL, source: NSView) {
        self.file = file
        self.source = source
        super.init()
    }
    deinit { removeTemporaryFile() }
    func present(airDrop: Bool) {
        guard let source else {
            finish(nil, nil)
            return
        }
        if airDrop {
            guard let service = NSSharingService(named: .sendViaAirDrop),
                service.canPerform(withItems: [file])
            else {
                finish(
                    nil,
                    BoardExport.error(
                        "AirDrop is unavailable on this Mac right now. Try Share… for other ways to send the image."
                    ))
                return
            }
            self.service = service
            service.delegate = self
            service.perform(withItems: [file])
        } else {
            let picker = NSSharingServicePicker(items: [file])
            self.picker = picker
            picker.delegate = self
            picker.show(relativeTo: source.bounds, of: source, preferredEdge: .minY)
        }
    }
    func sharingServicePicker(
        _ sharingServicePicker: NSSharingServicePicker,
        delegateFor sharingService: NSSharingService
    ) -> NSSharingServiceDelegate? { self }
    func sharingServicePicker(
        _ sharingServicePicker: NSSharingServicePicker, didChoose service: NSSharingService?
    ) {
        self.service = service
        if service == nil { finish(nil, nil) }
    }
    func sharingService(_ sharingService: NSSharingService, didShareItems items: [Any]) {
        finish("Shared with " + sharingService.title, nil)
    }
    func sharingService(_ sharingService: NSSharingService, didFailToShareItems items: [Any], error: Error) {
        let nsError = error as NSError
        let cancelled =
            nsError.code == NSUserCancelledError
            || (nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled)
        finish(nil, cancelled ? nil : error)
    }
    func sharingService(
        _ sharingService: NSSharingService, sourceWindowForShareItems items: [Any],
        sharingContentScope: UnsafeMutablePointer<NSSharingService.SharingContentScope>
    ) -> NSWindow? {
        source?.window
    }
    private func finish(_ message: String?, _ error: Error?) {
        guard !finished else { return }
        finished = true
        removeTemporaryFile()
        let callback = completion
        completion = nil
        callback?(message, error)
    }
    private func removeTemporaryFile() {
        let directory = file.deletingLastPathComponent()
        guard directory.lastPathComponent.hasPrefix("PasteboardShare-") else { return }
        try? FileManager.default.removeItem(at: directory)
    }
}

enum BoardOutputAction: String { case png, pdf, copyPNG, share, airDrop }

final class BoardOutputViewController: NSViewController {
    private let scope: String
    var perform: ((BoardOutputAction) -> Void)?
    private let actions: [BoardOutputAction] = [.airDrop, .share, .copyPNG, .png, .pdf]

    init(scope: String) {
        self.scope = scope
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func loadView() {
        view = NSView(frame: CGRect(x: 0, y: 0, width: 360, height: 330))
        let header = PasteboardDialog.header(
            title: "Export & Share", subtitle: scope,
            symbol: "square.and.arrow.up")
        var buttons: [NSButton] = []
        for (index, entry) in [
            ("AirDrop…", "airdrop"), ("Share…", "square.and.arrow.up"),
            ("Copy as PNG", "doc.on.doc"), ("Export PNG…", "photo"), ("Export PDF…", "doc"),
        ].enumerated() {
            let button = NSButton(title: entry.0, target: self, action: #selector(choose(_:)))
            button.tag = index
            button.image = NSImage(systemSymbolName: entry.1, accessibilityDescription: nil)
            button.imagePosition = .imageLeading
            button.imageHugsTitle = true
            PasteboardDialog.button(button, primary: index == 0)
            buttons.append(button)
        }
        let send = NSStackView(views: Array(buttons.prefix(2)))
        let save = NSStackView(views: Array(buttons.suffix(2)))
        for row in [send, save] {
            row.spacing = 8
            row.distribution = .fillEqually
        }
        let separator = NSBox()
        separator.boxType = .separator
        let hint = PasteboardDialog.label(
            "Images keep their transparent background.", size: 11,
            secondary: true)
        hint.alignment = .center
        let stack = NSStackView(views: [header, send, buttons[2], separator, save, hint])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.setCustomSpacing(20, after: header)
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        for child in stack.arrangedSubviews {
            child.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        }
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -20),
        ])
        preferredContentSize = view.frame.size
    }

    @objc private func choose(_ sender: NSButton) {
        guard actions.indices.contains(sender.tag) else { return }
        perform?(actions[sender.tag])
    }
}
