//
//  EditPhotoViewModel.swift
//  EditPhotoViewModel
//
//  Created by Ivan Myrza on 14.09.2025.
//

import SwiftUI
import PencilKit
import Photos

final class EditPhotoViewModel: ObservableObject {

    // MARK: - Хранение изображений и данных для редактирования
    @Published var originalImage: UIImage? = nil              // Оригинальное изображение
    @Published var workingImage: UIImage? = nil               // Рабочая копия для применения фильтров/правок
    @Published var drawing: PKDrawing = PKDrawing()           // Рисунок пользователя (Apple Pencil / пальцем)
    @Published var textOverlays: [TextOverlayModel] = []      // Текстовые элементы, наложенные на картинку
    @Published var flattenedDrawingImage: UIImage? = nil      // Сведённый рисунок (для экспорта/сохранения)
    @Published var exportImage: UIImage? = nil                // Итоговое изображение для сохранения/шаринга

    // MARK: - Состояние UI (управление экранами и алертами)
    @Published var showSourceAlert = false                    // Показать алерт выбора источника изображения
    @Published var imageSource: ImageSource? = nil            // Источник изображения (камера, галерея и т.д.)
    @Published var showFilters = false                        // Показывать ли меню фильтров
    @Published var showSaveConfirmation = false               // Показывать ли подтверждение сохранения
    @Published var showShareSheet = false                     // Показать системный экран шаринга (VM управляет показом UI)
    @Published var isDrawingEnabled: Bool = false             // Включен ли режим рисования
    @Published var showAddTextSheet = false                   // Показывать ли меню добавления текста
    @Published var bannerMessage: String? = nil                // Текст ошибки (например при шаринге)
    @Published var isLoading: Bool = false
    @Published var bannerColor: BannerColorState = .blue

    // MARK: - Фильтры
    @Published var selectedFilter: String? = nil {            // Выбранный фильтр (по имени)
        didSet { applyFilter() }                              // При изменении сразу применяем фильтр
    }
    private let ciContext = CIContext()                       // Core Image контекст для применения фильтров

    // MARK: - Параметры холста
    @Published var canvasFitRect: CGRect = .zero              // Размер и позиция холста для корректного отображения
    weak var canvasView: PKCanvasView?                        // Ссылка на реальный PKCanvasView (UIKit)

    // MARK: - Зависимости
    private let shareService: ShareServiceProtocol
    private let exportService: ImageExportServiceProtocol

    // MARK: - Инициализация
    init(shareHelper: ShareServiceProtocol, exportService: ImageExportServiceProtocol) {
        self.shareService = shareHelper
        self.exportService = exportService
    }
}

extension EditPhotoViewModel {

    /// Устанавливает новое изображение как оригинал и рабочую копию, сбрасывает рисунки и тексты
    func setImage(_ image: UIImage) {
        originalImage = image
        workingImage = image
        drawing = PKDrawing()
        textOverlays = []
        flattenedDrawingImage = nil
    }

    /// Применяет выбранный фильтр к оригинальному изображению (асинхронно)
    func applyFilter() {
        guard let original = originalImage else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            var output: UIImage? = original
            if let name = self.selectedFilter, let ciFilter = CIFilter(name: name) {
                ciFilter.setValue(CIImage(image: original), forKey: kCIInputImageKey)
                if let ciOutput = ciFilter.outputImage,
                   let cg = self.ciContext.createCGImage(ciOutput, from: ciOutput.extent) {
                    output = UIImage(cgImage: cg, scale: original.scale, orientation: original.imageOrientation)
                }
            }
            DispatchQueue.main.async { self.workingImage = output }
        }
    }

    /// Поворачивает рабочее изображение и все связанные данные (рисунки, тексты)
    func rotateWorkingImage(by degrees: CGFloat) {
        guard let working = workingImage else { return }
        let radians = degrees * .pi / 180.0

        // 1) Получаем текущее изображение штрихов (из canvas или drawing)
        var newStrokes: UIImage? = nil
        if let canvas = canvasView, canvasFitRect.width > 0 && canvasFitRect.height > 0 {
            let scale = working.size.width / canvasFitRect.width
            newStrokes = canvas.drawing.image(from: canvasFitRect, scale: scale)
        } else if drawing.bounds.width > 0 {
            let scale = working.size.width / drawing.bounds.width
            newStrokes = drawing.image(from: drawing.bounds, scale: scale)
        }

        // 2) и 3) Подгоняем сохранённые изображения к рабочему размеру
        if let flat = flattenedDrawingImage, flat.size != working.size {
            flattenedDrawingImage = flat.resized(to: working.size)
        }
        if let strokes = newStrokes, strokes.size != working.size {
            newStrokes = strokes.resized(to: working.size)
        }

        // 4) Объединяем старые штрихи и новые
        var mergedStrokes: UIImage? = nil
        if let flat = flattenedDrawingImage, let strokes = newStrokes {
            mergedStrokes = mergeImages([flat, strokes], size: working.size)
        } else {
            mergedStrokes = newStrokes ?? flattenedDrawingImage
        }

        // 5) Поворачиваем базовое изображение
        guard let rotatedBase = working.rotated(by: radians) else { return }

        // 6) Поворачиваем все штрихи, чтобы совпадали с базой
        var rotatedStrokes: UIImage? = nil
        if let merged = mergedStrokes {
            rotatedStrokes = merged.rotated(by: radians)
        }

        // 7) Сохраняем новые штрихи
        flattenedDrawingImage = rotatedStrokes

        // 8) Очищаем текущий PKDrawing (и сам canvas)
        drawing = PKDrawing()
        DispatchQueue.main.async {
            self.canvasView?.drawing = PKDrawing()
        }

        // 9) Пересчитываем позиции текстов относительно центра
        let oldSize = working.size
        let newSize = rotatedBase.size
        for idx in textOverlays.indices {
            var ov = textOverlays[idx]
            let nx = (ov.position.x / oldSize.width) - 0.5
            let ny = (ov.position.y / oldSize.height) - 0.5
            let cosA = cos(radians)
            let sinA = sin(radians)
            let rx = nx * cosA - ny * sinA
            let ry = nx * sinA + ny * cosA
            let newX = (rx + 0.5) * newSize.width
            let newY = (ry + 0.5) * newSize.height
            ov.position = CGPoint(x: newX, y: newY)
            ov.rotation = ov.rotation + .radians(Double(radians))
            textOverlays[idx] = ov
        }

        // 10) Обновляем рабочие данные
        workingImage = rotatedBase
        originalImage = rotatedBase
    }
    
    /// Объединяет несколько изображений в одно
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

    /// Вызывает сервис экспорта
    func exportMergedImage(completion: @escaping (UIImage?) -> Void) {
        guard let base = workingImage else { completion(nil); return }
        exportService.exportMergedImage(
            baseImage: base,
            flattenedDrawingImage: flattenedDrawingImage,
            drawing: drawing,
            canvasView: canvasView,
            canvasFitRect: canvasFitRect,
            textOverlays: textOverlays,
            completion: completion
        )
    }

    /// Сохраняет изображение в фотоальбом (с проверкой доступа)
    func saveToPhotoLibrary(image: UIImage, completion: @escaping (Bool, Error?) -> Void) {
           if #available(iOS 14, *) {
               PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                   let allowed = (status == .authorized || status == .limited)
                   self.performSave(image: image, allowed: allowed) { success, error in
                       DispatchQueue.main.async {
                           // Сохраняем результат и выставляем баннер
                           completion(success, error)
                           if success {
                               self.bannerMessage = "Изображение сохранено"
                               self.bannerColor = .blue
                           } else {
                               self.bannerMessage = error?.localizedDescription ?? "Не удалось сохранить изображение"
                               self.bannerColor = .red
                           }
                       }
                   }
               }
           } else {
               PHPhotoLibrary.requestAuthorization { status in
                   let allowed = (status == .authorized || status == .limited)
                   self.performSave(image: image, allowed: allowed) { success, error in
                       DispatchQueue.main.async {
                           // Сохраняем результат и выставляем баннер
                           completion(success, error)
                           if success {
                               self.bannerMessage = "Изображение сохранено"
                               self.bannerColor = .blue
                           } else {
                               self.bannerMessage = error?.localizedDescription ?? "Не удалось сохранить изображение"
                               self.bannerColor = .red
                           }
                       }
                   }
               }
           }
       }

    /// Вспомогательный метод сохранения — оставил без изменений
    private func performSave(image: UIImage, allowed: Bool, completion: @escaping (Bool, Error?) -> Void) {
        guard allowed else { DispatchQueue.main.async { completion(false, nil) }; return }
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }) { success, error in
            DispatchQueue.main.async { completion(success, error) }
        }
    }

    /// Вызов шаринга: сначала экспортируем изображение через сервис, затем вызываем ShareProviding.
    /// Результат записывается в successMessage / errorMessage
    func shareImageWithHelper() {
        exportMergedImage { [weak self] merged in
            guard let self = self, let merged = merged else { return }
            // вызываем helper и обрабатываем результат
            self.shareService.shareImage(merged) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.bannerMessage = "Изображение успешно отправлено"
                        self.bannerColor = .blue
                    case .failure(let err):
                        self.bannerMessage = err.localizedDescription
                        self.bannerColor = .red

                    }
                }
            }
        }
    }

    /// Действие "Сохранить" — экспорт и сохранение в галерею
    func saveAction() {
        exportMergedImage { merged in
            guard let merged = merged else { return }
            self.exportImage = merged
            self.saveToPhotoLibrary(image: merged) { success, _ in
                self.showSaveConfirmation = success
            }
        }
    }

    /// Вычисляет rect, в который вписывается изображение по принципу .scaledToFit
    func fittedRect(for imageSize: CGSize, in containerSize: CGSize) -> CGRect {
        guard imageSize.width > 0 && imageSize.height > 0 else { return .zero }
        let imageAspect = imageSize.width / imageSize.height
        let containerAspect = containerSize.width / containerSize.height
        var fitSize = CGSize.zero
        if imageAspect > containerAspect {
            fitSize.width = containerSize.width
            fitSize.height = containerSize.width / imageAspect
        } else {
            fitSize.height = containerSize.height
            fitSize.width = containerSize.height * imageAspect
        }
        let origin = CGPoint(
            x: (containerSize.width - fitSize.width) / 2.0,
            y: (containerSize.height - fitSize.height) / 2.0
        )
        return CGRect(origin: origin, size: fitSize)
    }
}
