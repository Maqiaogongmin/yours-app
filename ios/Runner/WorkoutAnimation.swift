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

private final class WorkoutAnimation: UIView, FlutterPlatformView {
  private var animate: (() -> Void)?
  private var pause: (() -> Void)?
  func view() -> UIView { self }

  override init(frame: CGRect) {
    super.init(frame: frame)
    isUserInteractionEnabled = false
  }

  required init?(coder: NSCoder) { fatalError() }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    NotificationCenter.default.removeObserver(
      self, name: UIApplication.didBecomeActiveNotification, object: nil)
    NotificationCenter.default.removeObserver(
      self, name: UIApplication.didEnterBackgroundNotification, object: nil)
    if window != nil {
      NotificationCenter.default.addObserver(
        self, selector: #selector(resume),
        name: UIApplication.didBecomeActiveNotification, object: nil)
      NotificationCenter.default.addObserver(
        self, selector: #selector(suspend),
        name: UIApplication.didEnterBackgroundNotification, object: nil)
      resume()
    } else {
      suspend()
    }
  }

  @objc private func resume() {
    guard window != nil else { return }
    if layer.speed == 0 {
      let pausedTime = layer.timeOffset
      layer.speed = 1
      layer.timeOffset = 0
      layer.beginTime = 0
      layer.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil) - pausedTime
    }
    animate?()
  }

  @objc private func suspend() {
    pause?()
    guard layer.speed != 0 else { return }
    let pausedTime = layer.convertTime(CACurrentMediaTime(), from: nil)
    layer.speed = 0
    layer.timeOffset = pausedTime
  }

  func float(asset: String, sprites: [[String: Any]]) {
    let path = FlutterDartProject.lookupKey(forAsset: asset)
    let image = (Bundle.main.path(forResource: path, ofType: nil).flatMap {
      UIImage(contentsOfFile: $0)
    } ?? UIImage(named: path))?.cgImage
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    for sprite in sprites {
      let size = sprite["size"] as! Double
      let item = CALayer()
      item.bounds = CGRect(x: 0, y: 0, width: size, height: size)
      item.contents = image
      var initialX = 0.0
      var initialY = 0.0
      var initialAngle = 0.0
      let tracks: [(String, String, [Double])] = [
        ("position.x", "x"), ("position.y", "y"), ("transform.rotation", "angle"),
      ].map { (key, field) in
        let rawData = sprite[field] as! FlutterStandardTypedData
        let values = rawData.data.withUnsafeBytes { raw in
          raw.bindMemory(to: Double.self).map { $0 + (field == "angle" ? 0 : size / 2) }
        }
        return (key, field, values)
      }
      for (_, field, values) in tracks {
        guard let first = values.first else { continue }
        if field == "x" { initialX = first }
        else if field == "y" { initialY = first }
        else { initialAngle = first }
      }
      item.position = CGPoint(x: initialX, y: initialY)
      item.transform = CATransform3DMakeRotation(initialAngle, 0, 0, 1)
      layer.addSublayer(item)
      for (key, field, values) in tracks {
        let animation = CAKeyframeAnimation(keyPath: key)
        animation.values = values
        animation.duration = sprite["period"] as! Double
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        item.add(animation, forKey: field)
      }
    }
    CATransaction.commit()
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
    pause = { [weak self] in self?.layer.removeAnimation(forKey: "pulse") }
  }

  // Decompose the card into an unmasked opaque lower body (zero offscreen pass)
  // and a thin 2*amplitude crest strip masked by an 8-bit alpha-only wave bitmap.
  func drain(_ p: [String: Any]) {
    let w = p["w"] as! Double
    let h = p["h"] as! Double
    guard w > 0, h > 0 else { return }
    let width = Int(ceil(w))
    let height = Int(ceil(h))
    let bytes = p["pixels"] as! FlutterStandardTypedData
    guard let provider = CGDataProvider(data: bytes.data as CFData),
          let image = CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
            bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: provider, decode: nil,
            shouldInterpolate: true, intent: .defaultIntent)
    else {
      return
    }

    clipsToBounds = true
    let period = p["period"] as! Double
    let length = p["length"] as! Double
    let amplitude = p["amplitude"] as! Double
    let phase = p["phase"] as! Double
    let duration = max(0.001, p["duration"] as! Double)
    let end = p["end"] as! Double

    let overlap = min(2.0, max(0.5, amplitude * 0.5))
    let stripH = 2 * amplitude + overlap
    let maskW = ceil(w + length + 3)
    let scale = max(1.0, traitCollection.displayScale > 0 ? traitCollection.displayScale : 3.0)

    let body = CALayer()
    body.anchorPoint = CGPoint(x: 0, y: 1)
    body.position = CGPoint(x: 0, y: h)
    body.contents = image
    body.isOpaque = true
    layer.addSublayer(body)

    let crest = CALayer()
    crest.anchorPoint = CGPoint(x: 0, y: 0)
    crest.bounds = CGRect(x: 0, y: 0, width: w, height: stripH)
    crest.contents = image

    let crestMask = CALayer()
    crestMask.anchorPoint = CGPoint(x: 0, y: 0)
    crestMask.bounds = CGRect(x: 0, y: 0, width: maskW, height: stripH)
    let pw = max(1, Int(ceil(maskW * scale)))
    let ph = max(1, Int(ceil(stripH * scale)))
    if let ctx = CGContext(
      data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)
    {
      ctx.translateBy(x: 0, y: CGFloat(ph))
      ctx.scaleBy(x: scale, y: -scale)
      let path = CGMutablePath()
      path.move(to: CGPoint(x: 0, y: stripH))
      for x in stride(from: 0.0, through: maskW, by: 2) {
        path.addLine(
          to: CGPoint(x: x, y: amplitude + amplitude * sin((x / length + phase) * 2 * .pi)))
      }
      path.addLine(to: CGPoint(x: maskW, y: stripH))
      path.closeSubpath()
      ctx.setFillColor(UIColor.black.cgColor)
      ctx.addPath(path)
      ctx.fillPath()
      crestMask.contents = ctx.makeImage()
    }
    crest.mask = crestMask
    layer.addSublayer(crest)

    let wave = CABasicAnimation(keyPath: "position.x")
    wave.fromValue = 0
    wave.toValue = -length
    wave.duration = period
    wave.repeatCount = .infinity

    let endCenterY = h - 2 * amplitude
    let endCrestTop = endCenterY - amplitude
    let endBodyTop = endCenterY + amplitude + 0.5 * overlap
    let endBodyH = max(0, h - endBodyTop)

    animate = {
      CATransaction.begin()
      CATransaction.setDisableActions(true)
      let remaining = end - Date().timeIntervalSince1970
      let frac = max(0.0, min(1.0, remaining / duration))

      crest.position = CGPoint(x: 0, y: endCrestTop)
      crest.contentsRect = CGRect(x: 0, y: endCrestTop / h, width: 1, height: stripH / h)
      body.bounds = CGRect(x: 0, y: 0, width: w, height: endBodyH)
      body.contentsRect = CGRect(x: 0, y: endBodyTop / h, width: 1, height: endBodyH / h)

      crestMask.removeAllAnimations()
      crest.removeAllAnimations()
      body.removeAllAnimations()

      if remaining > 0 {
        let startCenterY = endCenterY - h * frac
        let startCrestTop = startCenterY - amplitude
        let startBodyTop = startCenterY + amplitude + 0.5 * overlap
        let startBodyH = max(0, h - startBodyTop)

        crestMask.add(wave, forKey: "wave")

        let crestPos = CABasicAnimation(keyPath: "position.y")
        crestPos.fromValue = startCrestTop
        crestPos.toValue = endCrestTop
        crestPos.duration = remaining
        crest.add(crestPos, forKey: "drainPos")

        let crestUV = CABasicAnimation(keyPath: "contentsRect")
        crestUV.fromValue = CGRect(x: 0, y: startCrestTop / h, width: 1, height: stripH / h)
        crestUV.toValue = CGRect(x: 0, y: endCrestTop / h, width: 1, height: stripH / h)
        crestUV.duration = remaining
        crest.add(crestUV, forKey: "drainUV")

        let bodyBounds = CABasicAnimation(keyPath: "bounds")
        bodyBounds.fromValue = CGRect(x: 0, y: 0, width: w, height: startBodyH)
        bodyBounds.toValue = CGRect(x: 0, y: 0, width: w, height: endBodyH)
        bodyBounds.duration = remaining
        body.add(bodyBounds, forKey: "drainBounds")

        let bodyUV = CABasicAnimation(keyPath: "contentsRect")
        bodyUV.fromValue = CGRect(x: 0, y: startBodyTop / h, width: 1, height: startBodyH / h)
        bodyUV.toValue = CGRect(x: 0, y: endBodyTop / h, width: 1, height: endBodyH / h)
        bodyUV.duration = remaining
        body.add(bodyUV, forKey: "drainUV")
      }
      CATransaction.commit()
    }
    pause = {
      crestMask.removeAllAnimations()
      crest.removeAllAnimations()
      body.removeAllAnimations()
    }
  }
}
