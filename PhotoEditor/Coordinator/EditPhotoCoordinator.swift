//
//  EditPhotoCoordinator.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 14.09.2025.
//

import Swinject
import SwiftUI

protocol EditPhotoCoordinatorProtocol: ObservableObject {
    func buildEditPhotoView() -> AnyView
}

final class EditPhotoCoordinator: EditPhotoCoordinatorProtocol {
    private let container: Resolver
    init(container: Resolver) { self.container = container }
}

extension EditPhotoCoordinator {
    func buildEditPhotoView() -> AnyView {
        let view = container.resolve(EditPhotoView.self)!
        return AnyView(view)
    }
}
