import AppKit

final class SearchWindowController: NSWindowController, NSSearchFieldDelegate, NSTableViewDataSource,
    NSTableViewDelegate
{
    let store: BoardStore
    let field = NSSearchField()
    let table = NSTableView()
    let status = NSTextField(labelWithString: "")
    private let open = NSButton(title: "Go to Item", target: nil, action: nil)
    var results: [BoardSearchResult] = []
    var openResult: ((BoardSearchResult) -> Void)?
    init(store: BoardStore) {
        self.store = store
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 560, height: 560),
            styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.title = "Search workspaces and pages"
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 460, height: 420)
        super.init(window: window)
        let root = PasteboardDialog.surface(for: window)
        let header = PasteboardDialog.header(
            title: "Search Pasteboard",
            subtitle: "Find notes, images and links across your workspaces.", symbol: "magnifyingglass")
        field.controlSize = .large
        field.placeholderString = "Notes, text in images, pages, or source links"
        field.delegate = self
        field.sendsSearchStringImmediately = true
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("result"))
        table.addTableColumn(column)
        table.headerView = nil
        table.style = .inset
        table.backgroundColor = .clear
        table.rowHeight = 55
        table.delegate = self
        table.dataSource = self
        table.target = self
        table.doubleAction = #selector(choose(_:))
        table.allowsEmptySelection = true
        let scroll = NSScrollView()
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        PasteboardDialog.inset(scroll)
        open.target = self
        open.action = #selector(choose(_:))
        PasteboardDialog.button(open, primary: true)
        status.font = .systemFont(ofSize: 11)
        status.textColor = .secondaryLabelColor
        for view in [header, field, scroll, status, open] {
            view.translatesAutoresizingMaskIntoConstraints = false
            root.addSubview(view)
        }
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
            header.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            header.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            field.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 20),
            field.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            field.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: field.bottomAnchor, constant: 14),
            scroll.leadingAnchor.constraint(equalTo: field.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: field.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: open.topAnchor, constant: -16),
            open.trailingAnchor.constraint(equalTo: field.trailingAnchor),
            open.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -20),
            status.leadingAnchor.constraint(equalTo: field.leadingAnchor),
            status.centerYAnchor.constraint(equalTo: open.centerYAnchor),
            status.trailingAnchor.constraint(lessThanOrEqualTo: open.leadingAnchor, constant: -8),
        ])
        store.searchIndex.onChanged = { [weak self] in self?.reload() }
    }
    required init?(coder: NSCoder) { fatalError() }
    func present() {
        window?.center()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        window?.makeFirstResponder(field)
        reload()
    }
    func reload() {
        guard window?.isVisible == true else { return }
        store.searchIndex.index(store.workspace)
        results = BoardSearch.results(
            in: store.workspace, imageText: store.searchIndex.text, query: field.stringValue)
        table.reloadData()
        open.isEnabled = !results.isEmpty
        if !results.isEmpty { table.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false) }
        let pending = store.searchIndex.pendingCount
        status.stringValue =
            pending > 0
            ? "Reading text in \(pending) images on this Mac…"
            : field.stringValue.isEmpty
                ? "Search all workspaces and pages. Images stay local."
                : "\(results.count) results"
                    + (store.searchIndex.failures > 0 ? " · Some image text unavailable" : "")
    }
    func controlTextDidChange(_ obj: Notification) { reload() }
    func numberOfRows(in tableView: NSTableView) -> Int { results.count }
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let result = results[row]
        let cell = NSTableCellView()
        let title = NSTextField(labelWithString: result.title)
        title.font = .systemFont(ofSize: 13, weight: .medium)
        title.lineBreakMode = .byTruncatingTail
        let detail = NSTextField(labelWithString: result.detail)
        detail.font = .systemFont(ofSize: 11)
        detail.textColor = .secondaryLabelColor
        detail.lineBreakMode = .byTruncatingTail
        for view in [title, detail] {
            view.translatesAutoresizingMaskIntoConstraints = false
            cell.addSubview(view)
        }
        NSLayoutConstraint.activate([
            title.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: 10),
            title.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -10),
            title.topAnchor.constraint(equalTo: cell.topAnchor, constant: 9),
            detail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            detail.trailingAnchor.constraint(equalTo: title.trailingAnchor),
            detail.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
        ])
        return cell
    }
    @objc func choose(_ sender: Any?) {
        guard results.indices.contains(table.selectedRow) else { return }
        let result = results[table.selectedRow]
        window?.orderOut(nil)
        openResult?(result)
    }
}

final class BackupsWindowController: NSWindowController {
    let store: BoardStore
    let choices = NSPopUpButton()
    let detail = NSTextField(wrappingLabelWithString: "")
    let restore = NSButton(title: "Restore as New Workspaces", target: nil, action: nil)
    let create = NSButton(title: "Back Up Now", target: nil, action: nil)
    var records: [BackupRecord] = []
    init(store: BoardStore) {
        self.store = store
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 560, height: 432), styleMask: [.titled, .closable],
            backing: .buffered, defer: false)
        window.title = "Local backups"
        window.isReleasedWhenClosed = false
        super.init(window: window)
        let root = PasteboardDialog.surface(for: window)
        let header = PasteboardDialog.header(
            title: "Local backups",
            subtitle: "Automatic checkpoints, safely on this Mac.", symbol: "clock.arrow.circlepath")
        let card = PasteboardDialogCard()
        let heading = PasteboardDialog.label("Restore a checkpoint", weight: .semibold)
        let intro = PasteboardDialog.label(
            "Restore adds new workspaces and pages, keeping your current work.", secondary: true)
        let retention = PasteboardDialog.label(
            "Saved as you work, up to every five minutes. Includes images. Keeps 40 recent checkpoints and 14 daily checkpoints.",
            size: 11, secondary: true)
        choices.target = self
        choices.action = #selector(selected(_:))
        choices.controlSize = .large
        choices.setAccessibilityLabel("Backup checkpoint")
        restore.target = self
        restore.action = #selector(restoreSelected(_:))
        PasteboardDialog.button(restore, primary: true)
        create.target = self
        create.action = #selector(createBackup(_:))
        PasteboardDialog.button(create)
        let folder = NSButton(title: "Show Folder", target: self, action: #selector(showFolder(_:)))
        PasteboardDialog.button(folder)
        detail.font = .systemFont(ofSize: 12)
        detail.textColor = .secondaryLabelColor
        for view in [header, card, retention, restore, create, folder] {
            view.translatesAutoresizingMaskIntoConstraints = false
            root.addSubview(view)
        }
        for view in [heading, intro, choices, detail] {
            view.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(view)
        }
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
            header.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            header.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            card.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 20),
            card.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            heading.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            heading.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            heading.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            intro.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 6),
            intro.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
            intro.trailingAnchor.constraint(equalTo: heading.trailingAnchor),
            choices.topAnchor.constraint(equalTo: intro.bottomAnchor, constant: 16),
            choices.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
            choices.trailingAnchor.constraint(equalTo: heading.trailingAnchor),
            detail.topAnchor.constraint(equalTo: choices.bottomAnchor, constant: 10),
            detail.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
            detail.trailingAnchor.constraint(equalTo: heading.trailingAnchor),
            detail.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            retention.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 12),
            retention.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 4),
            retention.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -4),
            restore.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            restore.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -20),
            create.trailingAnchor.constraint(equalTo: restore.leadingAnchor, constant: -8),
            create.centerYAnchor.constraint(equalTo: restore.centerYAnchor),
            folder.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            folder.centerYAnchor.constraint(equalTo: restore.centerYAnchor),
            retention.bottomAnchor.constraint(lessThanOrEqualTo: restore.topAnchor, constant: -16),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    func present() {
        window?.center()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        reload()
    }
    func reload() {
        records = store.backups.records()
        choices.removeAllItems()
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
        for record in records { choices.addItem(withTitle: formatter.string(from: record.created)) }
        choices.isEnabled = !records.isEmpty
        restore.isEnabled = !records.isEmpty
        if records.isEmpty { choices.addItem(withTitle: "No checkpoints yet") }
        selected(nil)
    }
    @objc func selected(_ sender: Any?) {
        detail.stringValue =
            records.indices.contains(choices.indexOfSelectedItem)
            ? "\(records[choices.indexOfSelectedItem].boardCount) canvases · \(records[choices.indexOfSelectedItem].itemCount) items · images included"
            : "Your first checkpoint is created automatically when you save."
    }
    func busy(_ value: Bool) {
        create.isEnabled = !value
        restore.isEnabled = !value && !records.isEmpty
    }
    @objc func createBackup(_ sender: Any?) {
        busy(true)
        store.backupNow { [weak self] error in
            guard let self else { return }
            busy(false)
            reload()
            if case .failure(let error) = error { NSAlert(error: error).beginSheetModal(for: window!) }
        }
    }
    @objc func restoreSelected(_ sender: Any?) {
        guard records.indices.contains(choices.indexOfSelectedItem) else { return }
        busy(true)
        store.restoreBackup(records[choices.indexOfSelectedItem]) { [weak self] error in
            guard let self else { return }
            busy(false)
            reload()
            if case .failure(let error) = error {
                NSAlert(error: error).beginSheetModal(for: window!)
            } else {
                detail.stringValue = "Restored as new workspaces and pages. Current work was kept."
            }
        }
    }
    @objc func showFolder(_ sender: Any?) {
        if FileManager.default.fileExists(atPath: store.backups.folder.path) {
            NSWorkspace.shared.open(store.backups.folder)
        } else {
            NSWorkspace.shared.open(store.directory)
        }
    }
}
