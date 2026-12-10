// Facebook/Instagram Story picture (1080x1920): the card cover in the middle on a soft blurred copy of the
// save-the-date photo, a line pointing down, and an empty band near the bottom for the Story link sticker.
// The top ~200 px and bottom ~140 px stay free of text, where the Story app draws its own header and reply bar.
// Usage:
//   HINT="" swift share/make-cover-gif.swift dist/assets/earn-arm-save-the-date.jpg dist/assets/earn-arm-monogram.png /tmp/cover.jpg 1
//   swift share/make-story.swift /tmp/cover.jpg dist/assets/earn-arm-save-the-date.jpg share/earn-arm-story.jpg
import AppKit
import CoreImage

let args = CommandLine.arguments
let cover = NSImage(contentsOfFile: args[1])!
let photoURL = URL(fileURLWithPath: args[2])
let outPath = args[3]
let W: CGFloat = 1080, H: CGFloat = 1920

func color(_ hex: Int, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a) }
func font(_ name: String, _ size: CGFloat) -> NSFont { NSFont(name: name, size: size) ?? NSFont.systemFont(ofSize: size) }

// Background: the photo filling the frame, blurred, with a warm dark wash so the card stands out.
let ci = CIImage(contentsOf: photoURL)!
let fill = max(W / ci.extent.width, H / ci.extent.height) * 1.15
let scaled = ci.transformed(by: CGAffineTransform(scaleX: fill, y: fill))
let blurred = scaled.clampedToExtent().applyingGaussianBlur(sigma: 38)
let offset = CGPoint(x: (scaled.extent.width - W) / 2, y: (scaled.extent.height - H) / 2)
let bgCG = CIContext().createCGImage(blurred, from: CGRect(x: offset.x, y: offset.y, width: W, height: H))!

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSImage(cgImage: bgCG, size: NSSize(width: W, height: H)).draw(in: NSRect(x: 0, y: 0, width: W, height: H))
NSGradient(colors: [color(0x2A140C, 0.55), color(0x3B1F14, 0.30), color(0x2A140C, 0.62)])!
  .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: 90)

// The card cover (2:3), rounded, with a soft shadow. Top edge 200 px from the top of the frame.
let cardW: CGFloat = 880, cardH = cardW * 1.5
let card = NSRect(x: (W - cardW) / 2, y: H - 200 - cardH, width: cardW, height: cardH)
NSGraphicsContext.saveGraphicsState()
let sh = NSShadow(); sh.shadowColor = color(0, 0.55); sh.shadowBlurRadius = 40; sh.shadowOffset = NSSize(width: 0, height: -18); sh.set()
color(0x3B1F14).setFill(); NSBezierPath(roundedRect: card, xRadius: 30, yRadius: 30).fill()
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: card, xRadius: 30, yRadius: 30).addClip()
cover.draw(in: card, from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
color(0xF3D9B8, 0.55).setStroke()
let edge = NSBezierPath(roundedRect: card.insetBy(dx: 1.5, dy: 1.5), xRadius: 29, yRadius: 29); edge.lineWidth = 3; edge.stroke()

// Line under the card pointing at the sticker band.
func text(_ s: String, _ f: NSFont, _ c: NSColor, centerYFromTop y: CGFloat) {
  let p = NSMutableParagraphStyle(); p.alignment = .center
  let shadow = NSShadow(); shadow.shadowColor = color(0, 0.5); shadow.shadowBlurRadius = 8; shadow.shadowOffset = NSSize(width: 0, height: -2)
  let a = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c, .paragraphStyle: p, .shadow: shadow])
  let size = a.size()
  a.draw(in: NSRect(x: 0, y: H - y - size.height / 2, width: W, height: size.height + 6))
}
text(ProcessInfo.processInfo.environment["HINT"] ?? "แตะลิงก์ด้านล่างเพื่อเปิดการ์ดเชิญ", font("SukhumvitSet-Medium", 40), color(0xFFF6EC), centerYFromTop: 1585)
text("↓", font("SukhumvitSet-Medium", 44), color(0xF3D9B8), centerYFromTop: 1640)
// 1680–1790 from the top is left empty for the link sticker.

NSGraphicsContext.restoreGraphicsState()
let jpg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9])!
try! jpg.write(to: URL(fileURLWithPath: outPath))
print("story \(Int(W))x\(Int(H)) \(jpg.count) bytes")
