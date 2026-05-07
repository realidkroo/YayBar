//
//  TouchBarController.swift
//  KnightTouchBar2000
//

import Cocoa
import AVFoundation

@available(OSX 10.12.2, *)
fileprivate extension NSTouchBar.CustomizationIdentifier {
    static let knightTouchBar = NSTouchBar.CustomizationIdentifier("com.AnthonyDaMota.KnightTouchBar2000")
}

@available(OSX 10.12.2, *)
fileprivate extension NSTouchBarItem.Identifier {
    static let knightRider = NSTouchBarItem.Identifier("knightRider")
}

@available(OSX 10.12.1, *)
class TouchBarController: NSWindowController, NSTouchBarDelegate, CAAnimationDelegate {

    let theKnightView = NSView()
    private var gradientLayer: CAGradientLayer?
    private var maskLayer: CAGradientLayer?

    // Image layer — fills the full touch bar, aspect fill via contentsGravity
    private let imageLayer = CALayer()
    private weak var touchBarItem: NSCustomTouchBarItem?

    // Video support
    private var videoLayer: AVPlayerLayer?
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var currentVideoURL: URL?
    private var videoAspectRatio: CGFloat = 1.0

    // Fixed touch bar dimensions
    private let barWidth: CGFloat = 1000
    private let barHeight: CGFloat = 30

    override func windowDidLoad() {
        super.windowDidLoad()
    }

    func updateConfig(noRoundedCorners: Bool, enableFading: Bool) {
        let radius: CGFloat = noRoundedCorners ? 0 : 15
        theKnightView.layer?.cornerRadius = radius
        gradientLayer?.cornerRadius = radius
        imageLayer.cornerRadius = radius
        videoLayer?.cornerRadius = radius

        if enableFading {
            if maskLayer == nil {
                maskLayer = CAGradientLayer()
                maskLayer?.startPoint = CGPoint(x: 0, y: 0.5)
                maskLayer?.endPoint = CGPoint(x: 1, y: 0.5)
                maskLayer?.colors = [
                    NSColor.black.withAlphaComponent(0.0).cgColor,
                    NSColor.black.cgColor,
                    NSColor.black.cgColor,
                    NSColor.black.withAlphaComponent(0.0).cgColor
                ]
                maskLayer?.locations = [0.0, 0.1, 0.9, 1.0]
            }
            maskLayer?.frame = theKnightView.bounds
            theKnightView.layer?.mask = maskLayer
        } else {
            theKnightView.layer?.mask = nil
        }
    }

    func updateMode(isImage: Bool, isVideo: Bool) {
        gradientLayer?.isHidden = isImage || isVideo
        imageLayer.isHidden = !isImage
        videoLayer?.isHidden = !isVideo
        
        // Ensure the active layer is on top
        if isImage {
            theKnightView.layer?.addSublayer(imageLayer)
        } else if isVideo, let vl = videoLayer {
            theKnightView.layer?.addSublayer(vl)
        } else if let gl = gradientLayer {
            theKnightView.layer?.addSublayer(gl)
        }
    }

    func updateVideo(url: URL?, offset: CGPoint = .zero, scale: CGFloat = 1.0) {
        if let url = url, url == currentVideoURL, let layer = videoLayer {
            // Optimized path: just update the frame
            let targetSize = CGSize(width: barWidth, height: barHeight)
            let drawW = targetSize.width * scale
            let drawH = drawW / videoAspectRatio
            
            // Disable implicit animations for immediate response while dragging
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            layer.frame = CGRect(x: offset.x, y: offset.y, width: drawW, height: drawH)
            CATransaction.commit()
            return
        }

        player?.pause()
        videoLayer?.removeFromSuperlayer()
        player = nil
        looper = nil
        currentVideoURL = url
        
        guard let url = url else { return }
        
        // Load asset asynchronously to prevent UI freezing
        let asset = AVAsset(url: url)
        asset.loadValuesAsynchronously(forKeys: ["tracks", "duration"]) { [weak self] in
            guard let self = self, self.currentVideoURL == url else { return }
            
            DispatchQueue.main.async {
                let item = AVPlayerItem(asset: asset)
                item.preferredForwardBufferDuration = 2.0 // Buffer 2 seconds ahead
                
                let queuePlayer = AVQueuePlayer(playerItem: item)
                queuePlayer.isMuted = true
                queuePlayer.automaticallyWaitsToMinimizeStalling = false
                
                self.player = queuePlayer
                self.looper = AVPlayerLooper(player: queuePlayer, templateItem: item)
                
                let layer = AVPlayerLayer(player: queuePlayer)
                
                let targetSize = CGSize(width: self.barWidth, height: self.barHeight)
                let videoSize = asset.tracks(withMediaType: .video).first?.controlledSize ?? targetSize
                self.videoAspectRatio = videoSize.width / max(1, videoSize.height)
                
                let drawW = targetSize.width * scale
                let drawH = drawW / self.videoAspectRatio
                
                layer.frame = CGRect(x: offset.x, y: offset.y, width: drawW, height: drawH)
                layer.videoGravity = .resizeAspectFill
                layer.cornerRadius = self.theKnightView.layer?.cornerRadius ?? 0
                layer.masksToBounds = true
                
                self.videoLayer = layer
                self.theKnightView.layer?.addSublayer(layer)
                
                queuePlayer.play()
                
                let type = UserDefaults.standard.string(forKey: "barType")
                self.updateMode(isImage: type == "Image select", isVideo: type == "Video select")
            }
        }
    }

    func updateImage(_ image: NSImage?, offset: CGPoint, scale: CGFloat) {
        guard let image = image else {
            imageLayer.contents = nil
            return
        }

        imageLayer.contents = image
        imageLayer.contentsGravity = .resizeAspectFill
        imageLayer.masksToBounds = true
        
        let targetSize = CGSize(width: barWidth, height: barHeight)
        let imgSize = image.size
        let aspect = imgSize.width / max(1, imgSize.height)
        
        let drawW = targetSize.width * scale
        let drawH = drawW / aspect
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        imageLayer.frame = CGRect(x: offset.x, y: offset.y, width: drawW, height: drawH)
        CATransaction.commit()

        // Update touch bar item to correct width
        touchBarItem?.view = theKnightView
    }

    func updateColors(_ colors: [NSColor]) {
        let cgColors = colors.map { $0.cgColor }
        gradientLayer?.colors = cgColors + cgColors + cgColors
    }

    @available(OSX 10.12.2, *)
    override func makeTouchBar() -> NSTouchBar? {
        let touchBar = NSTouchBar()
        touchBar.delegate = self
        touchBar.customizationIdentifier = NSTouchBar.CustomizationIdentifier.knightTouchBar
        touchBar.defaultItemIdentifiers = [.knightRider]
        touchBar.customizationAllowedItemIdentifiers = [.knightRider]
        return touchBar
    }

    @available(OSX 10.12.2, *)
    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {

        let wholeTouchBar = NSCustomTouchBarItem(identifier: identifier)

        switch identifier {
        case NSTouchBarItem.Identifier.knightRider:

            theKnightView.wantsLayer = true
            theKnightView.layer?.masksToBounds = true
            theKnightView.frame = CGRect(x: 0, y: 0, width: barWidth, height: barHeight)

            // Gradient layer — spans 3x width for animation loop
            let gradient = CAGradientLayer()
            self.gradientLayer = gradient
            let cycleWidth: CGFloat = barWidth
            gradient.frame = CGRect(x: 0, y: 0, width: cycleWidth * 3, height: barHeight)
            gradient.startPoint = CGPoint(x: 0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1, y: 0.5)
            let rainbowColors: [CGColor] = [
                NSColor.red.cgColor, NSColor.orange.cgColor, NSColor.yellow.cgColor,
                NSColor.green.cgColor, NSColor.blue.cgColor, NSColor.purple.cgColor, NSColor.magenta.cgColor
            ]
            gradient.colors = rainbowColors + rainbowColors + rainbowColors
            gradient.shadowColor = NSColor.white.cgColor
            gradient.shadowOffset = .zero
            gradient.shadowRadius = 10.0
            gradient.shadowOpacity = 1.0

            let animation = CABasicAnimation(keyPath: "transform.translation.x")
            animation.fromValue = 0
            animation.toValue = -cycleWidth
            animation.duration = 4.0
            animation.repeatCount = .infinity
            animation.isRemovedOnCompletion = false
            animation.timingFunction = CAMediaTimingFunction(name: .linear)
            
            gradient.actions = ["contents": NSNull(), "position": NSNull()]
            gradient.drawsAsynchronously = true
            gradient.add(animation, forKey: "rgbAnimation")
            theKnightView.layer?.addSublayer(gradient)

            // Image layer — fills full bar, aspect fill
            imageLayer.frame = theKnightView.bounds
            imageLayer.contentsGravity = .resizeAspectFill
            imageLayer.masksToBounds = true
            imageLayer.isHidden = true
            theKnightView.layer?.addSublayer(imageLayer)

            // Initial state from UserDefaults
            let noRounded = UserDefaults.standard.bool(forKey: "noRoundedCorners")
            let fade = UserDefaults.standard.bool(forKey: "enableFading")
            let type = UserDefaults.standard.string(forKey: "barType")
            let isImage = type == "Image select"
            let isVideo = type == "Video select"

            updateConfig(noRoundedCorners: noRounded, enableFading: fade)
            updateMode(isImage: isImage, isVideo: isVideo)
            
            if isVideo, let path = UserDefaults.standard.string(forKey: "videoPath") {
                updateVideo(url: URL(fileURLWithPath: path))
            }

            wholeTouchBar.view = theKnightView
            self.touchBarItem = wholeTouchBar
            return wholeTouchBar

        default:
            return nil
        }
    }
}

extension AVAssetTrack {
    var controlledSize: CGSize {
        let size = self.naturalSize.applying(self.preferredTransform)
        return CGSize(width: abs(size.width), height: abs(size.height))
    }
}

// NSBezierPath → CGPath helper
extension NSBezierPath {
    public var cgPath: CGPath {
        let path = CGMutablePath()
        var points = [CGPoint](repeating: .zero, count: 3)

        for i in 0 ..< self.elementCount {
            let type = self.element(at: i, associatedPoints: &points)
            switch type {
            case .moveTo:      path.move(to: points[0])
            case .lineTo:      path.addLine(to: points[0])
            case .curveTo, .cubicCurveTo:
                path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case .closePath:   path.closeSubpath()
            case .quadraticCurveTo:
                path.addQuadCurve(to: points[1], control: points[0])
            @unknown default:  break
            }
        }
        return path
    }
}