//
//  ViewController.swift
//  KnightTouchBar2000
//

import Cocoa
import AVFoundation

class ViewController: NSViewController {

    @IBOutlet weak var scannerCheckbox: NSButton!
    @IBOutlet weak var kittCar: NSImageView!

    private let previewGradientLayer = CAGradientLayer()
    private let previewMaskLayer = CAGradientLayer()
    private let previewBarContainer = NSView()
    private let previewImageView = NSImageView()

    private let imageConfigContainer = NSStackView()
    private let cropView = ImageCropView()

    private let videoConfigContainer = NSStackView()
    private let videoCropView = VideoCropView()
    private let videoControls = NSStackView()
    private let playPauseBtn = NSButton()
    private let timeSlider = NSSlider()
    private let previewVideoView = VideoPlayerView()

    override func loadView() {
        // Give the popover an actual view to start with
        self.view = NSView(frame: NSRect(x: 0, y: 0, width: 500, height: 750))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupYayBarUI()
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        // Prevents the window from resizing uncontrollably 
        self.view.window?.styleMask.remove(.resizable)
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        startPreviewAnimation()
    }

    func setupYayBarUI() {
        scannerCheckbox?.isHidden = true
        kittCar?.isHidden = true

        self.view.wantsLayer = true
        self.preferredContentSize = NSSize(width: 500, height: 750)

        // Purple/dark gradient background matching the frames
        let bgGradient = CAGradientLayer()
        bgGradient.colors = [
            NSColor(red: 0.22, green: 0.13, blue: 0.22, alpha: 1.0).cgColor,
            NSColor(red: 0.12, green: 0.10, blue: 0.16, alpha: 1.0).cgColor
        ]
        bgGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bgGradient.endPoint = CGPoint(x: 0.5, y: 1)
        bgGradient.frame = self.view.bounds
        bgGradient.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        self.view.layer?.insertSublayer(bgGradient, at: 0)

        let scrollView = NSScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false
        self.view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: self.view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])

        let container = NSStackView()
        container.orientation = .vertical
        container.alignment = .leading
        container.spacing = 15
        container.edgeInsets = NSEdgeInsets(top: 30, left: 30, bottom: 30, right: 30)
        container.translatesAutoresizingMaskIntoConstraints = false

        _ = scrollView.contentView
        let documentView = NSView()
        documentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.documentView = documentView
        documentView.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: documentView.topAnchor),
            container.leadingAnchor.constraint(equalTo: documentView.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: documentView.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: documentView.bottomAnchor),
            container.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            documentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        // Header
        let titleLabel = NSTextField(labelWithString: "YayBar!")
        titleLabel.font = NSFont.systemFont(ofSize: 42, weight: .bold)
        titleLabel.textColor = .white
        container.addArrangedSubview(titleLabel)

        let subtitleLabel = NSTextField(labelWithString: "Customisable touch bar for your $2000 macbook pro")
        subtitleLabel.font = NSFont.systemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = NSColor(white: 0.7, alpha: 1.0)
        container.addArrangedSubview(subtitleLabel)

        container.setCustomSpacing(25, after: subtitleLabel)

        // Touch Bar Preview
        let previewBox = NSView()
        previewBox.wantsLayer = true
        previewBox.layer?.backgroundColor = NSColor(white: 0.1, alpha: 1.0).cgColor
        previewBox.layer?.cornerRadius = 10
        previewBox.translatesAutoresizingMaskIntoConstraints = false
        container.addArrangedSubview(previewBox)

        NSLayoutConstraint.activate([
            previewBox.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            previewBox.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30),
            previewBox.heightAnchor.constraint(equalToConstant: 60)
        ])

        // ESC button
        let escButton = NSView()
        escButton.wantsLayer = true
        escButton.layer?.backgroundColor = NSColor(white: 0.22, alpha: 1.0).cgColor
        escButton.layer?.cornerRadius = 5
        escButton.translatesAutoresizingMaskIntoConstraints = false
        previewBox.addSubview(escButton)

        let escLabel = NSTextField(labelWithString: "esc")
        escLabel.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        escLabel.textColor = .white
        escLabel.alignment = .center
        escLabel.translatesAutoresizingMaskIntoConstraints = false
        escButton.addSubview(escLabel)

        NSLayoutConstraint.activate([
            escButton.leadingAnchor.constraint(equalTo: previewBox.leadingAnchor, constant: 10),
            escButton.centerYAnchor.constraint(equalTo: previewBox.centerYAnchor),
            escButton.widthAnchor.constraint(equalToConstant: 70),
            escButton.heightAnchor.constraint(equalToConstant: 35),
            escLabel.centerXAnchor.constraint(equalTo: escButton.centerXAnchor),
            escLabel.centerYAnchor.constraint(equalTo: escButton.centerYAnchor)
        ])

        // Preview bar
        previewBarContainer.wantsLayer = true
        previewBarContainer.layer?.masksToBounds = true
        previewBarContainer.layer?.backgroundColor = NSColor(white: 0.05, alpha: 1.0).cgColor
        previewBarContainer.layer?.cornerRadius = 6
        previewBarContainer.translatesAutoresizingMaskIntoConstraints = false
        previewBox.addSubview(previewBarContainer)

        NSLayoutConstraint.activate([
            previewBarContainer.leadingAnchor.constraint(equalTo: escButton.trailingAnchor, constant: 8),
            previewBarContainer.trailingAnchor.constraint(equalTo: previewBox.trailingAnchor, constant: -10),
            previewBarContainer.centerYAnchor.constraint(equalTo: previewBox.centerYAnchor),
            previewBarContainer.heightAnchor.constraint(equalToConstant: 35)
        ])

        setupPreviewLayers()

        container.setCustomSpacing(25, after: previewBox)

        // Type Section
        let typeLabel = NSTextField(labelWithString: "Type")
        typeLabel.font = NSFont.systemFont(ofSize: 22, weight: .semibold)
        typeLabel.textColor = .white
        container.addArrangedSubview(typeLabel)

        let typeDropdown = NSPopUpButton(frame: .zero, pullsDown: false)
        typeDropdown.addItems(withTitles: ["RGB Gradient", "Image select", "Video select"])
        typeDropdown.bezelStyle = .texturedRounded
        typeDropdown.target = self
        typeDropdown.action = #selector(onTypeChange(_:))
        let savedType = UserDefaults.standard.string(forKey: "barType") ?? "RGB Gradient"
        typeDropdown.selectItem(withTitle: savedType)
        if typeDropdown.indexOfSelectedItem == -1 { typeDropdown.selectItem(at: 0) }
        typeDropdown.translatesAutoresizingMaskIntoConstraints = false
        container.addArrangedSubview(typeDropdown)

        NSLayoutConstraint.activate([
            typeDropdown.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            typeDropdown.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30),
            typeDropdown.heightAnchor.constraint(equalToConstant: 40)
        ])

        // Image Config Section
        imageConfigContainer.orientation = .vertical
        imageConfigContainer.alignment = .leading
        imageConfigContainer.spacing = 10
        imageConfigContainer.translatesAutoresizingMaskIntoConstraints = false
        container.addArrangedSubview(imageConfigContainer)

        NSLayoutConstraint.activate([
            imageConfigContainer.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            imageConfigContainer.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30)
        ])

        let hintLabel = NSTextField(labelWithString: "Drag image to move. Drag blue handle to resize image. Drag white box to pick Touch Bar area.")
        hintLabel.font = NSFont.systemFont(ofSize: 10)
        hintLabel.textColor = NSColor(white: 0.55, alpha: 1.0)
        hintLabel.lineBreakMode = .byWordWrapping
        hintLabel.maximumNumberOfLines = 2
        imageConfigContainer.addArrangedSubview(hintLabel)

        // Crop view
        cropView.translatesAutoresizingMaskIntoConstraints = false
        cropView.onCropChange = { [weak self] in self?.updateFromCrop() }
        imageConfigContainer.addArrangedSubview(cropView)

        NSLayoutConstraint.activate([
            cropView.widthAnchor.constraint(equalTo: imageConfigContainer.widthAnchor),
            cropView.heightAnchor.constraint(equalToConstant: 220)
        ])

        // Select image button
        let selectBtn = createSleekButton(title: "Select image", action: #selector(selectImage))
        selectBtn.translatesAutoresizingMaskIntoConstraints = false
        imageConfigContainer.addArrangedSubview(selectBtn)

        NSLayoutConstraint.activate([
            selectBtn.heightAnchor.constraint(equalToConstant: 36)
        ])

        container.setCustomSpacing(20, after: imageConfigContainer)

        // Video Config Section
        videoConfigContainer.orientation = .vertical
        videoConfigContainer.alignment = .leading
        videoConfigContainer.spacing = 10
        videoConfigContainer.translatesAutoresizingMaskIntoConstraints = false
        container.addArrangedSubview(videoConfigContainer)

        NSLayoutConstraint.activate([
            videoConfigContainer.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            videoConfigContainer.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30)
        ])

        let videoHint = NSTextField(labelWithString: "Selected video will loop automatically in the Touch Bar.")
        videoHint.font = NSFont.systemFont(ofSize: 10)
        videoHint.textColor = NSColor(white: 0.55, alpha: 1.0)
        videoConfigContainer.addArrangedSubview(videoHint)

        videoCropView.translatesAutoresizingMaskIntoConstraints = false
        videoCropView.onCropChange = { [weak self] in self?.updateFromVideoCrop() }
        videoCropView.onTimeUpdate = { [weak self] current, duration in
            self?.timeSlider.doubleValue = current / max(0.01, duration)
        }
        videoConfigContainer.addArrangedSubview(videoCropView)
        NSLayoutConstraint.activate([
            videoCropView.widthAnchor.constraint(equalTo: videoConfigContainer.widthAnchor),
            videoCropView.heightAnchor.constraint(equalToConstant: 220)
        ])

        // Video Controls
        videoControls.orientation = .horizontal
        videoControls.spacing = 15
        videoControls.alignment = .centerY
        videoConfigContainer.addArrangedSubview(videoControls)
        
        playPauseBtn.bezelStyle = .regularSquare
        playPauseBtn.isBordered = false
        playPauseBtn.wantsLayer = true
        playPauseBtn.image = NSImage(named: NSImage.touchBarPlayTemplateName)
        playPauseBtn.target = self
        playPauseBtn.action = #selector(toggleVideoPlayback)
        videoControls.addArrangedSubview(playPauseBtn)
        NSLayoutConstraint.activate([
            playPauseBtn.widthAnchor.constraint(equalToConstant: 30),
            playPauseBtn.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        timeSlider.target = self
        timeSlider.action = #selector(sliderChanged(_:))
        videoControls.addArrangedSubview(timeSlider)
        
        let selectVideoBtn = createSleekButton(title: "Select video", action: #selector(selectVideo))
        selectVideoBtn.translatesAutoresizingMaskIntoConstraints = false
        videoConfigContainer.addArrangedSubview(selectVideoBtn)
        NSLayoutConstraint.activate([
            selectVideoBtn.heightAnchor.constraint(equalToConstant: 36)
        ])

        container.setCustomSpacing(20, after: videoConfigContainer)

        // Checkboxes
        let noRoundedCheck = createCheckbox(title: "Enable No rounded corner?", key: "noRoundedCorners")
        container.addArrangedSubview(noRoundedCheck)
        NSLayoutConstraint.activate([
            noRoundedCheck.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30)
        ])

        let gradientCheck = createCheckbox(title: "Enable gradient?", key: "enableFading")
        gradientCheck.identifier = NSUserInterfaceItemIdentifier("gradientCheckbox")
        container.addArrangedSubview(gradientCheck)
        NSLayoutConstraint.activate([
            gradientCheck.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30)
        ])

        container.setCustomSpacing(25, after: gradientCheck)

        // Show touchbar button
        let showButton = createSleekButton(title: "show touchbar", action: #selector(showTouchBarAction))
        showButton.translatesAutoresizingMaskIntoConstraints = false
        container.addArrangedSubview(showButton)

        NSLayoutConstraint.activate([
            showButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            showButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30),
            showButton.heightAnchor.constraint(equalToConstant: 52)
        ])

        container.setCustomSpacing(30, after: showButton)

        // Footer
        let footerStack = NSStackView()
        footerStack.orientation = .horizontal
        footerStack.spacing = 10
        footerStack.alignment = .centerY
        container.addArrangedSubview(footerStack)
        NSLayoutConstraint.activate([
            footerStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30)
        ])

        let avatar = NSView()
        avatar.wantsLayer = true
        avatar.layer?.backgroundColor = NSColor(white: 0.4, alpha: 1.0).cgColor
        avatar.layer?.cornerRadius = 15
        avatar.translatesAutoresizingMaskIntoConstraints = false
        footerStack.addArrangedSubview(avatar)

        NSLayoutConstraint.activate([
            avatar.widthAnchor.constraint(equalToConstant: 30),
            avatar.heightAnchor.constraint(equalToConstant: 30)
        ])

        let creditText = NSTextField(labelWithString: "Modified by realidkroo\nForked from AkdM/KnightTouchBar2000")
        creditText.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        creditText.textColor = NSColor(white: 0.55, alpha: 1.0)
        footerStack.addArrangedSubview(creditText)

        // Kill Button
        let killButton = NSButton(title: "", target: self, action: #selector(killApp))
        killButton.bezelStyle = .circular
        killButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(killButton)

        NSLayoutConstraint.activate([
            killButton.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20),
            killButton.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: -20),
            killButton.widthAnchor.constraint(equalToConstant: 36),
            killButton.heightAnchor.constraint(equalToConstant: 36)
        ])

        // Initial state
        onTypeChange(typeDropdown)
        loadSavedImage()
        loadSavedVideo()
    }

    func setupPreviewLayers() {
        previewGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        previewGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        let rainbowColors: [CGColor] = [
            NSColor.red.cgColor, NSColor.orange.cgColor, NSColor.yellow.cgColor,
            NSColor.green.cgColor, NSColor.blue.cgColor, NSColor.purple.cgColor, NSColor.magenta.cgColor
        ]
        previewGradientLayer.colors = rainbowColors + rainbowColors + rainbowColors
        previewBarContainer.layer?.addSublayer(previewGradientLayer)

        previewImageView.wantsLayer = true
        previewImageView.imageScaling = .scaleAxesIndependently 
        previewImageView.layer?.contentsGravity = .resizeAspectFill
        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.wantsLayer = true
        previewImageView.layer?.masksToBounds = true
        previewBarContainer.addSubview(previewImageView)
        
        previewVideoView.translatesAutoresizingMaskIntoConstraints = false
        previewVideoView.isHidden = true
        previewBarContainer.addSubview(previewVideoView)

        NSLayoutConstraint.activate([
            previewImageView.topAnchor.constraint(equalTo: previewBarContainer.topAnchor),
            previewImageView.bottomAnchor.constraint(equalTo: previewBarContainer.bottomAnchor),
            previewImageView.leadingAnchor.constraint(equalTo: previewBarContainer.leadingAnchor),
            previewImageView.trailingAnchor.constraint(equalTo: previewBarContainer.trailingAnchor),
            
            previewVideoView.topAnchor.constraint(equalTo: previewBarContainer.topAnchor),
            previewVideoView.bottomAnchor.constraint(equalTo: previewBarContainer.bottomAnchor),
            previewVideoView.leadingAnchor.constraint(equalTo: previewBarContainer.leadingAnchor),
            previewVideoView.trailingAnchor.constraint(equalTo: previewBarContainer.trailingAnchor)
        ])

        previewMaskLayer.startPoint = CGPoint(x: 0, y: 0.5)
        previewMaskLayer.endPoint = CGPoint(x: 1, y: 0.5)
        previewMaskLayer.colors = [
            NSColor.black.withAlphaComponent(0.0).cgColor,
            NSColor.black.cgColor,
            NSColor.black.cgColor,
            NSColor.black.withAlphaComponent(0.0).cgColor
        ]
        previewMaskLayer.locations = [0.0, 0.1, 0.9, 1.0]
    }

    func startPreviewAnimation() {
        let cycleWidth: CGFloat = 300
        previewGradientLayer.frame = CGRect(x: 0, y: 0, width: cycleWidth * 3, height: 35)
        let animation = CABasicAnimation(keyPath: "transform.translation.x")
        animation.fromValue = 0
        animation.toValue = -cycleWidth
        animation.duration = 4.0
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        previewGradientLayer.add(animation, forKey: "previewAnimation")
    }

    @objc func onTypeChange(_ sender: NSPopUpButton) {
        let type = sender.titleOfSelectedItem ?? "RGB Gradient"
        UserDefaults.standard.set(type, forKey: "barType")

        let isImage = type == "Image select"
        let isVideo = type == "Video select"
        
        imageConfigContainer.isHidden = !isImage
        videoConfigContainer.isHidden = !isVideo
        
        previewGradientLayer.isHidden = isImage || isVideo
        previewImageView.isHidden = !isImage
        previewVideoView.isHidden = !isVideo

        if let stack = sender.superview as? NSStackView {
            for view in stack.arrangedSubviews {
                if (view as? NSButton)?.identifier?.rawValue == "gradientCheckbox" {
                    view.isHidden = isImage || isVideo
                }
            }
        }

        (NSApplication.shared.delegate as? AppDelegate)?.touchBarController?.updateMode(isImage: isImage, isVideo: isVideo)
        updatePreviewAppearance()
    }

    @objc func selectImage() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["png", "jpg", "jpeg", "gif", "heic", "webp"]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        guard let window = self.view.window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            if response == .OK, let url = panel.url {
                self?.handleSelectedImage(url: url)
            }
        }
    }

    @objc func toggleVideoPlayback() {
        videoCropView.togglePlayPause()
        let isPlaying = videoCropView.playerRate != 0
        playPauseBtn.image = NSImage(named: isPlaying ? NSImage.touchBarPauseTemplateName : NSImage.touchBarPlayTemplateName)
    }
    
    @objc func sliderChanged(_ sender: NSSlider) {
        let duration = videoCropView.videoDuration
        videoCropView.seek(to: sender.doubleValue * duration)
    }

    @objc func selectVideo() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["mp4", "mov", "m4v", "avi"]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        guard let window = self.view.window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            if response == .OK, let url = panel.url {
                self?.handleSelectedVideo(url: url)
            }
        }
    }

    func handleSelectedVideo(url: URL) {
        UserDefaults.standard.set(url.path, forKey: "videoPath")
        videoCropView.setVideo(url: url)
        previewVideoView.setVideo(url: url)
        updateFromVideoCrop()
    }

    func updateFromVideoCrop() {
        guard let path = UserDefaults.standard.string(forKey: "videoPath") else { return }
        let url = URL(fileURLWithPath: path)
        
        let cw = videoCropView.cropRect.width
        let scale = videoCropView.videoRect.width / max(1, cw)
        
        // The Touch Bar is 1000px wide. Our canvas is 'cw' wide.
        let canvasToTouchBarScale = 1000.0 / max(1, cw)
        
        let offsetX = (videoCropView.videoRect.origin.x - videoCropView.cropRect.origin.x) * canvasToTouchBarScale
        let offsetY = (videoCropView.videoRect.origin.y - videoCropView.cropRect.origin.y) * canvasToTouchBarScale
        
        // Update Touch Bar
        (NSApplication.shared.delegate as? AppDelegate)?.touchBarController?.updateVideo(url: url, offset: CGPoint(x: offsetX, y: offsetY), scale: scale)
        
        // Update Preview
        previewVideoView.setVideo(url: url, offset: CGPoint(x: offsetX * (35.0/30.0), y: offsetY * (35.0/30.0)), scale: scale)
    }

    func handleSelectedImage(url: URL) {
        if let image = NSImage(contentsOf: url) {
            UserDefaults.standard.set(url.path, forKey: "imagePath")
            cropView.setImage(image)
            updateFromCrop()
        }
    }

    func loadSavedImage() {
        if let path = UserDefaults.standard.string(forKey: "imagePath"),
           let image = NSImage(contentsOfFile: path) {
            cropView.setImage(image)
            updateFromCrop()
        }
    }

    func loadSavedVideo() {
        if let path = UserDefaults.standard.string(forKey: "videoPath") {
            let url = URL(fileURLWithPath: path)
            videoCropView.setVideo(url: url)
            previewVideoView.setVideo(url: url)
            updateFromVideoCrop()
        }
    }

    func updateFromCrop() {
        guard let image = cropView.loadedImage else { return }
        
        let cw = cropView.cropRect.width
        let scale = cropView.imageRect.width / max(1, cw)
        
        let canvasToTouchBarScale = 1000.0 / max(1, cw)
        let offsetX = (cropView.imageRect.origin.x - cropView.cropRect.origin.x) * canvasToTouchBarScale
        let offsetY = (cropView.imageRect.origin.y - cropView.cropRect.origin.y) * canvasToTouchBarScale
        
        // Update Touch Bar
        (NSApplication.shared.delegate as? AppDelegate)?.touchBarController?.updateImage(image, offset: CGPoint(x: offsetX, y: offsetY), scale: scale)
        
        // Update Preview
        updatePreviewImage(image, offset: CGPoint(x: offsetX * (35.0/30.0), y: offsetY * (35.0/30.0)), scale: scale)
    }

    func updatePreviewImage(_ image: NSImage, offset: CGPoint, scale: CGFloat) {
        previewImageView.layer?.contents = image
        previewImageView.layer?.contentsGravity = .resizeAspectFill
        
        let aspect = image.size.width / max(1, image.size.height)
        let drawW = previewBarContainer.bounds.width * scale
        let drawH = drawW / aspect
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        previewImageView.layer?.frame = CGRect(x: offset.x, y: offset.y, width: drawW, height: drawH)
        CATransaction.commit()
    }

    func createCheckbox(title: String, key: String) -> NSButton {
        let check = NSButton(checkboxWithTitle: title, target: self, action: #selector(onCheckboxToggle(_:)))
        check.identifier = NSUserInterfaceItemIdentifier(key)
        check.state = UserDefaults.standard.bool(forKey: key) ? .on : .off
        check.font = NSFont.systemFont(ofSize: 17, weight: .medium)
        if #available(macOS 10.14, *) {
            check.contentTintColor = .white
        }
        return check
    }

    func createSleekButton(title: String, action: Selector) -> NSButton {
        let btn = NSButton(title: title, target: self, action: action)
        btn.bezelStyle = .texturedRounded
        btn.isBordered = true
        return btn
    }

    @objc func onCheckboxToggle(_ sender: NSButton) {
        guard let key = sender.identifier?.rawValue else { return }
        UserDefaults.standard.set(sender.state == .on, forKey: key)
        updatePreviewAppearance()

        let noRounded = UserDefaults.standard.bool(forKey: "noRoundedCorners")
        let fade = UserDefaults.standard.bool(forKey: "enableFading")
        (NSApplication.shared.delegate as? AppDelegate)?.touchBarController?.updateConfig(noRoundedCorners: noRounded, enableFading: fade)
    }

    func updatePreviewAppearance() {
        let noRounded = UserDefaults.standard.bool(forKey: "noRoundedCorners")
        let fade = UserDefaults.standard.bool(forKey: "enableFading")
        let radius: CGFloat = noRounded ? 0 : 6

        previewBarContainer.layer?.cornerRadius = radius
        previewGradientLayer.cornerRadius = radius
        previewImageView.layer?.cornerRadius = radius
        previewVideoView.layer?.cornerRadius = radius

        let barType = UserDefaults.standard.string(forKey: "barType")
        if fade && barType != "Image select" && barType != "Video select" {
            previewMaskLayer.frame = previewBarContainer.bounds
            previewBarContainer.layer?.mask = previewMaskLayer
        } else {
            previewBarContainer.layer?.mask = nil
        }
    }

    @objc func showTouchBarAction() {
        (NSApplication.shared.delegate as? AppDelegate)?.showTouchBar()
    }

    @objc func killApp() {
        NSApplication.shared.terminate(self)
    }

    override var representedObject: Any? {
        get { return super.representedObject }
        set { super.representedObject = newValue }
    }
}

// MARK: - ImageCropView
class ImageCropView: NSView {
    var onCropChange: (() -> Void)?

    var loadedImage: NSImage?
    private var imageAspectRatio: CGFloat = 1.0
    
    // Views
    private let imageView = NSImageView()
    private let cropBox = NSView()
    private let dragHandle = NSView()
    private let resizeHandle = NSView() // L-Handle for image

    // State
    private var isDraggingCropBox = false
    private var isResizingImage = false
    private var isMovingImage = false
    private var lastMousePoint = NSPoint.zero
    
    var cropRect = NSRect.zero
    var imageRect = NSRect.zero

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        self.wantsLayer = true
        self.layer?.backgroundColor = NSColor(white: 0.08, alpha: 1.0).cgColor
        self.layer?.masksToBounds = true

        // Image View (Freely moves/scales)
        imageView.imageScaling = .scaleAxesIndependently
        addSubview(imageView)
        
        // Crop Box (Fixed Size Window)
        cropBox.wantsLayer = true
        cropBox.layer?.borderColor = NSColor.white.withAlphaComponent(0.8).cgColor
        cropBox.layer?.borderWidth = 2.0
        cropBox.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.3).cgColor
        addSubview(cropBox)

        // Crop Box Drag Handle
        dragHandle.wantsLayer = true
        dragHandle.layer?.backgroundColor = NSColor.white.cgColor
        dragHandle.layer?.cornerRadius = 3
        addSubview(dragHandle)

        // Image Resize Handle
        resizeHandle.wantsLayer = true
        resizeHandle.layer?.backgroundColor = NSColor.systemBlue.cgColor
        resizeHandle.layer?.cornerRadius = 2
        addSubview(resizeHandle)
    }

    override func layout() {
        super.layout()
        if imageRect == .zero && loadedImage != nil {
            setDefaultLayout()
        }
        updateUI()
    }

    func setImage(_ image: NSImage) {
        loadedImage = image
        imageView.image = image
        imageAspectRatio = image.size.width / max(1.0, image.size.height)
        setDefaultLayout()
        updateUI()
        onCropChange?()
    }

    private func setDefaultLayout() {
        guard bounds.width > 0 else { return }
        
        // Fixed Crop Box: 1000x30 Aspect Ratio mapping to canvas width
        let cw = bounds.width
        let ch = cw * (30.0 / 1000.0)
        cropRect = NSRect(x: 0, y: (bounds.height - ch) / 2, width: cw, height: ch)
        
        // Default Image: Fills canvas width initially
        let iw = bounds.width
        let ih = iw / imageAspectRatio
        imageRect = NSRect(x: 0, y: (bounds.height - ih) / 2, width: iw, height: ih)
    }

    private func updateUI() {
        guard bounds.width > 0 else { return }

        // Keep Crop Box constrained strictly to canvas and fixed in size
        cropRect.origin.x = 0
        cropRect.size.width = bounds.width
        cropRect.size.height = bounds.width * (30.0 / 1000.0)
        cropRect.origin.y = max(0, min(cropRect.origin.y, bounds.height - cropRect.height))
        
        imageView.frame = imageRect
        cropBox.frame = cropRect

        // Handlers Follow Their Respective Views
        dragHandle.frame = NSRect(x: cropRect.maxX - 8, y: cropRect.midY - 10, width: 6, height: 20)
        
        // macOS coordinates: bottom-right corner is maxX, minY
        resizeHandle.frame = NSRect(x: imageRect.maxX - 15, y: imageRect.minY, width: 15, height: 15)
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        lastMousePoint = point

        if resizeHandle.frame.contains(point) {
            isResizingImage = true
        } else if dragHandle.frame.contains(point) || cropBox.frame.contains(point) {
            isDraggingCropBox = true
        } else {
            isMovingImage = true
        }
    }

    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let deltaY = point.y - lastMousePoint.y
        let deltaX = point.x - lastMousePoint.x
        lastMousePoint = point

        if isResizingImage {
            // Scale Image strictly holding aspect ratio
            let oldTopY = imageRect.maxY
            let newWidth = max(50, imageRect.width + deltaX)
            let newHeight = newWidth / imageAspectRatio
            
            imageRect.size = NSSize(width: newWidth, height: newHeight)
            imageRect.origin.y = oldTopY - newHeight
            
        } else if isDraggingCropBox {
            // Move Crop Box (Vertical Only)
            cropRect.origin.y += deltaY
            
        } else if isMovingImage {
            // Move Image (Freely X/Y)
            imageRect.origin.x += deltaX
            imageRect.origin.y += deltaY
        }

        updateUI()
        onCropChange?()
    }

    override func mouseUp(with event: NSEvent) {
        isDraggingCropBox = false
        isResizingImage = false
        isMovingImage = false
    }

    func getCroppedImage() -> NSImage? {
        guard let image = loadedImage else { return nil }
        
        // Map the crop window to the image's raw pixels
        let scaleX = image.size.width / imageRect.width
        let scaleY = image.size.height / imageRect.height
        
        let cropX = (cropRect.minX - imageRect.minX) * scaleX
        let cropY = (cropRect.minY - imageRect.minY) * scaleY
        let cropW = cropRect.width * scaleX
        let cropH = cropRect.height * scaleY
        
        let sourceRect = NSRect(x: cropX, y: cropY, width: cropW, height: cropH)
        
        let targetSize = NSSize(width: cropW, height: cropH)
        guard targetSize.width > 0 && targetSize.height > 0 else { return nil }
        
        let cropped = NSImage(size: targetSize)
        cropped.lockFocus()
        
        // Fill black background in case crop is dragged out of image bounds
        NSColor.black.set()
        NSRect(origin: .zero, size: targetSize).fill()
        
        image.draw(in: NSRect(origin: .zero, size: targetSize),
                   from: sourceRect,
                   operation: .copy,
                   fraction: 1.0)
        cropped.unlockFocus()
        
        return cropped
    }
}

// MARK: - VideoCropView
class VideoCropView: NSView {
    var onCropChange: (() -> Void)?
    var onTimeUpdate: ((Double, Double) -> Void)?
    
    private var player: AVQueuePlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerLooper: AVPlayerLooper?
    private var videoAspectRatio: CGFloat = 1.0
    private var timeObserver: Any?
    
    var playerRate: Float { return player?.rate ?? 0 }
    var videoDuration: Double { return player?.currentItem?.duration.seconds ?? 0 }
    
    private let videoContainer = NSView()
    private let cropBox = NSView()
    private let dragHandle = NSView()
    private let resizeHandle = NSView()

    private var isDraggingCropBox = false
    private var isResizingVideo = false
    private var isMovingVideo = false
    private var lastMousePoint = NSPoint.zero
    
    var cropRect = NSRect.zero
    var videoRect = NSRect.zero

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        self.wantsLayer = true
        self.layer?.backgroundColor = NSColor(white: 0.08, alpha: 1.0).cgColor
        self.layer?.masksToBounds = true

        videoContainer.wantsLayer = true
        addSubview(videoContainer)
        
        cropBox.wantsLayer = true
        cropBox.layer?.borderColor = NSColor.white.withAlphaComponent(0.8).cgColor
        cropBox.layer?.borderWidth = 2.0
        cropBox.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.3).cgColor
        addSubview(cropBox)

        dragHandle.wantsLayer = true
        dragHandle.layer?.backgroundColor = NSColor.white.cgColor
        dragHandle.layer?.cornerRadius = 3
        addSubview(dragHandle)

        resizeHandle.wantsLayer = true
        resizeHandle.layer?.backgroundColor = NSColor.systemBlue.cgColor
        resizeHandle.layer?.cornerRadius = 2
        addSubview(resizeHandle)
    }

    func setVideo(url: URL) {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        
        let asset = AVAsset(url: url)
        asset.loadValuesAsynchronously(forKeys: ["tracks", "duration"]) { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async {
                let item = AVPlayerItem(asset: asset)
                let qp = AVQueuePlayer(playerItem: item)
                self.player = qp
                self.player?.isMuted = true
                self.playerLooper = AVPlayerLooper(player: qp, templateItem: item)
                
                let layer = AVPlayerLayer(player: qp)
                layer.videoGravity = .resizeAspectFill
                self.videoContainer.layer?.addSublayer(layer)
                self.playerLayer = layer
                
                let videoSize = asset.tracks(withMediaType: .video).first?.controlledSize ?? NSSize(width: 1, height: 1)
                self.videoAspectRatio = videoSize.width / max(1.0, videoSize.height)
                
                // Time Observer
                let interval = CMTime(seconds: 0.033, preferredTimescale: 600) // ~30fps update
                self.timeObserver = self.player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
                    guard let self = self, let duration = self.player?.currentItem?.duration.seconds, duration > 0 else { return }
                    self.onTimeUpdate?(time.seconds, duration)
                }

                self.player?.play()
                self.setDefaultLayout()
                self.updateUI()
            }
        }
    }
    
    func togglePlayPause() {
        if playerRate == 0 {
            player?.play()
        } else {
            player?.pause()
        }
    }
    
    func seek(to time: Double) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        player?.seek(to: cmTime, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    private func setDefaultLayout() {
        guard bounds.width > 0 else { return }
        let cw = bounds.width
        let ch = cw * (30.0 / 1000.0)
        cropRect = NSRect(x: 0, y: (bounds.height - ch) / 2, width: cw, height: ch)
        
        let vw = bounds.width
        let vh = vw / videoAspectRatio
        videoRect = NSRect(x: 0, y: (bounds.height - vh) / 2, width: vw, height: vh)
    }

    private func updateUI() {
        guard bounds.width > 0 else { return }
        cropRect.origin.x = 0
        cropRect.size.width = bounds.width
        cropRect.size.height = bounds.width * (30.0 / 1000.0)
        cropRect.origin.y = max(0, min(cropRect.origin.y, bounds.height - cropRect.height))
        
        videoContainer.frame = videoRect
        playerLayer?.frame = videoContainer.bounds
        cropBox.frame = cropRect
        dragHandle.frame = NSRect(x: cropRect.maxX - 8, y: cropRect.midY - 10, width: 6, height: 20)
        resizeHandle.frame = NSRect(x: videoRect.maxX - 15, y: videoRect.minY, width: 15, height: 15)
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        lastMousePoint = point
        if resizeHandle.frame.contains(point) { isResizingVideo = true }
        else if dragHandle.frame.contains(point) || cropBox.frame.contains(point) { isDraggingCropBox = true }
        else { isMovingVideo = true }
    }

    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let deltaY = point.y - lastMousePoint.y
        let deltaX = point.x - lastMousePoint.x
        lastMousePoint = point

        if isResizingVideo {
            let oldTopY = videoRect.maxY
            let newWidth = max(50, videoRect.width + deltaX)
            let newHeight = newWidth / videoAspectRatio
            videoRect.size = NSSize(width: newWidth, height: newHeight)
            videoRect.origin.y = oldTopY - newHeight
        } else if isDraggingCropBox {
            cropRect.origin.y += deltaY
        } else if isMovingVideo {
            videoRect.origin.x += deltaX
            videoRect.origin.y += deltaY
        }
        updateUI()
        onCropChange?()
    }

    override func mouseUp(with event: NSEvent) {
        isDraggingCropBox = false
        isResizingVideo = false
        isMovingVideo = false
    }
}

// MARK: - VideoPlayerView
class VideoPlayerView: NSView {
    private var player: AVQueuePlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerLooper: AVPlayerLooper?
    private var currentVideoURL: URL?
    private var videoAspectRatio: CGFloat = 1.0

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        self.wantsLayer = true
        self.layer?.backgroundColor = NSColor.black.cgColor
        self.layer?.cornerRadius = 10
        self.layer?.masksToBounds = true
    }

    func setVideo(url: URL, offset: CGPoint = .zero, scale: CGFloat = 1.0) {
        if let current = currentVideoURL, current == url, let layer = playerLayer {
            let drawW = self.bounds.width * scale
            let drawH = drawW / videoAspectRatio
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            layer.frame = CGRect(x: offset.x, y: offset.y, width: drawW, height: drawH)
            CATransaction.commit()
            return
        }

        player?.pause()
        playerLayer?.removeFromSuperlayer()
        currentVideoURL = url
        
        let asset = AVAsset(url: url)
        asset.loadValuesAsynchronously(forKeys: ["tracks"]) { [weak self] in
            guard let self = self, self.currentVideoURL == url else { return }
            DispatchQueue.main.async {
                let playerItem = AVPlayerItem(asset: asset)
                playerItem.preferredForwardBufferDuration = 1.0
                
                self.player = AVQueuePlayer(playerItem: playerItem)
                self.player?.isMuted = true
                self.player?.automaticallyWaitsToMinimizeStalling = false
                
                self.playerLooper = AVPlayerLooper(player: self.player!, templateItem: playerItem)
                
                let layer = AVPlayerLayer(player: self.player)
                
                let videoSize = asset.tracks(withMediaType: .video).first?.controlledSize ?? self.bounds.size
                self.videoAspectRatio = videoSize.width / max(1, videoSize.height)
                let drawW = self.bounds.width * scale
                let drawH = drawW / self.videoAspectRatio
                
                layer.frame = CGRect(x: offset.x, y: offset.y, width: drawW, height: drawH)
                layer.videoGravity = .resizeAspectFill
                
                if let viewLayer = self.layer {
                    viewLayer.addSublayer(layer)
                }
                self.playerLayer = layer
                
                self.player?.play()
            }
        }
    }

    override func layout() {
        super.layout()
    }
}