// Portrait invite GIF made from the card's cover: save-the-date photo with a slow zoom, the wax seal breathing
// with a ripple ring, and a few rising light specks. Every motion repeats a whole number of times in the loop,
// so the GIF loops without a jump, and every frame shows all the text (LINE uses the first frame as the thumbnail).
// Usage: swift share/make-cover-gif.swift dist/assets/earn-arm-save-the-date.jpg dist/assets/earn-arm-monogram.png out.gif [scale]
// A .jpg output path writes one still frame instead (used as the LINE card picture). HINT="…" changes the bottom line.
// An output path ending in / writes every frame as numbered JPEGs into that folder (FPS=30 for smooth video).
import AppKit
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
let photo = NSImage(contentsOfFile: args[1])!
let monogram = NSImage(contentsOfFile: args[2])!
let outPath = args[3]
let scale = CGFloat(Double(args.count > 4 ? args[4] : "0.5")!)
let fps = Double(ProcessInfo.processInfo.environment["FPS"] ?? "10")!, duration = 5.0
let W: CGFloat = 1024, H: CGFloat = 1536
let PW = Int(W * scale), PH = Int(H * scale)

func color(_ hex: Int, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a) }
func font(_ name: String, _ size: CGFloat) -> NSFont { NSFont(name: name, size: size) ?? NSFont.systemFont(ofSize: size) }
let cream = color(0xFFF6EC)

// White copy of the monogram (the cover shows it white on the seal).
let whiteMonogram: NSImage = {
  let img = NSImage(size: monogram.size)
  img.lockFocus()
  monogram.draw(at: .zero, from: .zero, operation: .sourceOver, fraction: 1)
  color(0xFBE0C8).set(); NSRect(origin: .zero, size: monogram.size).fill(using: .sourceAtop)
  img.unlockFocus()
  return img
}()

func text(_ s: String, font f: NSFont, color c: NSColor, centerY y: CGFloat, shadow: Bool = true) {
  let p = NSMutableParagraphStyle(); p.alignment = .center
  var attrs: [NSAttributedString.Key: Any] = [.font: f, .foregroundColor: c, .paragraphStyle: p]
  if shadow { let sh = NSShadow(); sh.shadowColor = color(0, 0.55); sh.shadowBlurRadius = 6; sh.shadowOffset = NSSize(width: 0, height: -2); attrs[.shadow] = sh }
  let a = NSAttributedString(string: s, attributes: attrs)
  let size = a.size()
  a.draw(in: NSRect(x: 0, y: y - size.height / 2, width: W, height: size.height + 6))
}

// Light specks: fixed start points, each rises and fades on its own cycle that divides the loop.
let specks: [(x: CGFloat, y: CGFloat, r: CGFloat, phase: Double)] = [
  (150, 520, 5, 0.0), (300, 760, 4, 0.35), (820, 640, 6, 0.6), (690, 880, 4, 0.15), (520, 600, 3, 0.8), (900, 980, 4, 0.5), (90, 900, 3, 0.25)
]

func frame(_ t: Double) -> CGImage {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: PW, pixelsHigh: PH, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  NSGraphicsContext.current!.imageInterpolation = .high
  let xf = NSAffineTransform(); xf.scale(by: scale); xf.concat()
  let u = t / duration

  // Photo: zoom in and back out once per loop.
  let z = 1 + 0.045 * pow(sin(Double.pi * u), 2)
  let cw = Double(photo.size.width) / z, ch = Double(photo.size.height) / z
  photo.draw(in: NSRect(x: 0, y: 0, width: W, height: H), from: NSRect(x: (Double(photo.size.width) - cw) / 2, y: (Double(photo.size.height) - ch) * 0.35, width: cw, height: ch), operation: .copy, fraction: 1)

  // Specks: two rises per loop each.
  for s in specks {
    let p = (2 * u + s.phase).truncatingRemainder(dividingBy: 1)
    let a = CGFloat(sin(Double.pi * p)) * 0.75
    let y = s.y + CGFloat(p) * 120
    let glow = NSGradient(starting: color(0xFFE9C4, a), ending: color(0xFFE9C4, 0))!
    glow.draw(fromCenter: NSPoint(x: s.x, y: y), radius: 0, toCenter: NSPoint(x: s.x, y: y), radius: s.r * 3.2, options: [])
  }

  // Dark panel at the bottom, as on the cover.
  NSGradient(colors: [color(0x2A1810, 0.9), color(0x2A1810, 0.66), color(0x2A1810, 0)], atLocations: [0, 0.55, 1], colorSpace: .sRGB)!
    .draw(in: NSRect(x: 0, y: 0, width: W, height: 720), angle: 90)

  text("With love, we invite you", font: NSFontManager.shared.convert(font("Didot", 44), toHaveTrait: .italicFontMask), color: color(0xFBE0C8), centerY: 600)
  text("ขอเรียนเชิญร่วมงานมงคลสมรส", font: font("SukhumvitSet-SemiBold", 50), color: cream, centerY: 528)

  // Seal: breathes twice per loop, with a ripple ring each breath.
  let center = NSPoint(x: W / 2, y: 310)
  let breath = 1 + 0.045 * CGFloat(sin(4 * Double.pi * u))
  let ringP = CGFloat((2 * u).truncatingRemainder(dividingBy: 1))
  let ringR = 128 + 70 * ringP
  color(0xFBE0C8, 0.55 * (1 - ringP)).setStroke()
  let ring = NSBezierPath(ovalIn: NSRect(x: center.x - ringR, y: center.y - ringR, width: ringR * 2, height: ringR * 2)); ring.lineWidth = 3; ring.stroke()

  let r: CGFloat = 118 * breath
  NSGraphicsContext.saveGraphicsState()
  let sh = NSShadow(); sh.shadowColor = color(0, 0.5); sh.shadowBlurRadius = 30; sh.shadowOffset = NSSize(width: 0, height: -14); sh.set()
  color(0x6E2E22).setFill(); NSBezierPath(ovalIn: NSRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)).fill()
  NSGraphicsContext.restoreGraphicsState()
  let sealPath = NSBezierPath(ovalIn: NSRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
  NSGradient(colors: [color(0x94503F), color(0x6E2E22), color(0x4C1C14)], atLocations: [0, 0.52, 1], colorSpace: .sRGB)!
    .draw(in: sealPath, relativeCenterPosition: NSPoint(x: -0.32, y: 0.44))
  color(0xFBE0C8, 0.4).setStroke()
  let dashed = NSBezierPath(ovalIn: NSRect(x: center.x - r + 26, y: center.y - r + 26, width: (r - 26) * 2, height: (r - 26) * 2))
  dashed.lineWidth = 3.5; dashed.setLineDash([10, 8], count: 2, phase: 0); dashed.stroke()
  let mw = 162 * breath, mh = mw * monogram.size.height / monogram.size.width
  whiteMonogram.draw(in: NSRect(x: center.x - mw / 2 + 4, y: center.y - mh / 2, width: mw, height: mh), from: .zero, operation: .sourceOver, fraction: 1)

  // Hint: softly brightens twice per loop.
  let hintA = 0.72 + 0.28 * CGFloat(sin(4 * Double.pi * u + 1.2))
  text(ProcessInfo.processInfo.environment["HINT"] ?? "แตะลิงก์ด้านล่างเพื่อเปิดการ์ดเชิญ", font: font("SukhumvitSet-Medium", 36), color: color(0xFFF6EC, hintA), centerY: 112)

  NSGraphicsContext.restoreGraphicsState()
  return rep.cgImage!
}

if outPath.hasSuffix(".jpg") {
  let jpg = NSBitmapImageRep(cgImage: frame(0)).representation(using: .jpeg, properties: [.compressionFactor: 0.86])!
  try! jpg.write(to: URL(fileURLWithPath: outPath)); print("still \(PW)x\(PH) \(jpg.count) bytes"); exit(0)
}
let count = Int(duration * fps)
if outPath.hasSuffix("/") {
  try! FileManager.default.createDirectory(atPath: outPath, withIntermediateDirectories: true)
  for i in 0..<count {
    let jpg = NSBitmapImageRep(cgImage: frame(Double(i) / fps)).representation(using: .jpeg, properties: [.compressionFactor: 0.95])!
    try! jpg.write(to: URL(fileURLWithPath: outPath + String(format: "frame-%03d.jpg", i)))
  }
  print("frames \(count) size \(PW)x\(PH) in \(outPath)"); exit(0)
}
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL, UTType.gif.identifier as CFString, count, nil)!
CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
for i in 0..<count {
  let props = [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 1 / fps, kCGImagePropertyGIFUnclampedDelayTime: 1 / fps]] as CFDictionary
  CGImageDestinationAddImage(dest, frame(Double(i) / fps), props)
}
CGImageDestinationFinalize(dest)
let still = NSBitmapImageRep(cgImage: frame(1.2)).representation(using: .png, properties: [:])!
try! still.write(to: URL(fileURLWithPath: outPath + ".still.png"))
print("frames \(count) size \(PW)x\(PH)")
