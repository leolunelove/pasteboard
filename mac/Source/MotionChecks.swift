import AppKit
import QuartzCore

func motionPresentationTest(directory: URL) throws {
    let layer = CALayer()
    layer.position = CGPoint(x: -123.5, y: 82.25)
    layer.bounds = CGRect(x: 0, y: 0, width: 321, height: 207)
    let position = layer.position
    let bounds = layer.bounds
    PasteboardMotion.arrive(layer, zoom: 0.5, reduced: false)
    let arrival = layer.animation(forKey: PasteboardMotion.arrivalKey) as? CAAnimationGroup
    try check(arrival?.duration == 0.24)
    try check(layer.position == position && layer.bounds == bounds && layer.opacity == 1)
    PasteboardMotion.arrive(layer, zoom: 0.5, reduced: true)
    try check(layer.animation(forKey: PasteboardMotion.arrivalKey) == nil)

    let window = NSWindow(
        contentRect: CGRect(x: -4000, y: -4000, width: 120, height: 100),
        styleMask: [.borderless], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    defer { window.close() }
    let view = NSView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    window.contentView = view
    window.orderBack(nil)
    let hit = view.hitTest(CGPoint(x: 50, y: 50))
    PasteboardMotion.reveal(view, direction: 1, reduced: false)
    try check(view.layer?.animation(forKey: PasteboardMotion.navigationKey) != nil)
    PasteboardMotion.reveal(view, direction: -1, reduced: false)
    try check(view.layer?.animationKeys()?.filter { $0 == PasteboardMotion.navigationKey }.count == 1)
    try check(view.frame == CGRect(x: 0, y: 0, width: 120, height: 100))
    try check(view.alphaValue == 1 && view.hitTest(CGPoint(x: 50, y: 50)) === hit)
    PasteboardMotion.reveal(view, reduced: true)
    try check(view.layer?.animation(forKey: PasteboardMotion.navigationKey) == nil)

    let store = BoardStore(directory: directory)
    let card = Card(x: -80.25, y: 45.5, width: 200, height: 120, text: "Arriving note")
    let scene = CanvasScene()
    func render() {
        scene.update(
            cards: store.board.cards, selection: [card.id], groups: [:], guides: [],
            editing: nil, zoom: 1, offset: .zero, store: store, color: { _ in .white }, backingScale: 2)
    }
    render()
    store.board.cards = [card]
    store.history.removeAllActions()
    scene.revealAddedCards([card.id], on: store.board.id)
    render()
    let artwork = scene.root.sublayers!.first { $0.zPosition == 0 }!
    try check(artwork.position == CGPoint(x: card.x, y: card.y) && store.board.cards == [card])
    try check(
        (artwork.animation(forKey: PasteboardMotion.arrivalKey) != nil) == !PasteboardMotion.reduceMotion)
    // A drag or resize immediately takes over from an arrival animation.
    store.board.cards[0].x += 40
    render()
    try check(
        artwork.position.x == card.x + 40 && artwork.animation(forKey: PasteboardMotion.arrivalKey) == nil)
    try check(!store.history.canUndo)
    let second = Card(x: 400, y: 300, width: 100, height: 80, text: "New page")
    scene.revealAddedCards([second.id], on: store.board.id)
    store.newBoard(name: "Another board")
    store.board.cards = [second]
    render()
    let next = scene.root.sublayers!.first { $0.zPosition == 0 }!
    try check(next.animation(forKey: PasteboardMotion.arrivalKey) == nil)
    print(
        "PASS: presentation-only arrival/navigation motion, immediate geometry and hit regions, reduced-motion cancellation, rapid navigation replacement, drag takeover and board-scoped arrival cleanup"
    )
}
