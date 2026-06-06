import Foundation
import CoreGraphics
import ImageIO

// Renders the app icon as an isometric block tower matching the in-game look.
// Pure CoreGraphics + ImageIO so it outputs exactly 1024x1024 (no Retina scaling).

let size = 1024
let margin: CGFloat = 110

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                          bytesPerRow: 0, space: colorSpace,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("no context")
}

// MARK: Background (beige, subtle vertical gradient)
let bg = CGGradient(colorsSpace: colorSpace, colors: [
    CGColor(red: 0.870, green: 0.855, blue: 0.840, alpha: 1),
    CGColor(red: 0.776, green: 0.756, blue: 0.740, alpha: 1)
] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: size),
                       end: CGPoint(x: 0, y: 0), options: [])

// MARK: Isometric projection (CG coords, y up)
// world +x -> down-right, +z -> down-left, +y -> up
func project(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGPoint {
    CGPoint(x: 0.8660 * (x - z), y: y - 0.5 * (x + z))
}

struct Quad { var pts: [CGPoint]; var color: CGColor }

func mul(_ c: (CGFloat, CGFloat, CGFloat), _ f: CGFloat) -> CGColor {
    CGColor(red: min(1, c.0 * f), green: min(1, c.1 * f), blue: min(1, c.2 * f), alpha: 1)
}

// Pastel palette ported from the game's sine formula.
func palette(_ index: Int) -> (CGFloat, CGFloat, CGFloat) {
    if index == 0 { return (0.20, 0.20, 0.27) }      // dark base
    let offset = Double(index) + 7.0
    let r = (sin(0.42 * offset) * 55 + 200) / 255
    let g = (sin(0.42 * offset + 2) * 55 + 200) / 255
    let b = (sin(0.42 * offset + 4) * 55 + 200) / 255
    return (CGFloat(r), CGFloat(g), CGFloat(b))
}

// Tower definition (bottom -> top): small alternating offsets to read as "stacking".
let hx: CGFloat = 2.1, hz: CGFloat = 2.1, hy: CGFloat = 0.78
let dxs: [CGFloat] = [0.0, 0.22, -0.16, 0.12, 0.0]
let dzs: [CGFloat] = [0.0, -0.18, 0.20, -0.10, 0.0]
let count = 5

var quads: [Quad] = []
for i in 0..<count {
    let base = palette(i)
    var cx: CGFloat = 0, cz: CGFloat = 0
    for k in 0...i { cx += dxs[k]; cz += dzs[k] }
    let cy = CGFloat(i) * (hy * 2)

    let topY = cy + hy, botY = cy - hy
    let xR = cx + hx, xL = cx - hx
    let zF = cz + hz, zB = cz - hz

    // Left face (+z), then right face (+x), then top — drawn in that order.
    quads.append(Quad(pts: [
        project(xL, topY, zF), project(xR, topY, zF),
        project(xR, botY, zF), project(xL, botY, zF)
    ], color: mul(base, 0.66)))

    quads.append(Quad(pts: [
        project(xR, topY, zB), project(xR, topY, zF),
        project(xR, botY, zF), project(xR, botY, zB)
    ], color: mul(base, 0.82)))

    quads.append(Quad(pts: [
        project(xL, topY, zB), project(xR, topY, zB),
        project(xR, topY, zF), project(xL, topY, zF)
    ], color: mul(base, 1.0)))
}

// MARK: Fit-to-canvas transform
let allPts = quads.flatMap { $0.pts }
let minX = allPts.map(\.x).min()!, maxX = allPts.map(\.x).max()!
let minY = allPts.map(\.y).min()!, maxY = allPts.map(\.y).max()!
let w = maxX - minX, h = maxY - minY
let scale = (CGFloat(size) - 2 * margin) / max(w, h)
let offX = (CGFloat(size) - w * scale) / 2 - minX * scale
let offY = (CGFloat(size) - h * scale) / 2 - minY * scale
func tf(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * scale + offX, y: p.y * scale + offY) }

// MARK: Draw
ctx.setLineJoin(.round)
ctx.setLineWidth(max(2, scale * 0.03))
for q in quads {
    let path = CGMutablePath()
    path.addLines(between: q.pts.map(tf))
    path.closeSubpath()
    ctx.addPath(path)
    ctx.setFillColor(q.color)
    ctx.fillPath()
    // subtle edge to separate faces
    ctx.addPath(path)
    ctx.setStrokeColor(CGColor(red: 0, green: 0, blue: 0, alpha: 0.06))
    ctx.strokePath()
}

// MARK: Write PNG
guard let image = ctx.makeImage() else { fatalError("no image") }
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"
let url = URL(fileURLWithPath: out)
guard let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil) else {
    fatalError("no destination")
}
CGImageDestinationAddImage(dest, image, nil)
CGImageDestinationFinalize(dest)
print("wrote \(out)")
