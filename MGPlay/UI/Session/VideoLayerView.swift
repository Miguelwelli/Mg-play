//  VideoLayerView.swift
//  MGPlay
//
//  UIViewRepresentable wrapping AVSampleBufferDisplayLayer for
//  low-latency video rendering (the layer performs the H.264 decode).
//

import SwiftUI
import AVFoundation
import CoreMedia
import UIKit

final class VideoLayerUIView: UIView {
    static override var layerClass: AnyClass { AVSampleBufferDisplayLayer.self }
    var displayLayer: AVSampleBufferDisplayLayer { layer as! AVSampleBufferDisplayLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        displayLayer.videoGravity = .resizeAspect
        displayLayer.backgroundColor = UIColor.black.cgColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func enqueue(_ sampleBuffer: CMSampleBuffer) {
        if displayLayer.status == .failed {
            displayLayer.flush()
        }
        displayLayer.enqueue(sampleBuffer)
    }

    func applyFit(_ mode: String) {
        switch mode {
        case "Fill":
            displayLayer.videoGravity = .resizeAspectFill
        case "Stretch":
            displayLayer.videoGravity = .resize
        default:
            displayLayer.videoGravity = .resizeAspect
        }
    }

    /// Capture the currently displayed frame (used by the Screenshot button).
    func snapshotImage() -> UIImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        let renderer = UIGraphicsImageRenderer(bounds: bounds, format: format)
        return renderer.image { ctx in
            UIColor.black.setFill()
            ctx.fill(bounds)
            layer.render(in: ctx.cgContext)
        }
    }
}

/// Tiny holder bridging SwiftUI state to the UIView we render into.
final class VideoRenderer: ObservableObject {
    weak var layerView: VideoLayerUIView?

    /// Fit mode shown in the session menu ("Original" / "Fill" / "Stretch").
    @Published var fitMode: String = "Original" {
        didSet { layerView?.applyFit(fitMode) }
    }

    func enqueue(_ sampleBuffer: CMSampleBuffer) {
        layerView?.enqueue(sampleBuffer)
    }
}

struct VideoLayerView: UIViewRepresentable {
    @ObservedObject var renderer: VideoRenderer

    func makeUIView(context: Context) -> VideoLayerUIView {
        let view = VideoLayerUIView()
        renderer.layerView = view
        view.applyFit(renderer.fitMode)
        return view
    }

    func updateUIView(_ uiView: VideoLayerUIView, context: Context) {
        uiView.applyFit(renderer.fitMode)
    }

    static func dismantleUIView(_ uiView: VideoLayerUIView, coordinator: ()) {
        uiView.removeFromSuperview()
    }
}
