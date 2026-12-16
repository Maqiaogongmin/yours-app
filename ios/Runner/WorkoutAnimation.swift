import Flutter
import UIKit

final class WorkoutAnimationFactory: NSObject, FlutterPlatformViewFactory {
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    let view = WorkoutAnimation(frame: frame)
    let params = args as! [String: Any]
    if let asset = params["asset"] as? String {
      view.float(asset: asset, sprites: params["sprites"] as! [[String: Any]])
    } else if let rgb = params["color"] as? Int {
      view.pulse(rgb: rgb, period: params["period"] as! Double)
    } else {
      view.drain(params)
    }
    return view
  }
}

private final class WorkoutAnimation: UIImageView, FlutterPlatformView {
  private var animate: (() -> Void)?
  func view() -> UIView { self }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    NotificationCenter.default.removeObserver(
      self, name: UIApplication.didBecomeActiveNotification, object: nil)
    if window != nil {
      NotificationCenter.default.addObserver(
        self, selector: #selector(resume),
        name: UIApplication.didBecomeActiveNotification, object: nil)
      resume()
    }
  }

  @objc private func resume() { animate?() }

  func float(asset: String, sprites: [[String: Any]]) {
    let path = FlutterDartProject.lookupKey(forAsset: asset)
    let image = UIImage(named: path)?.cgImage
    for sprite in sprites {
      let size = sprite["size"] as! Double
      let item = CALayer()
      item.bounds = CGRect(x: 0, y: 0, width: size, height: size)
      item.contents = image
      layer.addSublayer(item)
      for (key, field) in [
        ("position.x", "x"), ("position.y", "y"), ("transform.rotation", "angle"),
      ] {
        let animation = CAKeyframeAnimation(keyPath: key)
        let values = sprite[field] as! FlutterStandardTypedData
        animation.values = values.data.withUnsafeBytes { raw in
          raw.bindMemory(to: Double.self).map { $0 + (field == "angle" ? 0 : size / 2) }
        }
        animation.duration = sprite["period"] as! Double
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        item.add(animation, forKey: field)
      }
    }
  }

  func pulse(rgb: Int, period: Double) {
    backgroundColor = UIColor(
      red: CGFloat(rgb >> 16 & 255) / 255,
      green: CGFloat(rgb >> 8 & 255) / 255, blue: CGFloat(rgb & 255) / 255, alpha: 1)
    let pulse = CABasicAnimation(keyPath: "opacity")
    pulse.fromValue = 0
    pulse.toValue = 1
    pulse.duration = period
    pulse.autoreverses = true
    pulse.repeatCount = .infinity
    animate = { [weak self] in self?.layer.add(pulse, forKey: "pulse") }
  }

  // The texture stays fixed. Core Animation translates only its sine-shaped mask.
  func drain(_ p: [String: Any]) {
    let w = p["w"] as! Double
    let h = p["h"] as! Double
    let width = Int(ceil(w))
    let height = Int(ceil(h))
    let bytes = p["pixels"] as! FlutterStandardTypedData
    let image = CGImage(
      width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
      bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
      provider: CGDataProvider(data: bytes.data as CFData)!, decode: nil,
      shouldInterpolate: true, intent: .defaultIntent)!
    self.image = UIImage(cgImage: image)

    let period = p["period"] as! Double
    let length = p["length"] as! Double
    let amplitude = p["amplitude"] as! Double
    let phase = p["phase"] as! Double
    let duration = p["duration"] as! Double
    let end = p["end"] as! Double
    let path = CGMutablePath()
    path.move(to: CGPoint(x: 0, y: h + 2 * amplitude))
    for x in stride(from: 0.0, through: w + length + 3, by: 3) {
      path.addLine(to: CGPoint(x: x, y: amplitude * sin((x / length + phase) * 2 * .pi)))
    }
    path.addLine(to: CGPoint(x: path.currentPoint.x, y: h + 2 * amplitude))
    path.closeSubpath()
    let mask = CAShapeLayer()
    mask.path = path
    layer.mask = mask
    let wave = CABasicAnimation(keyPath: "position.x")
    wave.fromValue = 0
    wave.toValue = -length
    wave.duration = period
    wave.repeatCount = .infinity
    animate = {
      let remaining = end - Date().timeIntervalSince1970
      mask.add(wave, forKey: "wave")
      let drain = CABasicAnimation(keyPath: "position.y")
      mask.position.y = h - 2 * amplitude
      drain.fromValue = mask.position.y - h * remaining / duration
      drain.toValue = mask.position.y
      drain.duration = max(0, remaining)
      mask.add(drain, forKey: "drain")
    }
  }
}
