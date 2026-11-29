import AppKit

final class UpdatesWindowController: NSWindowController {
    private let installed: InstalledRelease
    private let latestLabel = NSTextField(labelWithString: "")
    private let messageLabel = NSTextField(wrappingLabelWithString: "")
    private let notesLabel = NSTextField(wrappingLabelWithString: "")
    private let checkedLabel = NSTextField(labelWithString: "")
    private var checkButton: NSButton!
    private var appButton: NSButton!
    private var archiveButton: NSButton!
    private var latest: LocalRelease?
    private var checkID = UUID()
    private var timeout: Timer?
    private let stateDirectory: URL
    var prepareForRelaunch: (() -> Bool)?
    private var installButton: NSButton!
    private var installing = false
    private var remoteChannel: Bool { installed.feedURL == GitHubUpdates.feedURL }

    init(installed: InstalledRelease, stateDirectory: URL) {
        self.installed = installed
        self.stateDirectory = stateDirectory
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 540, height: 520), styleMask: [.titled, .closable],
            backing: .buffered, defer: false)
        window.title = "Pasteboard Updates"
        window.isReleasedWhenClosed = false
        super.init(window: window)
        let root = PasteboardDialog.surface(for: window)
        let header = PasteboardDialog.header(
            title: "Pasteboard updates",
            subtitle: "Version \(installed.version) · Build \(installed.build)")
        let card = PasteboardDialogCard()
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        latestLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        latestLabel.textColor = .labelColor
        for label in [messageLabel, notesLabel] {
            label.font = .systemFont(ofSize: 13)
            label.textColor = .secondaryLabelColor
            label.preferredMaxLayoutWidth = 452
        }
        notesLabel.maximumNumberOfLines = 7
        notesLabel.lineBreakMode = .byTruncatingTail
        checkedLabel.font = .systemFont(ofSize: 11)
        checkedLabel.textColor = .secondaryLabelColor
        let channel = PasteboardDialog.label(
            remoteChannel
                ? "Updates from GitHub. Your boards stay on this Mac."
                : "Local release channel for this Mac.", size: 11, secondary: true)
        channel.alignment = .center
        checkButton = NSButton(title: "Check Again", target: self, action: #selector(check(_:)))
        appButton = NSButton(
            title: remoteChannel ? "Release Notes" : "Show Latest App", target: self,
            action: #selector(showLatestApp(_:)))
        archiveButton = NSButton(
            title: remoteChannel ? "Download ZIP" : "Show ZIP", target: self,
            action: #selector(showArchive(_:)))
        installButton = NSButton(
            title: "Update and Relaunch", target: self, action: #selector(installUpdate(_:)))
        PasteboardDialog.button(installButton, primary: true)
        PasteboardDialog.button(checkButton)
        installButton.isEnabled = false
        let buttons = NSStackView(views: [checkButton, installButton])
        buttons.spacing = 8
        let folderButton = NSButton(
            title: remoteChannel ? "View on GitHub" : "Open Update Folder", target: self,
            action: #selector(showFolder(_:)))
        folderButton.isEnabled = installed.folderURL != nil
        let links = NSStackView(views: [appButton, archiveButton, folderButton])
        links.spacing = 12
        for button in [appButton!, archiveButton!, folderButton] {
            button.isBordered = false
            button.font = .systemFont(ofSize: 12)
            button.contentTintColor = .linkColor
        }
        for view in [header, card, buttons, links, checkedLabel, channel] {
            view.translatesAutoresizingMaskIntoConstraints = false
            root.addSubview(view)
        }
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        for view in [latestLabel, messageLabel, notesLabel] { stack.addArrangedSubview(view) }
        for label in [latestLabel, messageLabel, notesLabel] {
            label.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        }
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
            header.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            header.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            card.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 20),
            card.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
            buttons.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 20),
            buttons.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            links.topAnchor.constraint(equalTo: buttons.bottomAnchor, constant: 16),
            links.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            checkedLabel.topAnchor.constraint(equalTo: links.bottomAnchor, constant: 14),
            checkedLabel.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            channel.topAnchor.constraint(equalTo: checkedLabel.bottomAnchor, constant: 6),
            channel.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            channel.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            channel.bottomAnchor.constraint(lessThanOrEqualTo: root.bottomAnchor, constant: -20),
        ])
        window.center()
    }
    required init?(coder: NSCoder) { fatalError() }
    func present() {
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        check(nil)
    }
    @objc private func check(_ sender: Any?) {
        guard !installing else { return }
        installButton.isEnabled = false
        timeout?.invalidate()
        checkID = UUID()
        let requestID = checkID
        checkButton.isEnabled = false
        appButton.isEnabled = false
        archiveButton.isEnabled = false
        latest = nil
        latestLabel.stringValue = remoteChannel ? "Checking GitHub releases…" : "Checking local releases…"
        messageLabel.stringValue = ""
        notesLabel.stringValue = ""
        checkedLabel.stringValue = ""
        guard let feed = installed.feedURL, feed.isFileURL || remoteChannel else {
            showUnavailable()
            return
        }
        let cache = stateDirectory.appendingPathComponent(
            remoteChannel ? "LastCheckedGitHubRelease.json" : "LastCheckedRelease.json")
        let timer = Timer(timeInterval: remoteChannel ? 20 : 4, repeats: false) { [weak self] _ in
            guard let self, self.checkID == requestID else { return }
            self.checkID = UUID()
            self.showUnavailable()
        }
        timeout = timer
        RunLoop.main.add(timer, forMode: .common)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result: Result<(LocalRelease, Bool), Error> = Result {
                do {
                    let release = try LocalRelease.read(at: feed)
                    try? JSONEncoder().encode(release).write(to: cache, options: .atomic)
                    return (release, false)
                } catch {
                    let cached = try LocalRelease.read(at: cache)
                    guard cached.isRemote == (feed == GitHubUpdates.feedURL) else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    return (cached, true)
                }
            }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.checkID == requestID else { return }
                self.timeout?.invalidate()
                self.timeout = nil
                self.checkButton.isEnabled = true
                self.checkedLabel.stringValue = "Last checked just now"
                switch result {
                case .failure: self.showUnavailable()
                case .success(let (release, cached)):
                    self.latest = release
                    self.latestLabel.stringValue = "Latest published: Pasteboard \(release.version)"
                    switch release.availability(installedBuild: self.installed.build) {
                    case .current:
                        self.messageLabel.stringValue =
                            "You’re up to date. The latest release and ZIP are available below."
                    case .update:
                        self.messageLabel.stringValue =
                            "A newer build is available. Update and Relaunch saves your boards, installs the update, and reopens Pasteboard."
                    case .newerInstalled:
                        self.messageLabel.stringValue = "This app is newer than the latest published release."
                    }
                    if cached {
                        self.messageLabel.stringValue =
                            "Couldn’t check for updates. Showing the last checked release. Check again when you’re connected before installing."
                    }
                    self.notesLabel.stringValue = release.notes.prefix(4).map { "• " + $0 }.joined(
                        separator: "\n")
                    self.appButton.isEnabled = true
                    self.archiveButton.isEnabled = true
                    self.installButton.isEnabled =
                        !cached && release.availability(installedBuild: self.installed.build) == .update
                }
            }
        }
    }
    @objc private func installUpdate(_ sender: Any?) {
        guard !installing, let latest, latest.availability(installedBuild: installed.build) == .update else {
            return
        }
        installing = true
        installButton.isEnabled = false
        checkButton.isEnabled = false
        messageLabel.stringValue =
            latest.isRemote ? "Downloading and verifying the update…" : "Preparing and verifying the update…"
        let installed = self.installed
        let directory = stateDirectory
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = Result {
                try latest.isRemote
                    ? GitHubUpdates.prepare(
                        latest, installedAt: installed.bundleURL, identifier: installed.identifier,
                        stateDirectory: directory)
                    : LocalUpdater.prepare(
                        latest, installedAt: installed.bundleURL, identifier: installed.identifier,
                        stateDirectory: directory)
            }
            DispatchQueue.main.async {
                guard let self else {
                    if case .success(let prepared) = result { prepared.cancel() }
                    return
                }
                do {
                    let prepared = try result.get()
                    guard self.prepareForRelaunch?() == true else {
                        prepared.cancel()
                        throw LocalUpdater.error(
                            "Finish importing images and make sure your boards can save, then try again.")
                    }
                    do { _ = try prepared.launchHelper() } catch {
                        prepared.cancel()
                        throw error
                    }
                    self.messageLabel.stringValue = "Your boards are saved. Relaunching Pasteboard…"
                    NSApp.terminate(nil)
                } catch {
                    self.installing = false
                    self.checkButton.isEnabled = true
                    self.installButton.isEnabled = true
                    self.messageLabel.stringValue = error.localizedDescription
                }
            }
        }
    }
    private func showUnavailable() {
        checkButton.isEnabled = true
        latestLabel.stringValue = "Update location unavailable"
        messageLabel.stringValue =
            remoteChannel
            ? "Couldn’t reach the GitHub release. Check your internet connection and try again, or use View on GitHub to download the app."
            : "The local build folder may have moved, or no release has been published yet."
    }
    private func openReleaseLocation(_ url: URL) {
        if url.isFileURL {
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else if url.scheme == "https" {
            NSWorkspace.shared.open(url)
        }
    }
    @objc private func showLatestApp(_ sender: Any?) {
        if let url = latest.flatMap({ URL(string: $0.appURL) }) { openReleaseLocation(url) }
    }
    @objc private func showArchive(_ sender: Any?) {
        if let url = latest.flatMap({ URL(string: $0.archiveURL) }) { openReleaseLocation(url) }
    }
    @objc private func showFolder(_ sender: Any?) {
        if let url = installed.folderURL {
            if url.isFileURL { NSWorkspace.shared.open(url) } else { openReleaseLocation(url) }
        }
    }
}
