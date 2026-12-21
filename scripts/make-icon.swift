// Draws the app icon and writes Sources/ReclaimApp/Resources/AppIcon.icns.
// Usage: swift scripts/make-icon.swift  (needs iconutil, which ships with macOS)
//
// The icon is a storage ring with one slice lifted out: the space Reclaim gives back.
// Coordinates are on a 100-point grid, the same as the design sketch; the rounded square
// fills 824 of 1024 pixels like other macOS app icons.
import AppKit

func color(_ hex: UInt32) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}

/// An arc on the ring, with angles in degrees clockwise from 12 o'clock.
func arc(center: CGPoint, radius: CGFloat, from start: CGFloat, to end: CGFloat) -> CGPath {
    let path = CGMutablePath()
    // y points down here, so increasing angles run clockwise on screen.
    path.addArc(center: center, radius: radius, startAngle: (start - 90) * .pi / 180,
                endAngle: (end - 90) * .pi / 180, clockwise: false)
    return path
}

func render(pixels: Int) -> Data {
    let context = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let scale = CGFloat(pixels) / 1024
    // Flip to y-down so the coordinates match the sketch.
    context.translateBy(x: 0, y: CGFloat(pixels))
    context.scaleBy(x: scale, y: -scale)

    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
    let shape = CGPath(roundedRect: tile, cornerWidth: 185.4, cornerHeight: 185.4, transform: nil)

    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -10 * scale), blur: 20 * scale,
                      color: CGColor(gray: 0, alpha: 0.3))
    context.addPath(shape)
    context.setFillColor(color(0x1B7F86))
    context.fillPath()
    context.restoreGState()

    context.saveGState()
    context.addPath(shape)
    context.clip()
    let gradient = CGGradient(colorsSpace: nil, colors: [color(0x3FC1B0), color(0x1B7F86)] as CFArray,
                              locations: [0, 1])!
    context.drawLinearGradient(gradient, start: CGPoint(x: 512, y: 100), end: CGPoint(x: 512, y: 924), options: [])
    context.restoreGState()

    // From here on, one unit is one point of the 100-point sketch.
    context.translateBy(x: 100, y: 100)
    context.scaleBy(x: 8.24, y: 8.24)
    context.setLineWidth(11)
    context.setLineCap(.butt)
    let center = CGPoint(x: 50, y: 52)

    context.addPath(arc(center: center, radius: 24, from: 0, to: 261))
    context.setStrokeColor(color(0xFFFFFF))
    context.strokePath()

    context.translateBy(x: -3.6, y: -4.3)
    context.addPath(arc(center: center, radius: 24, from: 275, to: 325))
    context.setStrokeColor(color(0xFFE08A))
    context.strokePath()

    let image = NSBitmapImageRep(cgImage: context.makeImage()!)
    return image.representation(using: .png, properties: [:])!
}

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    try render(pixels: size).write(to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
    try render(pixels: size * 2).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}

let output = root.appendingPathComponent("Sources/ReclaimApp/Resources/AppIcon.icns")
let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", output.path]
try iconutil.run()
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { exit(1) }
try? FileManager.default.removeItem(at: iconset)
print("Wrote \(output.path)")
