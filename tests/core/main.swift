import AppKit

func check(_ condition: @autoclosure () -> Bool, file: String = #fileID, line: Int = #line) throws {
    if !condition() {
        throw NSError(
            domain: "Gather.Check", code: line,
            userInfo: [NSLocalizedDescriptionKey: "Check failed at \(file):\(line)"])
    }
}
func waitFor(_ condition: () -> Bool, timeout: Double = 10, file: String = #fileID, line: Int = #line) throws
{
    let end = Date().addingTimeInterval(timeout)
    while !condition() && Date() < end { RunLoop.current.run(until: Date().addingTimeInterval(0.01)) }
    try check(condition(), file: file, line: line)
}
func selfTest() throws {
    let directory = URL(fileURLWithPath: "/private/tmp/PasteboardChecks-" + UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    _ = NSApplication.shared
    try exportPixelBoundsTest(directory: directory.appendingPathComponent("export-pixels"))
    try motionPresentationTest(directory: directory.appendingPathComponent("motion"))
    try appearanceSettingsTest(directory: directory.appendingPathComponent("appearance"))
    try boardSharingTest(directory: directory.appendingPathComponent("board-sharing"))
    try sidebarSelectionTest(directory: directory.appendingPathComponent("sidebar-selection"))
    try nestedSectionsTest(directory: directory.appendingPathComponent("sections"))
    try sectionCanvasTest(directory: directory.appendingPathComponent("section-canvas"))
    try overviewSelectionTest(directory: directory.appendingPathComponent("overview-selection"))
    try videoAndGlobalReadyTest(directory: directory.appendingPathComponent("videos"))
    try socialPostTest(directory: directory.appendingPathComponent("social"))
    try workspaceOverviewTest(directory: directory.appendingPathComponent("overview"))
    try designPasteAndColourTest(directory: directory.appendingPathComponent("design-paste"))
    try interactionTest(directory: directory.appendingPathComponent("interactions"))
    try arrangementTest(directory: directory.appendingPathComponent("arrangement"))
    try imagePipelineTest(directory: directory.appendingPathComponent("image-pipeline"))
    try spacingMathTest()
    try updateChannelTest(directory: directory.appendingPathComponent("releases"))
    try pageHierarchyTest(directory: directory.appendingPathComponent("pages"))
    try workspaceDeletionTest(directory: directory.appendingPathComponent("deletion"))
    try croppingTest(directory: directory.appendingPathComponent("crops"))
    try boardNavigationTest(directory: directory.appendingPathComponent("navigation"))
    try minimapTest(directory: directory.appendingPathComponent("minimap"))
    try svgTest(directory: directory.appendingPathComponent("svg"))
    try swatchTest(directory: directory.appendingPathComponent("swatches"))
}
do {
    try selfTest()
} catch {
    fputs("FAIL: \(error.localizedDescription)\n", stderr)
    exit(1)
}
