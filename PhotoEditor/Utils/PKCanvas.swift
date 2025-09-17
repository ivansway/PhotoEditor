//
//  PKCanvas.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI
import PencilKit

struct PKCanvas: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    var isDrawingEnabled: Bool = true
    @Binding var workingImage: UIImage?
    @Binding var canvasFitRect: CGRect

    var viewModel: EditPhotoViewModel

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .anyInput
        canvas.delegate = context.coordinator
        canvas.allowsFingerDrawing = true
        canvas.tool = PKInkingTool(.pen, color: .white, width: 6)

        DispatchQueue.main.async {
            viewModel.canvasView = canvas
        }

        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if uiView.drawing != drawing {
            uiView.drawing = drawing
        }
        uiView.isUserInteractionEnabled = isDrawingEnabled

        if let image = workingImage {
            let fit = fittedRect(for: image.size, in: uiView.bounds.size)
            if canvasFitRect != fit {
                DispatchQueue.main.async {
                    self.canvasFitRect = fit
                }
            }
        } else {
            if canvasFitRect != .zero {
                DispatchQueue.main.async {
                    self.canvasFitRect = .zero
                }
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // same fittedRect logic as in EditPhotoView
    private func fittedRect(for imageSize: CGSize, in containerSize: CGSize) -> CGRect {
        guard imageSize.width > 0 && imageSize.height > 0 else { return .zero }
        let imageAspect = imageSize.width / imageSize.height
        let containerAspect = containerSize.width / containerSize.height
        var fitSize = CGSize.zero
        if imageAspect > containerAspect {
            // image is wider — fit by width
            fitSize.width = containerSize.width
            fitSize.height = containerSize.width / imageAspect
        } else {
            fitSize.height = containerSize.height
            fitSize.width = containerSize.height * imageAspect
        }
        let origin = CGPoint(x: (containerSize.width - fitSize.width) / 2.0, y: (containerSize.height - fitSize.height) / 2.0)
        return CGRect(origin: origin, size: fitSize)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: PKCanvas
        init(_ parent: PKCanvas) { self.parent = parent }
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            DispatchQueue.main.async {
                self.parent.drawing = canvasView.drawing
            }
        }
    }
}

