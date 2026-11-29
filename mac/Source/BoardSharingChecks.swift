import AppKit
import ImageIO

func boardSharingTest(directory: URL) throws {
    let previousMenu = NSApp.mainMenu
    let previousWindowsMenu = NSApp.windowsMenu
    let previousAppearance = NSApp.appearance
    let delegate = AppDelegate(directory: directory, presentsWindow: false)
    defer {
        delegate.window.delegate = nil
        delegate.window.close()
        NSApp.mainMenu = previousMenu
        NSApp.windowsMenu = previousWindowsMenu
        NSApp.appearance = previousAppearance
    }
    let store = delegate.store
    let image = NSImage(size: CGSize(width: 120, height: 80))
    image.lockFocus()
    NSColor.clear.setFill()
    CGRect(x: 0, y: 0, width: 120, height: 80).fill(using: .copy)
    NSColor.red.setFill()
    CGRect(x: 30, y: 20, width: 60, height: 40).fill()
    image.unlockFocus()
    var photo = try store.imageCard(image, at: CGPoint(x: -120, y: 45))
    photo.width = 120
    photo.height = 80
    photo = ImageCrop(x: 0, y: 0, width: 0.75, height: 1).applied(to: photo)
    let group = UUID()
    photo.groupID = group
    let note = Card(x: 20, y: 45, width: 180, height: 100, text: "Unmarked design", groupID: group)
    let other = Card(x: 600, y: 45, width: 180, height: 100, text: "Outside selection")
    let root = Board(name: "Studio")
    let board = Board(name: "Shirts / summer", cards: [photo, note, other], parentID: root.id)
    store.workspace.boards = [root, board]
    store.workspace.active = board.id
    delegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
    try check(store.allReadyPosts.isEmpty && store.board.cards.allSatisfy { $0.socialPost == nil })
    delegate.canvas.selection = [photo.id]
    try check(delegate.canvas.selection == [photo.id, note.id])
    let snapshot = delegate.boardOutput()
    try check(snapshot.cards == [photo, note] && snapshot.selectionOnly)
    let png = try snapshot.png()
    let cgImage = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(png as CFData, nil)!, 0, nil)!
    try check(cgImage.width == Int(ceil(snapshot.artwork.bounds.width * 2)))
    try check(cgImage.height == Int(ceil(snapshot.artwork.bounds.height * 2)))
    let rgba = CGContext(
        data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    rgba.translateBy(x: 0, y: -CGFloat(cgImage.height - 1))
    rgba.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
    try check(rgba.data!.assumingMemoryBound(to: UInt8.self)[3] == 0)
    let pdf = try snapshot.artwork.pdf(transparent: true)
    try check(pdf.starts(with: Data("%PDF".utf8)))
    let menu = delegate.outputMenu()
    for title in ["Export PNG…", "Export PDF…", "Copy as PNG", "AirDrop…", "Share…"] {
        let item = menu.items.first { $0.title == title }!
        try check(delegate.validateMenuItem(item))
    }
    let outputPanel = BoardOutputViewController(scope: "2 selected items")
    var panelActions: [BoardOutputAction] = []
    outputPanel.perform = { panelActions.append($0) }
    func buttons(in view: NSView) -> [NSButton] {
        (view as? NSButton).map { [$0] } ?? view.subviews.flatMap { buttons(in: $0) }
    }
    outputPanel.view.layoutSubtreeIfNeeded()
    let outputButtons = buttons(in: outputPanel.view)
    try check(outputButtons.count == 5)
    for button in outputButtons { button.performClick(nil) }
    try check(Set(panelActions.map(\.rawValue)) == Set(["png", "pdf", "copyPNG", "share", "airDrop"]))
    let event = NSEvent.mouseEvent(
        with: .rightMouseDown,
        location: delegate.canvas.convert(
            CGPoint(x: delegate.canvas.screen(photo.rect).midX, y: delegate.canvas.screen(photo.rect).midY),
            to: nil),
        modifierFlags: [], timestamp: 0, windowNumber: delegate.window.windowNumber,
        context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
    let context = delegate.canvas.menu(for: event)!
    var chosen: BoardOutputAction?
    delegate.canvas.onOutput = { chosen = $0 }
    for (title, action) in [
        ("Export PNG…", BoardOutputAction.png), ("AirDrop…", .airDrop), ("Share…", .share),
    ] {
        let item = context.items.first { $0.title == title }!
        try check(delegate.canvas.validateMenuItem(item))
        try check(NSApp.sendAction(item.action!, to: item.target, from: item))
        try check(chosen == action)
    }
    // Captured exports keep their original cards when the active board changes.
    delegate.canvas.selection = []
    try check(delegate.boardOutput().cards == board.cards)
    delegate.navigate(to: root.id)
    try check(!delegate.canOutputBoard)
    for item in menu.items where item.action != nil { try check(!delegate.validateMenuItem(item)) }
    let capturedPNG = try snapshot.png()
    try check(capturedPNG == png)
    delegate.navigate(to: board.id)
    delegate.canvas.selection = [photo.id]
    delegate.exportPNG(nil)
    try waitFor { delegate.window.attachedSheet != nil }
    let panel = delegate.window.attachedSheet as! NSSavePanel
    try check(panel.nameFieldStringValue.hasSuffix(".png"))
    panel.cancel(nil)
    try waitFor { delegate.window.attachedSheet == nil }
    // Sharing writes a private temporary PNG and keeps it alive until completion/cancellation.
    let file = try snapshot.prepareShare(in: directory)
    try check(file.pathExtension == "png" && file.lastPathComponent == "Shirts summer.png")
    let sharePNG = try Data(contentsOf: file)
    try check(sharePNG == png)
    let session = BoardShareSession(file: file, source: delegate.canvas)
    var completed = false
    session.completion = { message, error in completed = message == nil && error == nil }
    try check(FileManager.default.fileExists(atPath: file.path))
    session.sharingServicePicker(NSSharingServicePicker(items: [file]), didChoose: nil)
    try check(completed && !FileManager.default.fileExists(atPath: file.deletingLastPathComponent().path))
    let secondFile = try snapshot.prepareShare(in: directory)
    let otherFile = directory.appendingPathComponent("keep.png")
    try png.write(to: otherFile)
    let failure = BoardShareSession(file: secondFile, source: delegate.canvas)
    let service = NSSharingService(title: "Test", image: image, alternateImage: nil, handler: {})
    var reported: Error?
    failure.completion = { _, error in reported = error }
    failure.sharingService(
        service, didFailToShareItems: [secondFile], error: BoardExport.error("Test failure"))
    try check(reported != nil && !FileManager.default.fileExists(atPath: secondFile.path))
    try check(FileManager.default.fileExists(atPath: otherFile.path))
    try check(store.allReadyPosts.isEmpty && store.board.cards == board.cards)
    print(
        "PASS: unmarked board/group PNG/PDF export, crop/alpha preservation, direct context actions, stable export snapshots, folder guards, save-panel access, private sharing files and cancel/failure cleanup"
    )
}
