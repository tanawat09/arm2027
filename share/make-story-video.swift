// Facebook/Instagram Story video (1080x1920, H.264 MP4, 30 fps): the moving card cover (slow photo zoom, the seal
// breathing, light specks) in the same layout as share/earn-arm-story.jpg, with the hint line glowing softly and
// the arrow bobbing towards the empty band left for the Story link sticker. The 5 s cover loop repeats seamlessly.
// Usage:
//   HINT="" FPS=30 swift share/make-cover-gif.swift dist/assets/earn-arm-save-the-date.jpg dist/assets/earn-arm-monogram.png /tmp/frames/ 1
//   swift share/make-story-video.swift /tmp/frames/ dist/assets/earn-arm-save-the-date.jpg share/earn-arm-story.mp4 [seconds, default 15]
import AppKit
import AVFoundation
import CoreImage

let args = CommandLine.arguments
let framesDir = args[1]
let photoURL = URL(fileURLWithPath: args[2])
let outURL = URL(fileURLWithPath: args[3])
let seconds = Double(args.count > 4 ? args[4] : "15")!
let fps: Int32 = 30
let W: CGFloat = 1080, H: CGFloat = 1920

func color(_ hex: Int, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a) }
func font(_ name: String, _ size: CGFloat) -> NSFont { NSFont(name: name, size: size) ?? NSFont.systemFont(ofSize: size) }

let coverFrames: [NSImage] = try! FileManager.default.contentsOfDirectory(atPath: framesDir)
  .filter { $0.hasPrefix("frame-") && $0.hasSuffix(".jpg") }.sorted()
  .map { NSImage(contentsOfFile: framesDir + $0)! }
precondition(!coverFrames.isEmpty, "no frame-*.jpg in \(framesDir)")

// Background, drawn once: the photo filling the frame, blurred, with a warm dark wash.
let ci = CIImage(contentsOf: photoURL)!
let fill = max(W / ci.extent.width, H / ci.extent.height) * 1.15
let scaled = ci.transformed(by: CGAffineTransform(scaleX: fill, y: fill))
let blurred = scaled.clampedToExtent().applyingGaussianBlur(sigma: 38)
let bgCG = CIContext().createCGImage(blurred, from: CGRect(x: (scaled.extent.width - W) / 2, y: (scaled.extent.height - H) / 2, width: W, height: H))!
let background = NSImage(cgImage: bgCG, size: NSSize(width: W, height: H))

let cardW: CGFloat = 880, cardH = cardW * 1.5
let card = NSRect(x: (W - cardW) / 2, y: H - 200 - cardH, width: cardW, height: cardH)

func text(_ s: String, _ f: NSFont, _ c: NSColor, centerYFromTop y: CGFloat) {
  let p = NSMutableParagraphStyle(); p.alignment = .center
  let shadow = NSShadow(); shadow.shadowColor = color(0, 0.5); shadow.shadowBlurRadius = 8; shadow.shadowOffset = NSSize(width: 0, height: -2)
  let a = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c, .paragraphStyle: p, .shadow: shadow])
  let size = a.size()
  a.draw(in: NSRect(x: 0, y: H - y - size.height / 2, width: W, height: size.height + 6))
}

func render(_ i: Int, into buffer: CVPixelBuffer) {
  let t = Double(i) / Double(fps)
  CVPixelBufferLockBaseAddress(buffer, [])
  defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
  let cg = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer), space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: false)
  NSGraphicsContext.current!.imageInterpolation = .high

  background.draw(in: NSRect(x: 0, y: 0, width: W, height: H))
  NSGradient(colors: [color(0x2A140C, 0.55), color(0x3B1F14, 0.30), color(0x2A140C, 0.62)])!
    .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: 90)

  NSGraphicsContext.saveGraphicsState()
  let sh = NSShadow(); sh.shadowColor = color(0, 0.55); sh.shadowBlurRadius = 40; sh.shadowOffset = NSSize(width: 0, height: -18); sh.set()
  color(0x3B1F14).setFill(); NSBezierPath(roundedRect: card, xRadius: 30, yRadius: 30).fill()
  NSGraphicsContext.restoreGraphicsState()
  NSGraphicsContext.saveGraphicsState()
  NSBezierPath(roundedRect: card, xRadius: 30, yRadius: 30).addClip()
  coverFrames[i % coverFrames.count].draw(in: card, from: .zero, operation: .sourceOver, fraction: 1)
  NSGraphicsContext.restoreGraphicsState()
  color(0xF3D9B8, 0.55).setStroke()
  let edge = NSBezierPath(roundedRect: card.insetBy(dx: 1.5, dy: 1.5), xRadius: 29, yRadius: 29); edge.lineWidth = 3; edge.stroke()

  // Hint glows twice per 5 s loop; the arrow bobs once per second.
  let glow = 0.7 + 0.3 * CGFloat(sin(2 * Double.pi * t / 2.5))
  text(ProcessInfo.processInfo.environment["HINT"] ?? "แตะลิงก์ด้านล่างเพื่อเปิดการ์ดเชิญ", font("SukhumvitSet-Medium", 40), color(0xFFF6EC, glow), centerYFromTop: 1585)
  text("↓", font("SukhumvitSet-Medium", 44), color(0xF3D9B8), centerYFromTop: 1642 + 10 * CGFloat(sin(2 * Double.pi * t)))

  // Short fade in from black at the start.
  if t < 0.5 { color(0, CGFloat(1 - t / 0.5)).setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill() }
  NSGraphicsContext.restoreGraphicsState()
}

try? FileManager.default.removeItem(at: outURL)
let writer = try! AVAssetWriter(outputURL: outURL, fileType: .mp4)
let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
  AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: Int(W), AVVideoHeightKey: Int(H),
  AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 8_000_000, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: 30]
])
input.expectsMediaDataInRealTime = false
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
  kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: Int(W), kCVPixelBufferHeightKey as String: Int(H)
])
writer.add(input)
writer.startWriting(); writer.startSession(atSourceTime: .zero)
let total = Int(seconds * Double(fps))
for i in 0..<total {
  while !input.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.005) }
  var buffer: CVPixelBuffer?
  CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &buffer)
  render(i, into: buffer!)
  adaptor.append(buffer!, withPresentationTime: CMTime(value: CMTimeValue(i), timescale: fps))
}
input.markAsFinished()
let done = DispatchSemaphore(value: 0)
writer.finishWriting { done.signal() }
done.wait()
if writer.status != .completed { print("failed: \(String(describing: writer.error))"); exit(1) }
print("video \(Int(W))x\(Int(H)) \(total) frames \(seconds)s -> \(outURL.path)")
