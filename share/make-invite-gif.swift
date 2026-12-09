// Animated version of the LINE preview: slow photo zoom, text appearing in turn, then fading out so the loop restarts cleanly.
import AppKit
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
let source = NSImage(contentsOfFile: args[1])!
let outPath = args[2]
let scale = CGFloat(Double(args.count > 3 ? args[3] : "0.7")!)
let fps = 10.0, duration = 5.0
let W: CGFloat = 1200, H: CGFloat = 630
let PW = Int(W * scale), PH = Int(H * scale)

func color(_ hex: Int, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a) }
func font(_ name: String, _ size: CGFloat) -> NSFont { NSFont(name: name, size: size) ?? NSFont.systemFont(ofSize: size) }
func clamp(_ v: Double) -> Double { min(1, max(0, v)) }
func ease(_ v: Double) -> Double { let x = clamp(v); return 1 - pow(1 - x, 3) }

let photoW: CGFloat = 560
let cx = photoW + (W - photoW) / 2
let brown = color(0x704331), warm = color(0x8F5B40), soft = color(0x8F7768), gold = color(0xC9A27E)
let sx = source.size.width / 1024, sy = source.size.height / 1536

// a: opacity, rise: points it slides up from, reveal: 0..1 left-to-right wipe (for the script line).
func centered(_ text: String, font f: NSFont, color c: NSColor, y: CGFloat, kern: CGFloat = 0, a: Double, rise: CGFloat = 14, reveal: Double = 1) {
  if a <= 0.001 { return }
  let p = NSMutableParagraphStyle(); p.alignment = .center
  let s = NSAttributedString(string: text, attributes: [.font: f, .foregroundColor: c.withAlphaComponent(c.alphaComponent * CGFloat(a)), .paragraphStyle: p, .kern: kern])
  let size = s.size()
  let dy = rise * CGFloat(1 - a)
  NSGraphicsContext.saveGraphicsState()
  if reveal < 1 { NSRect(x: cx - size.width / 2 - 10, y: 0, width: (size.width + 20) * CGFloat(reveal), height: H).clip() }
  s.draw(in: NSRect(x: cx - 300, y: y - size.height / 2 - dy, width: 600, height: size.height + 4))
  NSGraphicsContext.restoreGraphicsState()
}

func frame(_ t: Double) -> CGImage {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: PW, pixelsHigh: PH, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  NSGraphicsContext.current!.imageInterpolation = .high
  let xf = NSAffineTransform(); xf.scale(by: scale); xf.concat()

  color(0xFFFAF4).setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill()

  // Photo: gentle zoom in and back out over the loop (sin² so the loop point is seamless).
  let z = 1 + 0.06 * pow(sin(Double.pi * t / duration), 2)
  let cw = 698 / z, ch = 786 / z
  let cxs = 290 + 698 / 2 + 40 * (z - 1) / 0.06, cys = 786 * 0.45 // zoom toward the couple
  NSGraphicsContext.saveGraphicsState()
  NSRect(x: 0, y: 0, width: photoW, height: H).clip()
  source.draw(in: NSRect(x: 0, y: 0, width: photoW, height: H), from: NSRect(x: (cxs - cw / 2) * sx, y: max(0, cys - ch * 0.45) * sy, width: cw * sx, height: ch * sy), operation: .sourceOver, fraction: 1)
  NSGraphicsContext.restoreGraphicsState()
  NSGradient(starting: color(0xFFFAF4, 0), ending: color(0xFFFAF4, 1))!.draw(in: NSRect(x: photoW - 90, y: 0, width: 90, height: H), angle: 0)

  gold.setStroke()
  let border = NSBezierPath(rect: NSRect(x: 18, y: 18, width: W - 36, height: H - 36)); border.lineWidth = 1.5; border.stroke()

  // Text fades out together in the last 0.5 s so the next loop starts from an empty panel.
  let out = 1 - clamp((t - (duration - 0.5)) / 0.5)
  func at(_ start: Double, _ len: Double = 0.6) -> Double { ease((t - start) / len) * out }

  centered("ขอเชิญร่วมงานมงคลสมรส", font: font("SukhumvitSet-Medium", 26), color: soft, y: 520, a: at(0.15))
  centered("EARN & ARM", font: font("Didot", 66), color: brown, y: 448, kern: 3, a: at(0.45, 0.8), rise: 20)
  centered("Save the Date", font: font("SnellRoundhand-Bold", 50), color: warm, y: 372, a: out * (t > 1.0 ? 1 : 0), rise: 0, reveal: ease((t - 1.0) / 0.9))
  let d = at(1.8)
  if d > 0 {
    gold.withAlphaComponent(CGFloat(d)).setFill()
    let half = 100 * CGFloat(d)
    NSRect(x: cx - 20 - half, y: 322, width: half, height: 1).fill(); NSRect(x: cx + 20, y: 322, width: half, height: 1).fill()
    centered("♥", font: font("Didot", 16), color: color(0xB98563), y: 323, a: d, rise: 0)
  }
  centered("ครูเอิญ & ครูอาร์ม", font: font("SukhumvitSet-SemiBold", 34), color: brown, y: 272, a: at(2.0))
  centered("วันเสาร์ที่ 23 มกราคม 2570 · บุรีรัมย์", font: font("SukhumvitSet-Text", 24), color: soft, y: 222, a: at(2.25))

  // Pill appears, then breathes softly.
  let pa = at(2.6)
  if pa > 0 {
    let pulse = t > 3.2 ? 1 + 0.035 * sin((t - 3.2) * 2 * Double.pi / 1.2) : 1
    let pw = 330 * CGFloat(pulse), ph = 62 * CGFloat(pulse)
    let pill = NSRect(x: cx - pw / 2, y: 123 - ph / 2 - 10 * CGFloat(1 - pa), width: pw, height: ph)
    warm.withAlphaComponent(CGFloat(pa)).setFill(); NSBezierPath(roundedRect: pill, xRadius: ph / 2, yRadius: ph / 2).fill()
    centered("แตะลิงก์ด้านล่างเพื่อเปิดการ์ด", font: font("SukhumvitSet-SemiBold", 23), color: .white, y: 123 - 10 * CGFloat(1 - pa), a: pa, rise: 0)
  }
  NSGraphicsContext.restoreGraphicsState()
  return rep.cgImage!
}

let count = Int(duration * fps)
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL, UTType.gif.identifier as CFString, count, nil)!
CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
for i in 0..<count {
  let props = [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 1 / fps, kCGImagePropertyGIFUnclampedDelayTime: 1 / fps]] as CFDictionary
  CGImageDestinationAddImage(dest, frame(Double(i) / fps), props)
}
CGImageDestinationFinalize(dest)
// Also save one still (fully shown) for checking the layout.
let still = NSBitmapImageRep(cgImage: frame(Double(args.count > 4 ? args[4] : "4.0")!)).representation(using: .png, properties: [:])!
try! still.write(to: URL(fileURLWithPath: outPath + ".still.png"))
print("frames \(count) size \(PW)x\(PH)")
