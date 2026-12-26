import Flutter
import UIKit

final class WeatherFactory: NSObject, FlutterPlatformViewFactory {
  let messenger: FlutterBinaryMessenger
  init(_ messenger: FlutterBinaryMessenger) { self.messenger = messenger }
  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments: Any?)
    -> FlutterPlatformView
  {
    WeatherView(
      frame,
      channel: FlutterBasicMessageChannel(
        name: "yours/weather/\(id)", binaryMessenger: messenger,
        codec: FlutterStandardMessageCodec.sharedInstance()))
  }
}

private final class WeatherView: UIView, FlutterPlatformView {
  private let channel: FlutterBasicMessageChannel
  private var config = [String: Any]()
  private let particles = CALayer()
  private var moteSprite: CGImage?
  private var snowSprite: CGImage?
  private var clumpSprite: CGImage?
  private var dripSprite: CGImage?
  private var leafSprites = [CGImage]()
  func view() -> UIView { self }

  init(_ frame: CGRect, channel: FlutterBasicMessageChannel) {
    self.channel = channel
    super.init(frame: frame)
    isUserInteractionEnabled = false
    clipsToBounds = true
    channel.setMessageHandler { [weak self] message, reply in
      guard let self, let data = message as? [String: Any] else {
        reply(nil)
        return
      }
      CATransaction.begin()
      CATransaction.setDisableActions(true)
      if let tracks = data["tracks"] as? [FlutterStandardTypedData] {
        self.play(
          tracks, pool: data["pool"] as? FlutterStandardTypedData, frames: data["frames"] as! Int)
      } else {
        self.config = data
        self.ambient()
        self.layer.addSublayer(self.particles)
      }
      CATransaction.commit()
      reply(nil)
    }
  }
  required init?(coder: NSCoder) { fatalError() }
  deinit { channel.setMessageHandler(nil) }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    if window == nil {
      guard layer.speed != 0 else { return }
      let pausedTime = layer.convertTime(CACurrentMediaTime(), from: nil)
      layer.speed = 0
      layer.timeOffset = pausedTime
    } else if layer.speed == 0 {
      let pausedTime = layer.timeOffset
      layer.speed = 1
      layer.timeOffset = 0
      layer.beginTime = 0
      layer.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil) - pausedTime
    }
  }

  private var displayScale: CGFloat {
    if let s = config["scale"] as? Double, s > 0 {
      return CGFloat(min(4.0, max(1.0, s)))
    }
    let ts = traitCollection.displayScale
    return ts > 0 ? ts : 3.0
  }

  private func color(_ key: String, index: Int? = nil) -> CGColor {
    let c = index.map { (config[key] as! [Int])[$0] } ?? (config[key] as! Int)
    return UIColor(
      red: CGFloat(c >> 16 & 255) / 255, green: CGFloat(c >> 8 & 255) / 255,
      blue: CGFloat(c & 255) / 255, alpha: CGFloat(c >> 24 & 255) / 255
    ).cgColor
  }

  private func makeRGBASprite(width: CGFloat, height: CGFloat, scale: CGFloat, draw: (CGContext) -> Void)
    -> CGImage?
  {
    let pw = max(1, Int(ceil(width * scale)))
    let ph = max(1, Int(ceil(height * scale)))
    guard let cg = CGContext(
      data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else {
      return nil
    }
    draw(cg)
    return cg.makeImage()
  }

  private func prepareSprites(mood: String, scale: CGFloat) {
    moteSprite = nil
    snowSprite = nil
    clumpSprite = nil
    dripSprite = nil
    leafSprites.removeAll(keepingCapacity: true)

    switch mood {
    case "great":
      let mote = color("mote")
      moteSprite = makeRGBASprite(width: 32, height: 32, scale: scale) { cg in
        if let halo = mote.copy(alpha: mote.alpha * (41.0 / 255.0)) {
          cg.setFillColor(halo)
          cg.fillEllipse(in: CGRect(x: 0, y: 0, width: 32 * scale, height: 32 * scale))
        }
        if let core = mote.copy(alpha: mote.alpha * (230.0 / 255.0)) {
          cg.setFillColor(core)
          cg.fillEllipse(in: CGRect(x: 12 * scale, y: 12 * scale, width: 8 * scale, height: 8 * scale))
        }
      }
    case "good":
      let count = (config["leaves"] as? [Int])?.count ?? 0
      leafSprites = (0..<count).compactMap { idx in
        let fill = color("leaves", index: idx)
        return makeRGBASprite(width: 28, height: 24, scale: scale) { cg in
          cg.translateBy(x: 14 * scale, y: 12 * scale)
          cg.scaleBy(x: scale, y: -scale)
          let path = UIBezierPath()
          path.move(to: CGPoint(x: -12, y: 0))
          path.addQuadCurve(to: CGPoint(x: 12, y: 0), controlPoint: CGPoint(x: 0, y: -12 * 0.64))
          path.addQuadCurve(to: CGPoint(x: -12, y: 0), controlPoint: CGPoint(x: 0, y: 12 * 0.64))
          cg.setFillColor(fill)
          cg.addPath(path.cgPath)
          cg.fillPath()
          cg.setStrokeColor(UIColor.black.withAlphaComponent(0.18).cgColor)
          cg.setLineWidth(1.0)
          cg.setLineCap(.round)
          cg.move(to: CGPoint(x: -12 * 0.92, y: 0))
          cg.addLine(to: CGPoint(x: 12 * 0.8, y: 0))
          cg.strokePath()
        }
      }
    case "sore":
      let snow = color("snow")
      let shadow = color("shadow")
      let baseR: CGFloat = 4
      snowSprite = makeRGBASprite(width: 24, height: 24, scale: scale) { cg in
        cg.setShadow(
          offset: CGSize(width: 0, height: -(baseR / 8) * scale),
          blur: (baseR * 0.75 * 2) * scale,
          color: shadow)
        cg.setFillColor(snow)
        cg.fillEllipse(
          in: CGRect(
            x: (12 - baseR) * scale, y: (12 - baseR) * scale,
            width: 2 * baseR * scale, height: 2 * baseR * scale))
      }
      clumpSprite = makeRGBASprite(width: 32, height: 32, scale: scale) { cg in
        cg.setShadow(
          offset: CGSize(width: 0, height: -(baseR / 8) * scale),
          blur: 6 * scale,
          color: shadow)
        cg.beginTransparencyLayer(auxiliaryInfo: nil)
        cg.setFillColor(snow)
        cg.fillEllipse(in: CGRect(x: 12 * scale, y: 12 * scale, width: 8 * scale, height: 8 * scale))
        let subR = baseR * 0.7
        cg.fillEllipse(
          in: CGRect(
            x: (16 + baseR * 0.7 - subR) * scale,
            y: (16 - baseR * 0.2 - subR) * scale,
            width: 2 * subR * scale,
            height: 2 * subR * scale))
        cg.endTransparencyLayer()
      }
    case "tired":
      let drop = color("drop")
      let highlight = color("highlight")
      dripSprite = makeRGBASprite(width: 8, height: 8, scale: scale) { cg in
        cg.setFillColor(drop)
        cg.fillEllipse(in: CGRect(x: 0, y: 0, width: 8 * scale, height: 8 * scale))
        cg.setFillColor(highlight)
        let hr: CGFloat = 4 * 0.32
        cg.fillEllipse(
          in: CGRect(
            x: (4 - 4 * 0.35 - hr) * scale,
            y: (4 + 4 * 0.4 - hr) * scale,
            width: 2 * hr * scale,
            height: 2 * hr * scale))
      }
    default:
      break
    }
  }

  private func ambient() {
    layer.sublayers = nil
    particles.sublayers = nil
    let age = config["age"] as! Double
    let w = config["width"] as! Double
    let h = config["height"] as? Double ?? Double(bounds.height)
    let scale = displayScale
    let mood = config["mood"] as? String ?? ""

    particles.frame = CGRect(x: 0, y: 0, width: w, height: h)
    particles.masksToBounds = true
    particles.allowsGroupOpacity = false
    prepareSprites(mood: mood, scale: scale)

    if let occluders = config["occluders"] as? [[Double]], !occluders.isEmpty, w > 0, h > 0 {
      let path = CGMutablePath()
      path.addRect(CGRect(x: 0, y: 0, width: w, height: h))
      for o in occluders where o.count >= 5 && o[2] > 0 && o[3] > 0 {
        let r = min(o[4], min(o[2], o[3]) / 2)
        path.addRoundedRect(
          in: CGRect(x: o[0], y: o[1], width: o[2], height: o[3]),
          cornerWidth: r, cornerHeight: r)
      }
      let pw = max(1, Int(ceil(w * scale)))
      let ph = max(1, Int(ceil(h * scale)))
      if let ctx = CGContext(
        data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)
      {
        ctx.translateBy(x: 0, y: CGFloat(ph))
        ctx.scaleBy(x: scale, y: -scale)
        ctx.setFillColor(UIColor.black.cgColor)
        ctx.addPath(path)
        ctx.fillPath(using: .evenOdd)
        let mask = CALayer()
        mask.frame = CGRect(x: 0, y: 0, width: w, height: h)
        mask.contents = ctx.makeImage()
        particles.mask = mask
      } else {
        particles.mask = nil
      }
    } else {
      particles.mask = nil
    }

    func cycle(_ layer: CALayer, _ field: String, _ duration: Double, _ value: (Double) -> Double) {
      let a = CAKeyframeAnimation(keyPath: field)
      a.values = (0...96).map { value(Double($0) * duration / 96) }
      a.duration = duration
      a.repeatCount = .infinity
      layer.add(a, forKey: field)
    }
    func gradient(_ key: String, _ rect: CGRect) -> CAGradientLayer {
      let g = CAGradientLayer()
      g.type = .radial
      g.frame = rect
      g.startPoint = CGPoint(x: 0.5, y: 0.5)
      g.endPoint = CGPoint(x: 1, y: 1)
      g.colors = [color(key), color(key).copy(alpha: 0)!]
      return g
    }
    if mood == "great" {
      let glow = gradient("glow", CGRect(x: w * 0.84 - 320, y: 70 - 320, width: 640, height: 640))
      layer.addSublayer(glow)
      cycle(glow, "transform.scale", 2 * .pi / 0.7) { 1 + 0.04 * sin((age + $0) * 0.7) }
    }
    guard let texture = config["fog"] as? FlutterStandardTypedData else { return }
    let image = UIImage(data: texture.data)?.cgImage
    let width = config["fogWidth"] as! Double
    for row in config["layers"] as! [[Double]] {
      let fog = CALayer()
      fog.bounds = CGRect(x: 0, y: 0, width: 2 * width, height: row[3])
      fog.allowsGroupOpacity = false
      let stripAlpha = Float(row[2])
      for i in 0...1 {
        let strip = CALayer()
        strip.contents = image
        strip.opacity = stripAlpha
        strip.frame = CGRect(x: Double(i) * width, y: 0, width: width, height: row[3])
        fog.addSublayer(strip)
      }
      layer.addSublayer(fog)
      let a = CABasicAnimation(keyPath: "position.x")
      a.fromValue = width
      a.toValue = 0
      a.duration = width / row[1]
      a.timeOffset = age + row[4] * a.duration
      a.repeatCount = .infinity
      fog.add(a, forKey: "drift")
      cycle(fog, "position.y", 2 * .pi / 0.15) { row[0] + 6 * sin((age + $0) * 0.15 + row[4] * 6) }
    }
    if let l = config["ledge"] as? [Double], l[2] > l[0] {
      let clip = CALayer()
      clip.frame = CGRect(x: l[0], y: l[1] - 20, width: l[2] - l[0], height: 22)
      clip.masksToBounds = true
      let g = gradient("edge", CGRect(x: 0, y: 0, width: clip.bounds.width, height: 40))
      clip.addSublayer(g)
      layer.addSublayer(clip)
    }
  }

  private func play(
    _ tracks: [FlutterStandardTypedData], pool: FlutterStandardTypedData?, frames: Int
  ) {
    let mood = config["mood"] as! String
    let start = CACurrentMediaTime()
    let scale = displayScale
    particles.sublayers = nil
    for track in tracks {
      track.data.withUnsafeBytes { raw in
        let t = raw.bindMemory(to: Float.self)
        let count = Int(t[1])
        let kind = Int(t[2])
        let r = CGFloat(t[3])
        let streak = mood == "tired" && kind == 0
        if streak && count == 1 && Int(t[0]) + count <= frames {
          return
        }
        let item = CALayer()
        item.allowsGroupOpacity = false
        item.position = CGPoint(x: -100, y: -100)
        particles.addSublayer(item)
        func animate(_ target: CALayer, _ field: String, _ value: (Int) -> Any) {
          let a = CAKeyframeAnimation(keyPath: field)
          // Rain streaks have constant velocity until they hit a surface.
          a.values =
            streak ? [value(7), value(count == 1 ? 7 : 12)] : (0..<count).map { value(7 + $0 * 5) }
          a.beginTime = start + Double(t[0]) / Double(frames)
          a.duration = Double(max(1, count - 1)) / Double(frames)
          if Int(t[0]) + count > frames {
            a.fillMode = .forwards
            a.isRemovedOnCompletion = false
          }
          target.add(a, forKey: field)
        }
        animate(item, "position") {
          NSValue(cgPoint: CGPoint(x: CGFloat(t[$0]), y: CGFloat(t[$0 + 1])))
        }
        if mood == "great" || (mood == "tired" && kind == 1) {
          animate(item, "opacity") { t[$0 + 2] }
        } else {
          item.opacity = t[9]
        }
        switch mood {
        case "great":
          if (0..<count).contains(where: { t[10 + $0 * 5] > 0 }) {
            let glow = CALayer()
            glow.bounds = CGRect(x: 0, y: 0, width: 8 * r, height: 8 * r)
            glow.contents = moteSprite
            item.addSublayer(glow)
            let moteColor = color("mote")
            for horizontal in [true, false] {
              let bar = CALayer()
              bar.backgroundColor = moteColor
              bar.opacity = 0.7
              bar.bounds = CGRect(x: 0, y: 0, width: horizontal ? 2 : 1, height: horizontal ? 1 : 2)
              item.addSublayer(bar)
              animate(bar, horizontal ? "transform.scale.x" : "transform.scale.y") { t[$0 + 3] }
            }
          } else {
            item.bounds = CGRect(x: 0, y: 0, width: 8 * r, height: 8 * r)
            item.contents = moteSprite
          }
        case "good":
          if !leafSprites.isEmpty {
            let k = r / 12
            item.bounds = CGRect(x: 0, y: 0, width: 28 * k, height: 24 * k)
            item.contents = leafSprites[max(0, Int(t[4])) % leafSprites.count]
          }
          animate(item, "transform.rotation") { t[$0 + 3] }
          animate(item, "transform.scale.y") { t[$0 + 4] }
        case "sore":
          if kind == 0 {
            let s = 6 * r
            item.bounds = CGRect(x: 0, y: 0, width: s, height: s)
            item.contents = snowSprite
          } else {
            let s = 8 * r
            item.bounds = CGRect(x: 0, y: 0, width: s, height: s)
            item.contents = clumpSprite
          }
        default:
          if streak {
            let dx = CGFloat(t[6])
            let dy = CGFloat(t[5])
            let thickness = config["rainWidth"] as! Double
            item.anchorPoint = CGPoint(x: 0.5, y: 1)
            item.bounds = CGRect(x: 0, y: 0, width: thickness, height: hypot(dx, dy))
            item.cornerRadius = thickness / 2
            item.backgroundColor = color("rain")
            item.setAffineTransform(CGAffineTransform(rotationAngle: atan2(-dx, dy)))
          } else if kind == 1 {
            item.bounds = CGRect(x: 0, y: 0, width: 2, height: 2)
            item.cornerRadius = 1
            item.backgroundColor = color("rain")
          } else {
            item.bounds = CGRect(x: 0, y: 0, width: 2 * r, height: 2 * r)
            item.contents = dripSprite
            animate(item, "transform.scale.y") { t[$0 + 4] }
          }
        }
      }
    }
    guard let pool, let l = config["ledge"] as? [Double], l[2] - l[0] > 2 * l[3] + 1 else { return }
    pool.data.withUnsafeBytes { raw in
      let bins = raw.bindMemory(to: Float.self)
      guard bins.contains(where: { $0 > 0.05 }) else { return }
      let n = bins.count / (frames + 1)
      let left = l[0] + l[3]
      let right = l[2] - l[3]
      let step = (right - left) / Double(n)
      let snow = mood == "sore"
      for fill in snow ? [true] : [true, false] {
        let surface = CAShapeLayer()
        surface.contentsScale = scale
        surface.fillColor = fill ? color(snow ? "snow" : "pool") : nil
        if !fill {
          surface.strokeColor = color("highlight")
          surface.lineCap = .round
          surface.lineJoin = .round
        }
        if snow {
          surface.shadowColor = color("shadow")
          surface.shadowOpacity = 1
          surface.shadowOffset = CGSize(width: 0, height: 1)
          surface.shadowRadius = 3
        }
        let a = CAKeyframeAnimation(keyPath: "path")
        var paths = [CGPath]()
        paths.reserveCapacity(frames + 1)
        for frame in 0...frames {
          let path = CGMutablePath()
          let floor = l[1] + (snow ? 0.6 : 0.8)
          if fill {
            path.move(to: CGPoint(x: left - 3, y: floor))
            var last = CGPoint.zero
            for i in 0..<n {
              let p = CGPoint(
                x: left + (Double(i) + 0.5) * step, y: l[1] - Double(bins[frame * n + i]))
              if i == 0 {
                path.addLine(to: p)
              } else {
                path.addQuadCurve(
                  to: CGPoint(x: (p.x + last.x) / 2, y: (p.y + last.y) / 2), control: last)
              }
              last = p
            }
            path.addLine(to: last)
            path.addLine(to: CGPoint(x: right + 3, y: floor))
            path.closeSubpath()
          } else {
            // Only stroke contiguous wet runs so dry ledge segments never show a white line.
            var i = 0
            while i < n {
              if bins[frame * n + i] <= 0.05 {
                i += 1
                continue
              }
              let runStart = i
              while i < n && bins[frame * n + i] > 0.05 { i += 1 }
              let runEnd = i - 1
              let startX = left + Double(runStart) * step
              var last = CGPoint(x: startX, y: l[1])
              path.move(to: last)
              for j in runStart...runEnd {
                let p = CGPoint(
                  x: left + (Double(j) + 0.5) * step, y: l[1] - Double(bins[frame * n + j]))
                path.addQuadCurve(
                  to: CGPoint(x: (p.x + last.x) / 2, y: (p.y + last.y) / 2), control: last)
                last = p
              }
              let endX = left + Double(runEnd + 1) * step
              let endPt = CGPoint(x: endX, y: l[1])
              path.addQuadCurve(to: endPt, control: last)
            }
          }
          paths.append(path)
        }
        a.values = paths
        a.beginTime = start
        a.duration = 1
        a.fillMode = .forwards
        a.isRemovedOnCompletion = false
        surface.path = paths.last
        surface.add(a, forKey: "pool")
        if snow {
          let sa = CAKeyframeAnimation(keyPath: "shadowPath")
          sa.values = paths
          sa.beginTime = start
          sa.duration = 1
          sa.fillMode = .forwards
          sa.isRemovedOnCompletion = false
          surface.shadowPath = paths.last
          surface.add(sa, forKey: "poolShadow")
        }
        particles.addSublayer(surface)
      }
    }
  }
}
