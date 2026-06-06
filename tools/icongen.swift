import AppKit

let size = 1024
let image = NSImage(size: NSSize(width: size, height: size))
image.lockFocus()
guard let ctx = NSGraphicsContext.current?.cgContext else { fatalError("no ctx") }

// Background gradient
let cs = CGColorSpaceCreateDeviceRGB()
let bg = CGGradient(colorsSpace: cs, colors: [
    NSColor(srgbRed: 0.85, green: 0.86, blue: 0.92, alpha: 1).cgColor,
    NSColor(srgbRed: 0.66, green: 0.70, blue: 0.84, alpha: 1).cgColor
] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: size), end: CGPoint(x: 0, y: 0), options: [])

func pastel(_ index: Int) -> NSColor {
    let offset = Double(index) + 6
    let r = sin(0.42 * offset) * 55 + 200
    let g = sin(0.42 * offset + 2) * 55 + 200
    let b = sin(0.42 * offset + 4) * 55 + 200
    return NSColor(srgbRed: r / 255, green: g / 255, blue: b / 255, alpha: 1)
}

// Stacked blocks, slightly offset to evoke the tower.
let blockH: CGFloat = 118
let baseW: CGFloat = 520
let cx: CGFloat = 512
let offsets: [CGFloat] = [0, 36, -28, 22, -16, 10]
var y: CGFloat = 250
for (i, dx) in offsets.enumerated() {
    let w = baseW - CGFloat(i) * 28
    let rect = CGRect(x: cx + dx - w / 2, y: y, width: w, height: blockH - 10)
    let path = CGPath(roundedRect: rect, cornerWidth: 16, cornerHeight: 16, transform: nil)
    ctx.addPath(path)
    ctx.setFillColor(pastel(offsets.count - i).cgColor)
    ctx.fillPath()
    // top highlight
    let hl = CGRect(x: rect.minX, y: rect.maxY - 18, width: rect.width, height: 14)
    ctx.addPath(CGPath(roundedRect: hl, cornerWidth: 7, cornerHeight: 7, transform: nil))
    ctx.setFillColor(NSColor.white.withAlphaComponent(0.22).cgColor)
    ctx.fillPath()
    y += blockH
}

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("encode failed")
}
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"
try! png.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
