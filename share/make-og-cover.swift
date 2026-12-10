// Link-preview picture (og:image, 1200x630) for Facebook, Messenger and LINE: the real card cover, whole and
// centred, on a soft blurred copy of the save-the-date photo. Centred so it still shows when an app crops the
// preview to a square.
// Usage:
//   HINT="" swift share/make-cover-gif.swift dist/assets/earn-arm-save-the-date.jpg dist/assets/earn-arm-monogram.png /tmp/cover.jpg 1
//   swift share/make-og-cover.swift /tmp/cover.jpg dist/assets/earn-arm-save-the-date.jpg dist/assets/earn-arm-og-cover.jpg
import AppKit
import CoreImage

let args = CommandLine.arguments
let cover = NSImage(contentsOfFile: args[1])!
let photoURL = URL(fileURLWithPath: args[2])
let outPath = args[3]
let W: CGFloat = 1200, H: CGFloat = 630

func color(_ hex: Int, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a) }
func font(_ name: String, _ size: CGFloat) -> NSFont { NSFont(name: name, size: size) ?? NSFont.systemFont(ofSize: size) }

// Background: the photo filling the frame, blurred, with a warm dark wash so the card stands out.
let ci = CIImage(contentsOf: photoURL)!
let fill = max(W / ci.extent.width, H / ci.extent.height) * 1.15
let scaled = ci.transformed(by: CGAffineTransform(scaleX: fill, y: fill))
let blurred = scaled.clampedToExtent().applyingGaussianBlur(sigma: 24)
let offset = CGPoint(x: (scaled.extent.width - W) / 2, y: (scaled.extent.height - H) / 2)
let bgCG = CIContext().createCGImage(blurred, from: CGRect(x: offset.x, y: offset.y, width: W, height: H))!

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSImage(cgImage: bgCG, size: NSSize(width: W, height: H)).draw(in: NSRect(x: 0, y: 0, width: W, height: H))
NSGradient(colors: [color(0x2A140C, 0.55), color(0x3B1F14, 0.30), color(0x2A140C, 0.62)])!
  .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: 90)

// The card cover (2:3), rounded, with a soft shadow, 24 px from the top and bottom.
let cardH: CGFloat = H - 48, cardW = cardH / 1.5
let card = NSRect(x: (W - cardW) / 2, y: 24, width: cardW, height: cardH)
NSGraphicsContext.saveGraphicsState()
let sh = NSShadow(); sh.shadowColor = color(0, 0.55); sh.shadowBlurRadius = 24; sh.shadowOffset = NSSize(width: 0, height: -10); sh.set()
color(0x3B1F14).setFill(); NSBezierPath(roundedRect: card, xRadius: 16, yRadius: 16).fill()
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: card, xRadius: 16, yRadius: 16).addClip()
cover.draw(in: card, from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
color(0xF3D9B8, 0.55).setStroke()
let edge = NSBezierPath(roundedRect: card.insetBy(dx: 1.5, dy: 1.5), xRadius: 15, yRadius: 15); edge.lineWidth = 2; edge.stroke()

NSGraphicsContext.restoreGraphicsState()
let jpg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9])!
try! jpg.write(to: URL(fileURLWithPath: outPath))
print("og \(Int(W))x\(Int(H)) \(jpg.count) bytes")
