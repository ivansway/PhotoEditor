//
//  AppCoordinator.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 14.09.2025.
//

import Foundation
import Swinject
import SwiftUI

protocol AppCoordinatorProtocol: ObservableObject {

}

final class AppCoordinator: AppCoordinatorProtocol, ObservableObject {
    // NavigationPath только для основной части приложения
    @Published var editPhotoPath = NavigationPath()
    @Published var authPath = NavigationPath()

    private let container: Resolver
    let authCoordinator: any AuthCoordinatorProtocol
    let editPhotoCoordinator: any EditPhotoCoordinatorProtocol
    @ObservedObject var authViewModel: AuthViewModel
    
    init(container: Resolver,
         authCoordinator: any AuthCoordinatorProtocol,
         editPhotoCoordinator: any EditPhotoCoordinatorProtocol) {
        self.container = container
        self.authCoordinator = authCoordinator
        self.editPhotoCoordinator = editPhotoCoordinator
        self.authViewModel = container.resolve(AuthViewModel.self)!
    }
    
    func rootView() -> some View {
        RootView(coordinator: self)
    }
}

struct RootView: View {
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        Group {
            if coordinator.authViewModel.isLoggedIn {
                // 👇 основной NavigationStack для залогиненной части
                NavigationStack(path: $coordinator.editPhotoPath) {
                    coordinator.editPhotoCoordinator.buildEditPhotoView()
                        .navigationDestination(for: MainRoute.self) { route in
                            switch route {
                            case .editPhoto:
                                coordinator.editPhotoCoordinator.buildEditPhotoView()
                            }
                        }
                }
            } else {
                // 👇 LoginView сам содержит NavigationStack
                coordinator.authCoordinator.buildLoginView(viewModel: coordinator.authViewModel) {
                    // коллбек при логине — очищаем стек
                    coordinator.editPhotoPath = NavigationPath()
                }
            }
//            coordinator.authCoordinator.buildLoginView(viewModel: coordinator.authViewModel) {
//                // коллбек при логине — очищаем стек
//                coordinator.editPhotoPath = NavigationPath()
//            }
        }
    }
}

enum MainRoute: Hashable {
    case editPhoto
}
