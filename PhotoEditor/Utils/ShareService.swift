//
//  ShareHelper.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI
import UIKit

// MARK: - Протокол для шаринга (ShareProtocol)
protocol ShareServiceProtocol {
    /// Шарит изображение. По завершении вызывает completion с success (если пользователь реально поделился)
    /// или с ошибкой (если произошла ошибка или пользователь отменил).
    func shareImage(_ image: UIImage, completion: @escaping (Result<Void, Error>) -> Void)
}

// MARK: - Реализация ShareHelper (только шаринг, без сохранения в фотоальбом)
final class ShareService: NSObject, ShareServiceProtocol {

    // Конвертация изображения в JPEG
    private func convertToJPEGData(_ image: UIImage, quality: CGFloat = 1.0) -> Data? {
        return image.jpegData(compressionQuality: quality)
    }

    // Основной метод шаринга (реализация протокола)
    func shareImage(_ image: UIImage, completion: @escaping (Result<Void, Error>) -> Void) {
        // Получаем текущий rootViewController (у вас должен быть extension UIApplication.currentRootViewController)
        guard let rootVC = UIApplication.shared.currentRootViewController else {
            DispatchQueue.main.async {
                completion(.failure(NSError(domain: "ShareHelper", code: 1, userInfo: [NSLocalizedDescriptionKey: "Не удалось получить rootViewController"])))
            }
            return
        }

        // Попытаться записать JPEG во временный файл (лучше для "Сохранить в Файлы" и т.п.),
        // если не получилось — fallback на UIImage.
        if let jpegData = convertToJPEGData(image) {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("shared_image_\(UUID().uuidString).jpg")
            do {
                try jpegData.write(to: tempURL, options: .atomic)
                // Передаём URL в ActivityViewController
                presentActivityController(items: [tempURL], from: rootVC, cleanup: {
                    // удаляем файл в cleanup (если он остался)
                    try? FileManager.default.removeItem(at: tempURL)
                }) { result in
                    DispatchQueue.main.async { completion(result) }
                }
            } catch {
                // Если не удалось записать файл — шарим UIImage напрямую
                presentActivityController(items: [image], from: rootVC, cleanup: nil) { result in
                    DispatchQueue.main.async { completion(result) }
                }
            }
        } else {
            // Не удалось получить jpegData — шарим UIImage напрямую
            presentActivityController(items: [image], from: rootVC, cleanup: nil) { result in
                DispatchQueue.main.async { completion(result) }
            }
        }
    }

    // Вспомогательная функция показа UIActivityViewController.
    // cleanup — опционально (например удалить временный файл).
    // completionResult — возвращает Result<Void, Error> по завершении.
    private func presentActivityController(items: [Any],
                                           from rootVC: UIViewController,
                                           cleanup: (() -> Void)? = nil,
                                           completionResult: @escaping (Result<Void, Error>) -> Void) {
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)

        // iPad popover anchor — используем корректную переменную rootVC (исправлено)
        if let pop = activityVC.popoverPresentationController {
            pop.sourceView = rootVC.view
            pop.sourceRect = CGRect(x: rootVC.view.bounds.midX,
                                    y: rootVC.view.bounds.midY,
                                    width: 0,
                                    height: 0)
            pop.permittedArrowDirections = []
        }

        DispatchQueue.main.async {
            // Найдём текущий презентующий контроллер и закроем ранее открытый ActivityVC, если он есть
            var presenter: UIViewController = rootVC
            while let p = presenter.presentedViewController {
                if p is UIActivityViewController {
                    p.dismiss(animated: false, completion: nil)
                    break
                }
                presenter = p
            }

            presenter.present(activityVC, animated: true, completion: nil)

            // Обработчик завершения шаринга
            activityVC.completionWithItemsHandler = { _, completed, _, activityError in
                // Выполняем очистку сразу (удаление файла и т.п.)
                cleanup?()

                // Если система вернула ошибку — отдадим её
                if let err = activityError {
                    completionResult(.failure(err))
                    return
                }

                // Если пользователь выполнил действие — success
                if completed {
                    completionResult(.success(()))
                } else {
                    // иначе — отмена пользователем — считаем это "ошибкой" с понятным описанием
                    let cancelErr = NSError(domain: "ShareHelper", code: 5, userInfo: [NSLocalizedDescriptionKey: "Шеринг отменён пользователем"])
                    completionResult(.failure(cancelErr))
                }
            }
        }
    }
}
