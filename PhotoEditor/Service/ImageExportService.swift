//
//  ImageExportService.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import PencilKit

// MARK: - Протокол сервиса экспорта изображения
/// Сервис, который собирает итоговое изображение (фон + штрихи + тексты).
/// Реализует ту же логику, что была в exportMergedImage — просто вынесено в сервис.
protocol ImageExportServiceProtocol {
    /// Собирает итоговое изображение.
    /// - параметры: передавай рабочее изображение + данные по штрихам/холсту/текстам.
    func exportMergedImage(
        baseImage: UIImage,
        flattenedDrawingImage: UIImage?,
        drawing: PKDrawing,
        canvasView: PKCanvasView?,
        canvasFitRect: CGRect,
        textOverlays: [TextOverlayModel],
        completion: @escaping (UIImage?) -> Void
    )
}

// MARK: - Реализация ImageExporting (логика копирована без изменений)
final class ImageExportService: ImageExportServiceProtocol {
    // Реализация точно повторяет предыдущую логику экспорта (перенесена в сервис).
    func exportMergedImage(
        baseImage: UIImage,
        flattenedDrawingImage: UIImage?,
        drawing: PKDrawing,
        canvasView: PKCanvasView?,
        canvasFitRect: CGRect,
        textOverlays: [TextOverlayModel],
        completion: @escaping (UIImage?) -> Void
    ) {
        let finalSize = baseImage.size

        // Сначала собираем рисунки (flattened + canvas)
        var strokesForExport: UIImage? = nil
        if let flat = flattenedDrawingImage {
            strokesForExport = (flat.size == finalSize) ? flat : flat.resized(to: finalSize)
        }

        var liveCanvasImage: UIImage? = nil
        if let canvas = canvasView {
            if canvasFitRect.width > 0 && canvasFitRect.height > 0 {
                let scale = finalSize.width / canvasFitRect.width
                liveCanvasImage = canvas.drawing.image(from: canvasFitRect, scale: scale)
            } else if canvas.drawing.bounds.width > 0 {
                let scale = finalSize.width / canvas.drawing.bounds.width
                liveCanvasImage = canvas.drawing.image(from: canvas.drawing.bounds, scale: scale)
            }
        } else if drawing.bounds.width > 0 {
            let scale = finalSize.width / drawing.bounds.width
            liveCanvasImage = drawing.image(from: drawing.bounds, scale: scale)
        }

        if let live = liveCanvasImage, live.size != finalSize {
            liveCanvasImage = live.resized(to: finalSize)
        }

        if let flat = strokesForExport, let live = liveCanvasImage {
            strokesForExport = mergeImages([flat, live], size: finalSize)
        } else {
            strokesForExport = strokesForExport ?? liveCanvasImage
        }

        // Собираем всё в одно изображение (фон + штрихи + тексты)
        DispatchQueue.global(qos: .userInitiated).async {
            let renderer = UIGraphicsImageRenderer(size: finalSize)
            let merged = renderer.image { ctx in
                baseImage.draw(in: CGRect(origin: .zero, size: finalSize))

                if let dImg = strokesForExport {
                    dImg.draw(in: CGRect(origin: .zero, size: finalSize))
                }

                // Рисуем текстовые элементы (логика совпадает с исходной)
                for overlay in textOverlays {
                    let fitWidth = max(canvasFitRect.width, 1)
                    let scaleFactor = finalSize.width / fitWidth
                    let fontSize = overlay.fontSize * overlay.scale * scaleFactor
                    let uiFont = UIFont(name: overlay.fontName, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
                    let uiColor = UIColor(overlay.color)
                    let para = NSMutableParagraphStyle()
                    para.alignment = .center
                    let attrs: [NSAttributedString.Key: Any] = [
                        .font: uiFont,
                        .foregroundColor: uiColor,
                        .paragraphStyle: para
                    ]

                    let attributed = NSAttributedString(string: overlay.text, attributes: attrs)
                    let textSize = attributed.size()
                    let rect = CGRect(
                        x: overlay.position.x - textSize.width/2,
                        y: overlay.position.y - textSize.height/2,
                        width: textSize.width,
                        height: textSize.height
                    )

                    ctx.cgContext.saveGState()
                    ctx.cgContext.translateBy(x: overlay.position.x, y: overlay.position.y)
                    ctx.cgContext.rotate(by: CGFloat(overlay.rotation.radians))
                    ctx.cgContext.translateBy(x: -overlay.position.x, y: -overlay.position.y)
                    attributed.draw(in: rect)
                    ctx.cgContext.restoreGState()
                }
            }
            DispatchQueue.main.async { completion(merged) }
        }
    }

    // Вспомогательный метод объединения (точно как в старом VM)
    private func mergeImages(_ images: [UIImage?], size: CGSize) -> UIImage? {
        let valid = images.compactMap { $0 }
        guard !valid.isEmpty else { return nil }
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            for img in valid {
                img.draw(in: CGRect(origin: .zero, size: size))
            }
        }
    }
}
