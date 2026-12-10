// Draws the app icon (a database cylinder with a toggle switch) into an .iconset folder.
// Usage: swift scripts/make-icon.swift <output.iconset>
import AppKit

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

func linearGradient(_ ctx: CGContext, _ colors: [CGColor], from: CGPoint, to: CGPoint) {
    let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: nil)!
    ctx.drawLinearGradient(gradient, start: from, end: to, options: [])
}

/// Draws in a 1024×1024 space (origin at bottom left).
func drawIcon(_ ctx: CGContext) {
    // Background tile, inset to the standard macOS icon grid.
    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
    let tilePath = CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: color(0x000000, 0.35))
    ctx.addPath(tilePath)
    ctx.setFillColor(color(0x2A5E8C))
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(tilePath)
    ctx.clip()
    linearGradient(ctx, [color(0x4A8BC2), color(0x1D4570)], from: CGPoint(x: 0, y: tile.maxY), to: CGPoint(x: 0, y: tile.minY))
    ctx.restoreGState()

    // Database cylinder.
    let left: CGFloat = 270, right: CGFloat = 670
    let top: CGFloat = 740, bottom: CGFloat = 300
    let ry: CGFloat = 62
    let width = right - left
    func ellipse(_ centerY: CGFloat) -> CGRect {
        CGRect(x: left, y: centerY - ry, width: width, height: ry * 2)
    }
    let body = CGMutablePath()
    body.addRect(CGRect(x: left, y: bottom, width: width, height: top - bottom))
    body.addEllipse(in: ellipse(bottom))
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20, color: color(0x000000, 0.3))
    ctx.addPath(body)
    ctx.setFillColor(color(0xFFFFFF))
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(body)
    ctx.clip()
    linearGradient(ctx, [color(0xDCE6F0), color(0xFFFFFF), color(0xC9D6E3)], from: CGPoint(x: left, y: 0), to: CGPoint(x: right, y: 0))
    ctx.restoreGState()

    // Bands between the disks: front (lower) half of an ellipse.
    ctx.setLineWidth(14)
    ctx.setStrokeColor(color(0x2A5E8C, 0.55))
    for y in [top - (top - bottom) / 3, top - 2 * (top - bottom) / 3] {
        ctx.saveGState()
        ctx.clip(to: CGRect(x: 0, y: 0, width: 1024, height: y))
        ctx.strokeEllipse(in: ellipse(y))
        ctx.restoreGState()
    }

    // Top face.
    ctx.addEllipse(in: ellipse(top))
    ctx.setFillColor(color(0xF4F8FC))
    ctx.fillPath()
    ctx.setLineWidth(10)
    ctx.setStrokeColor(color(0xA9BDD1))
    ctx.strokeEllipse(in: ellipse(top).insetBy(dx: 5, dy: 5))

    // Toggle switch in the "on" position, over the lower right of the cylinder.
    let pill = CGRect(x: 500, y: 190, width: 330, height: 176)
    let pillPath = CGPath(roundedRect: pill, cornerWidth: 88, cornerHeight: 88, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 18, color: color(0x000000, 0.35))
    ctx.addPath(pillPath)
    ctx.setFillColor(color(0x30C85A))
    ctx.fillPath()
    ctx.restoreGState()
    ctx.addPath(pillPath)
    ctx.setLineWidth(14)
    ctx.setStrokeColor(color(0xFFFFFF))
    ctx.strokePath()

    let knob = CGRect(x: pill.maxX - 22 - 132, y: pill.midY - 66, width: 132, height: 132)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -4), blur: 10, color: color(0x000000, 0.3))
    ctx.setFillColor(color(0xFFFFFF))
    ctx.fillEllipse(in: knob)
    ctx.restoreGState()
}

func png(size: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    )!
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    ctx.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    drawIcon(ctx)
    return rep.representation(using: .png, properties: [:])!
}

let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    try png(size: points).write(to: output.appendingPathComponent("icon_\(points)x\(points).png"))
    try png(size: points * 2).write(to: output.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}
