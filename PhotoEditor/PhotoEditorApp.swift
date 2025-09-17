//
//  PhotoEditorApp.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import SwiftUI
import GoogleSignIn
import FirebaseCore

@main
struct PhotoEditorApp: App {
    
    @StateObject private var coordinator: AppCoordinator

    init() {
        let resolver = AppDIContainer.shared.assembler.resolver
        _coordinator = StateObject(wrappedValue: AppCoordinator(container: resolver,
                                                                authCoordinator: resolver.resolve((any AuthCoordinatorProtocol).self)!,
                                                                editPhotoCoordinator: resolver.resolve((any EditPhotoCoordinatorProtocol).self)!))
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            coordinator.rootView()
        }
    }
}
