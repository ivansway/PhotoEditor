//
//  AppDIContainer.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import Swinject

class AppDIContainer {
    static let shared = AppDIContainer()
    
    let assembler: Assembler

    private init() {
        assembler = Assembler([
            /// Main
            AppCoordinatorAssembly(),
            
            /// Auth
            AuthCoordinatorAssembly(),
            AuthServicesAssembly(),
            AuthViewModelAssembly(),
            AuthViewAssembly(),
            UtilsAssembly(),
            
            /// Edit Photo
            EditPhotoViewAssembly(),
            EditPhotoViewModelAssembly(),
            EditPhotoCoordinatorAssembly(),
            EditPhotoServicesAssembly()
        ])
    }
}
