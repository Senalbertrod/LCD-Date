//
//  make-icon.swift
//  LCD Date
//
//  Writes a year onto the app icon, for the new icon every December.
//  It starts from icon-no-year.png (the icon with the year left blank) and
//  draws the year in Menlo Bold, in the same dark green with the same soft
//  shadow as the first icon (2026). Menlo's 0 has a slash, but the icon's 0
//  has a dot, so every 0 is replaced with zero.png, the dotted 0 cut from
//  the first icon. The result is 1024x1024 with no transparency.
//
//  Make the new icon and put it in both places the app uses
//  (the iPhone wrapper and the Apple Watch app):
//      swift IconMaker/make-icon.swift 2028
//
//  Just make a picture to look at, without changing the app:
//      swift IconMaker/make-icon.swift 2028 ~/Desktop/icon-2028.png
//

import AppKit
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard args.count >= 2, let year = Int(args[1]), (2000...9999).contains(year) else {
    print("Usage: swift IconMaker/make-icon.swift YEAR [output.png]")
    exit(1)
}

// The project folder is the one above this script.
let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let project = folder.deletingLastPathComponent()
let outputs: [URL] = args.count >= 3
    ? [URL(fileURLWithPath: (args[2] as NSString).expandingTildeInPath)]
    : [project.appendingPathComponent("LCD Date/Assets.xcassets/AppIcon.appiconset/AppIcon.png"),
       project.appendingPathComponent("LCD Date Watch App/Assets.xcassets/AppIcon.appiconset/AppIcon.png")]

// How the year looks, measured from the first icon (2026).
let font = NSFont(name: "Menlo-Bold", size: 139.13)!
let text = [74.0, 88, 62]           // dark green, red/green/blue from 0 to 255
let color = NSColor(srgbRed: text[0] / 255, green: text[1] / 255, blue: text[2] / 255, alpha: 1)
let shadowBlur = 40.0
let shadowAlpha = 0.35
let inkTopLeft = (x: 352, y: 692)   // where the top-left of "2026" starts, in pixels from the top-left
let zeroTopLeft = (x: 434, y: 689)  // where zero.png was cut from: the 0 in "2026", the second digit

let size = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let source = CGImageSourceCreateWithURL(folder.appendingPathComponent("icon-no-year.png") as CFURL, nil)!
let blank = CGImageSourceCreateImageAtIndex(source, 0, nil)!

func newContext() -> CGContext {
    CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
              space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
}

/// Draws text, with or without the soft shadow. With shadowOnly, the letters are
/// drawn far off to the side and only their shadow lands at `point`.
func draw(_ text: String, in context: CGContext, at point: NSPoint, color: NSColor, shadow: Bool, shadowOnly: Bool = false) {
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    var attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
    let away = shadowOnly ? 3000.0 : 0
    if shadow {
        let s = NSShadow()
        s.shadowBlurRadius = shadowBlur
        s.shadowOffset = NSSize(width: away, height: 0)
        s.shadowColor = color.withAlphaComponent(shadowAlpha)
        attributes[.shadow] = s
    }
    (text as NSString).draw(at: NSPoint(x: point.x - away, y: point.y), withAttributes: attributes)
    NSGraphicsContext.restoreGraphicsState()
}

// Find where to draw so the ink lands where "2026" was. Menlo's digits are
// all the same width, so every four-digit year lines up the same way.
let probe = newContext()
probe.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
probe.fill(CGRect(x: 0, y: 0, width: size, height: size))
draw("2026", in: probe, at: NSPoint(x: 300, y: 300), color: .black, shadow: false)
let pixels = probe.data!.bindMemory(to: UInt8.self, capacity: size * size * 4)
var left = size, top = size
for y in 0..<size {
    for x in 0..<size where pixels[(y * size + x) * 4] < 128 {
        left = min(left, x)
        top = min(top, y)
    }
}
let origin = NSPoint(x: 300 + Double(inkTopLeft.x - left), y: 300 - Double(inkTopLeft.y - top))

let icon = newContext()
icon.draw(blank, in: CGRect(x: 0, y: 0, width: size, height: size))
// Each digit in its place. A 0 gets only its shadow here; its dotted shape comes next.
let digitWidth = ("0" as NSString).size(withAttributes: [.font: font]).width
let digits = Array(String(year))
for (index, digit) in digits.enumerated() {
    let point = NSPoint(x: origin.x + Double(index) * digitWidth, y: origin.y)
    draw(String(digit), in: icon, at: point, color: color, shadow: true, shadowOnly: digit == "0")
}

// The dotted 0: from zero.png, take only how much darker each pixel is than
// what's behind it, and paint that much of the text color. Its old
// neighbors' shadow in zero.png is left behind, so no box shows around it.
let zero = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(folder.appendingPathComponent("zero.png") as CFURL, nil)!, 0, nil)!
let zeroContext = CGContext(data: nil, width: zero.width, height: zero.height, bitsPerComponent: 8, bytesPerRow: zero.width * 4,
                            space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
zeroContext.draw(zero, in: CGRect(x: 0, y: 0, width: zero.width, height: zero.height))
let zeroPixels = zeroContext.data!.bindMemory(to: UInt8.self, capacity: zero.width * zero.height * 4)
let iconPixels = icon.data!.bindMemory(to: UInt8.self, capacity: size * size * 4)
func brightness(_ p: UnsafeMutablePointer<UInt8>, _ i: Int) -> Double { (Double(p[i]) + Double(p[i + 1]) + Double(p[i + 2])) / 3 }
for (index, digit) in digits.enumerated() where digit == "0" {
    let left = zeroTopLeft.x + Int(((Double(index) - 1) * digitWidth).rounded())
    for y in 0..<zero.height {
        for x in 0..<zero.width {
            let z = (y * zero.width + x) * 4, i = ((zeroTopLeft.y + y) * size + left + x) * 4
            let behind = brightness(iconPixels, i)
            var amount = (behind - brightness(zeroPixels, z)) / (behind - text.reduce(0, +) / 3)
            amount = amount < 0.1 ? 0 : min(1, amount)
            for k in 0..<3 { iconPixels[i + k] = UInt8((text[k] * amount + Double(iconPixels[i + k]) * (1 - amount)).rounded()) }
        }
    }
}
let image = icon.makeImage()!

for url in outputs {
    let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { print("Couldn't write \(url.path)"); exit(1) }
    print("Wrote \(year) icon: \(url.path)")
}
