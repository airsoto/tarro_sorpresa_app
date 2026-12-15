import AppKit
import Foundation

let dir = "Sources/Assets.xcassets/AppIcon.appiconset"
try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
let image = NSImage(size: NSSize(width: 1024, height: 1024))
image.lockFocus()
NSColor(calibratedRed: 0.96, green: 0.91, blue: 0.84, alpha: 1).setFill()
NSBezierPath(rect: NSRect(x: 0, y: 0, width: 1024, height: 1024)).fill()
let jar = NSBezierPath(roundedRect: NSRect(x: 245, y: 180, width: 534, height: 630), xRadius: 100, yRadius: 100)
NSColor(calibratedRed: 0.83, green: 0.93, blue: 0.95, alpha: 1).setFill()
jar.fill()
NSColor(calibratedRed: 0.39, green: 0.57, blue: 0.62, alpha: 1).setStroke()
jar.lineWidth = 18
jar.stroke()
let colors: [NSColor] = [.systemPink, .systemYellow, .systemGreen, .systemPurple, .systemOrange]
for i in 0..<5 {
    colors[i].withAlphaComponent(0.65).setFill()
    let x = 300 + (i % 2) * 205
    let y = 235 + (i / 2) * 145
    NSBezierPath(rect: NSRect(x: x, y: y, width: 195, height: 120)).fill()
}
NSColor(calibratedWhite: 0.45, alpha: 1).setFill()
NSBezierPath(roundedRect: NSRect(x: 230, y: 755, width: 564, height: 90), xRadius: 18, yRadius: 18).fill()
image.unlockFocus()
let bitmap = NSBitmapImageRep(data: image.tiffRepresentation!)!
try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: dir + "/AppIcon.png"))
let contents = """
{"images":[{"filename":"AppIcon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}
"""
try contents.write(toFile: dir + "/Contents.json", atomically: true, encoding: .utf8)
try "{\"info\":{\"author\":\"xcode\",\"version\":1}}".write(toFile: "Sources/Assets.xcassets/Contents.json", atomically: true, encoding: .utf8)
