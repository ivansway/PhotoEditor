//
//  MainAssembly.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 14.09.2025.
//

import Swinject

final class AppCoordinatorAssembly: Assembly {
    func assemble(container: Container) {
        container.register((any AppCoordinatorProtocol).self) { _ in
            let authCoordinator = container.resolve((any AuthCoordinatorProtocol).self)!
            let editPhotoCoordinator = container.resolve((any EditPhotoCoordinatorProtocol).self)!
            let coordinator = AppCoordinator(container: container,
                                             authCoordinator: authCoordinator,
                                             editPhotoCoordinator: editPhotoCoordinator)
            return coordinator
        }
    }
}

