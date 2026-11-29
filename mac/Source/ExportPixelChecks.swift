import AppKit
import ImageIO
import UniformTypeIdentifiers

func exportPixelBoundsTest(directory: URL) throws {
    let assets = directory.appendingPathComponent("Assets")
    try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
    func fixture(_ width: Int, _ height: Int, transparent: Bool = false) throws -> String {
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setFillColor(NSColor.red.cgColor)
        context.fill(
            CGRect(
                x: transparent ? 4 : 0, y: transparent ? 4 : 0,
                width: width - (transparent ? 8 : 0), height: height - (transparent ? 8 : 0)))
        let name = UUID().uuidString + ".png"
        let data = NSMutableData()
        let target = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(target, context.makeImage()!, nil)
        try check(CGImageDestinationFinalize(target))
        try (data as Data).write(to: assets.appendingPathComponent(name))
        return name
    }
    func pixels(_ png: Data) -> (CGImage, CGContext) {
        let source = CGImageSourceCreateWithData(png as CFData, nil)!
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
        let context = CGContext(
            data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return (image, context)
    }
    func assertOpaqueEdges(_ png: Data) throws {
        let (image, context) = pixels(png)
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        for x in 0..<image.width {
            try check(bytes[x * 4 + 3] == 255)
            try check(bytes[(image.height - 1) * context.bytesPerRow + x * 4 + 3] == 255)
        }
        for y in 0..<image.height {
            try check(bytes[y * context.bytesPerRow + 3] == 255)
            try check(bytes[y * context.bytesPerRow + (image.width - 1) * 4 + 3] == 255)
        }
    }
    for size in [(1200, 799), (799, 1200), (1601, 901), (1080, 1350)] {
        let asset = try fixture(size.0, size.1)
        let ratio = 440 / CGFloat(max(size.0, size.1))
        for origin in [CGPoint(x: 13.125, y: -37.4), CGPoint(x: -901.0000000001, y: 443.25)] {
            let card = Card(
                x: origin.x, y: origin.y, width: CGFloat(size.0) * ratio,
                height: CGFloat(size.1) * ratio, asset: asset)
            let output = BoardOutput(cards: [card], assets: assets, name: "Edge check", selectionOnly: true)
            let png = try output.png()
            try assertOpaqueEdges(png)
            let (image, _) = pixels(png)
            try check(image.width == max(1, Int((card.width * output.shareScale).rounded())))
            try check(image.height == max(1, Int((card.height * output.shareScale).rounded())))
            let file = try output.prepareShare(in: directory)
            try assertOpaqueEdges(Data(contentsOf: file))
            try FileManager.default.removeItem(at: file.deletingLastPathComponent())
            let crop = ImageCrop(x: 0.13, y: 0.07, width: 0.71, height: 0.83).applied(to: card)
            try assertOpaqueEdges(
                BoardExport(cards: [crop], assets: assets, padding: 0).png(scale: 2, transparent: true))
        }
    }
    // A tiny floating point overshoot must not introduce an extra row or column.
    let asset = try fixture(120, 80)
    let almostInteger = Card(x: -11.2, y: 7.125, width: 120.00000000001, height: 80.00000000001, asset: asset)
    let png = try BoardExport(cards: [almostInteger], assets: assets, padding: 0).png(
        scale: 2, transparent: true)
    let (rounded, _) = pixels(png)
    try check(rounded.width == 240 && rounded.height == 160)
    try assertOpaqueEdges(png)
    // Original transparency is content; it must never be trimmed to conceal export padding.
    let alphaAsset = try fixture(120, 80, transparent: true)
    let alpha = Card(x: 13.7, y: -99.1, width: 120.25, height: 80.125, asset: alphaAsset)
    let (alphaImage, alphaContext) = pixels(
        try BoardExport(cards: [alpha], assets: assets, padding: 0).png(scale: 2, transparent: true))
    let bytes = alphaContext.data!.assumingMemoryBound(to: UInt8.self)
    try check(bytes[3] == 0 && bytes[(alphaImage.height - 1) * alphaContext.bytesPerRow + 3] == 0)
    try check(
        bytes[(alphaImage.height / 2) * alphaContext.bytesPerRow + (alphaImage.width / 2) * 4 + 3] == 255)
    print(
        "PASS: pixel-tight PNG/AirDrop files for odd dimensions, fractional positions, crops and floating point overshoots; original transparent borders preserved"
    )
}
