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

  private func color(_ key: String, index: Int? = nil) -> CGColor {
    let c = index.map { (config[key] as! [Int])[$0] } ?? (config[key] as! Int)
    return UIColor(
      red: CGFloat(c >> 16 & 255) / 255, green: CGFloat(c >> 8 & 255) / 255,
      blue: CGFloat(c & 255) / 255, alpha: CGFloat(c >> 24 & 255) / 255
    ).cgColor
  }

  private func ambient() {
    layer.sublayers = nil
    let age = config["age"] as! Double
    let w = config["width"] as! Double
    let h = config["height"] as? Double ?? Double(bounds.height)
    if let occluders = config["occluders"] as? [[Double]], !occluders.isEmpty {
      let path = CGMutablePath()
      path.addRect(CGRect(x: 0, y: 0, width: w, height: h))
      for o in occluders where o.count >= 5 && o[2] > 0 && o[3] > 0 {
        let r = min(o[4], min(o[2], o[3]) / 2)
        path.addRoundedRect(
          in: CGRect(x: o[0], y: o[1], width: o[2], height: o[3]),
          cornerWidth: r, cornerHeight: r)
      }
      let mask = CAShapeLayer()
      mask.fillRule = .evenOdd
      mask.path = path
      particles.mask = mask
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
      layer.addSublayer(g)
      return g
    }
    if config["mood"] as? String == "great" {
      let glow = gradient("glow", CGRect(x: w * 0.84 - 320, y: 70 - 320, width: 640, height: 640))
      cycle(glow, "transform.scale", 2 * .pi / 0.7) { 1 + 0.04 * sin((age + $0) * 0.7) }
    }
    guard let texture = config["fog"] as? FlutterStandardTypedData else { return }
    let image = UIImage(data: texture.data)?.cgImage
    let width = config["fogWidth"] as! Double
    for row in config["layers"] as! [[Double]] {
      let fog = CALayer()
      fog.bounds = CGRect(x: 0, y: 0, width: 2 * width, height: row[3])
      fog.opacity = Float(row[2])
      for i in 0...1 {
        let strip = CALayer()
        strip.contents = image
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
    if let l = config["ledge"] as? [Double] {
      let g = gradient("edge", CGRect(x: l[0], y: l[1] - 20, width: l[2] - l[0], height: 40))
      let mask = CALayer()
      mask.backgroundColor = UIColor.black.cgColor
      mask.frame = CGRect(x: 0, y: 0, width: g.bounds.width, height: 22)
      g.mask = mask
    }
  }

  private func play(
    _ tracks: [FlutterStandardTypedData], pool: FlutterStandardTypedData?, frames: Int
  ) {
    let mood = config["mood"] as! String
    let start = CACurrentMediaTime()
    let scale = window?.screen.scale ?? UIScreen.main.scale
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
        func dot(
          _ radius: CGFloat, _ key: String, x: CGFloat = 0, y: CGFloat = 0, opacity: Float = 1
        ) {
          let circle = CALayer()
          circle.frame = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
          circle.cornerRadius = radius
          circle.backgroundColor = color(key)
          circle.opacity = opacity
          item.addSublayer(circle)
        }
        func shape(
          _ path: UIBezierPath, _ fill: CGColor?, _ stroke: CGColor? = nil, _ width: CGFloat = 1
        ) {
          let s = CAShapeLayer()
          s.path = path.cgPath
          s.fillColor = fill
          s.strokeColor = stroke
          s.lineWidth = width
          s.lineCap = .round
          item.addSublayer(s)
        }
        switch mood {
        case "great":
          dot(4 * r, "mote", opacity: 41 / 255)
          dot(r, "mote", opacity: 230 / 255)
          if (0..<count).contains(where: { t[10 + $0 * 5] > 0 }) {
            for horizontal in [true, false] {
              let bar = CALayer()
              bar.backgroundColor = color("mote")
              bar.opacity = 0.7
              bar.bounds = CGRect(x: 0, y: 0, width: horizontal ? 2 : 1, height: horizontal ? 1 : 2)
              item.addSublayer(bar)
              animate(bar, horizontal ? "transform.scale.x" : "transform.scale.y") { t[$0 + 3] }
            }
          }
        case "good":
          let path = UIBezierPath()
          path.move(to: CGPoint(x: -r, y: 0))
          path.addQuadCurve(to: CGPoint(x: r, y: 0), controlPoint: CGPoint(x: 0, y: -r * 0.64))
          path.addQuadCurve(to: CGPoint(x: -r, y: 0), controlPoint: CGPoint(x: 0, y: r * 0.64))
          shape(path, color("leaves", index: Int(t[4])))
          let line = UIBezierPath()
          line.move(to: CGPoint(x: -r * 0.92, y: 0))
          line.addLine(to: CGPoint(x: r * 0.8, y: 0))
          shape(line, nil, UIColor.black.withAlphaComponent(0.18).cgColor, 0.8)
          animate(item, "transform.rotation") { t[$0 + 3] }
          animate(item, "transform.scale.y") { t[$0 + 4] }
        case "sore":
          dot(r, "snow")
          if kind != 0 { dot(r * 0.7, "snow", x: r * 0.7, y: r * 0.2) }
          item.contentsScale = scale
          item.shadowColor = color("shadow")
          item.shadowOpacity = 1
          item.shadowOffset = CGSize(width: 0, height: r / 8)
          item.shadowRadius = kind == 0 ? r * 0.75 : 3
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
            dot(r, "drop")
            dot(r * 0.32, "highlight", x: -r * 0.35, y: -r * 0.4)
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
        for frame in 0...frames {
          let path = CGMutablePath()
          let floor = l[1] + (snow ? 0.6 : 0.8)
          if fill { path.move(to: CGPoint(x: left - 3, y: floor)) }
          var last = CGPoint.zero
          for i in 0..<n {
            let p = CGPoint(
              x: left + (Double(i) + 0.5) * step, y: l[1] - Double(bins[frame * n + i]))
            if i == 0 {
              if fill { path.addLine(to: p) } else { path.move(to: p) }
            } else {
              path.addQuadCurve(
                to: CGPoint(x: (p.x + last.x) / 2, y: (p.y + last.y) / 2), control: last)
            }
            last = p
          }
          path.addLine(to: last)
          if fill {
            path.addLine(to: CGPoint(x: right + 3, y: floor))
            path.closeSubpath()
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
        particles.addSublayer(surface)
      }
    }
  }
}
