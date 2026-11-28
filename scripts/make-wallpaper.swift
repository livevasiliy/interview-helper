#!/usr/bin/env swift
// Generates the abstract desktop wallpaper used in the landing page mockups (docs/assets/wallpaper.jpg).
// Original artwork made from code, so it has no third-party licence. Usage: swift scripts/make-wallpaper.swift docs/assets/wallpaper.jpg
import AppKit

let w = 1600, h = 1000
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "wallpaper.jpg"
let space = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }

func rgb(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> CGColor {
    CGColor(colorSpace: space, components: [r / 255, g / 255, b / 255, a])!
}

// Base: deep indigo to violet.
let base = CGGradient(colorsSpace: space, colors: [rgb(18, 24, 64), rgb(66, 40, 120)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(base, start: CGPoint(x: 0, y: CGFloat(h)), end: CGPoint(x: CGFloat(w), y: 0), options: [])

// Soft glowing blobs.
func blob(_ x: Double, _ y: Double, _ radius: Double, _ color: (Double, Double, Double), _ alpha: Double) {
    let g = CGGradient(colorsSpace: space,
                       colors: [rgb(color.0, color.1, color.2, alpha), rgb(color.0, color.1, color.2, 0)] as CFArray,
                       locations: [0, 1])!
    ctx.drawRadialGradient(g, startCenter: CGPoint(x: x, y: y), startRadius: 0,
                           endCenter: CGPoint(x: x, y: y), endRadius: radius, options: [])
}
blob(1250, 820, 900, (255, 92, 150), 0.85)
blob(300, 780, 800, (64, 120, 255), 0.8)
blob(800, 150, 900, (40, 210, 220), 0.55)
blob(1450, 200, 650, (255, 170, 80), 0.55)
blob(120, 160, 600, (120, 70, 230), 0.7)

// Flowing translucent ribbons.
func ribbon(_ y0: Double, _ amp: Double, _ phase: Double, _ thickness: Double, _ color: CGColor) {
    let path = CGMutablePath()
    let steps = 160
    for i in 0...steps {
        let x = Double(i) / Double(steps) * Double(w)
        let y = y0 + amp * sin(x / 260 + phase) + amp * 0.4 * sin(x / 110 + phase * 2)
        i == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
    }
    for i in stride(from: steps, through: 0, by: -1) {
        let x = Double(i) / Double(steps) * Double(w)
        let y = y0 + thickness + amp * sin(x / 260 + phase + 0.5) + amp * 0.4 * sin(x / 110 + phase * 2 + 0.7)
        path.addLine(to: CGPoint(x: x, y: y))
    }
    path.closeSubpath()
    ctx.addPath(path)
    ctx.setFillColor(color)
    ctx.fillPath()
}
ribbon(300, 70, 0.3, 120, rgb(255, 255, 255, 0.06))
ribbon(480, 90, 1.4, 160, rgb(255, 255, 255, 0.07))
ribbon(660, 60, 2.2, 110, rgb(255, 255, 255, 0.05))
ribbon(820, 80, 3.1, 180, rgb(20, 20, 60, 0.12))

guard let image = ctx.makeImage() else { exit(1) }
let rep = NSBitmapImageRep(cgImage: image)
guard let data = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.82]) else { exit(1) }
try! data.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
