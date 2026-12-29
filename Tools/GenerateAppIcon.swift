import AppKit
import ImageIO
import UniformTypeIdentifiers

// Reproducible vector drawing; run with `swift Tools/GenerateAppIcon.swift`.
let size = 1024
let output = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    .appendingPathComponent("HeatSignal/Assets.xcassets/AppIcon.appiconset")

func color(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}

for (name, background, sun, foreground) in [
    ("AppIcon", UInt32(0x065C56), UInt32(0xFFD27D), UInt32(0xFFFFFF)),
    ("AppIconDark", UInt32(0x102E2B), UInt32(0xFFD27D), UInt32(0x91E3D5)),
    ("AppIconTinted", UInt32(0x181818), UInt32(0xFFFFFF), UInt32(0xCFCFCF))
] {
    guard let canvas = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                                 bytesPerRow: size * 4, space: CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fatalError("Cannot create icon canvas") }
    let context = NSGraphicsContext(cgContext: canvas, flipped: false)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    color(background).setFill()
    NSBezierPath(rect: NSRect(x: 0, y: 0, width: size, height: size)).fill()
    color(sun).setFill()
    NSBezierPath(ovalIn: NSRect(x: 382, y: 440, width: 260, height: 260)).fill()
    color(sun).setStroke()
    for index in 0..<8 {
        let angle = CGFloat(index) * .pi / 4
        let ray = NSBezierPath()
        ray.lineWidth = 28
        ray.lineCapStyle = .round
        ray.move(to: NSPoint(x: 512 + cos(angle) * 190, y: 570 + sin(angle) * 190))
        ray.line(to: NSPoint(x: 512 + cos(angle) * 245, y: 570 + sin(angle) * 245))
        ray.stroke()
    }
    color(foreground).setStroke()
    for (y, inset) in [(270.0, 0.0), (180.0, 65.0)] {
        let wave = NSBezierPath()
        wave.lineWidth = 34
        wave.lineCapStyle = .round
        wave.move(to: NSPoint(x: 250 + inset, y: y))
        wave.curve(to: NSPoint(x: 774 - inset, y: y),
                   controlPoint1: NSPoint(x: 410, y: y + 65),
                   controlPoint2: NSPoint(x: 614, y: y - 65))
        wave.stroke()
    }
    NSGraphicsContext.restoreGraphicsState()
    guard let image = canvas.makeImage(),
          let destination = CGImageDestinationCreateWithURL(output.appendingPathComponent(name + ".png") as CFURL,
                                                             UTType.png.identifier as CFString, 1, nil) else { fatalError("Cannot encode icon") }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { fatalError("Cannot save icon") }
}
