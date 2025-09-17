//
//  EditPhotoEssembly.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 13.09.2025.
//

import Foundation
import Swinject

final class EditPhotoViewAssembly: Assembly {
    func assemble(container: Container) {
        container.register(EditPhotoView.self) { resolver in
            let viewModel = resolver.resolve(EditPhotoViewModel.self)!
            return EditPhotoView(viewModel: viewModel)
        }
    }
}

final class EditPhotoViewModelAssembly: Assembly {
    func assemble(container: Container) {
        container.register(EditPhotoViewModel.self) { _ in
            let shareHelper = container.resolve(ShareServiceProtocol.self)!
            let exportHelper = container.resolve(ImageExportServiceProtocol.self)!
            return EditPhotoViewModel(shareHelper: shareHelper, exportService: exportHelper)
        }
    }
}

final class EditPhotoCoordinatorAssembly: Assembly {
    func assemble(container: Container) {
        container.register((any EditPhotoCoordinatorProtocol).self) { _ in
            EditPhotoCoordinator(container: container)
        }
    }
}

final class EditPhotoServicesAssembly: Assembly {
    func assemble(container: Container) {
        container.register((any ShareServiceProtocol).self) { _ in
            ShareService()
        }
        container.register((any ImageExportServiceProtocol).self) { _ in
            ImageExportService()
        }
    }
}
