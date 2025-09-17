//
//  EditPhotoView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 13.09.2025.
//

import SwiftUI

struct EditPhotoView: View {
    @ObservedObject var viewModel: EditPhotoViewModel
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Spacer()
                VStack(alignment: .leading, spacing: 6) {
                    Button { viewModel.showSourceAlert = true } label: { Label("Фото", systemImage: "photo") }
                    Button { viewModel.isDrawingEnabled.toggle() } label: { Label(viewModel.isDrawingEnabled ? "Рисовать" : "Рис.", systemImage: "pencil") }
                    Button { viewModel.showAddTextSheet = true } label: { Label("Текст", systemImage: "textformat") }
                    Button { viewModel.showFilters.toggle() } label: { Label("Фильтры", systemImage: "slider.horizontal.3") }
                }
                Spacer()
                VStack(alignment: .leading, spacing: 6) {
                    Button { viewModel.rotateWorkingImage(by: -90) } label: { Image(systemName: "rotate.left.fill") }
                    Button { viewModel.rotateWorkingImage(by: 90) } label: { Image(systemName: "rotate.right.fill") }
                    Button { viewModel.saveAction() } label: { Label("Сохранить", systemImage: "square.and.arrow.down") }
                    Button { viewModel.shareImageWithHelper()  } label: { Label("Поделиться", systemImage: "square.and.arrow.up") }
                }
                Spacer()
            }
            .padding(.top, 8)

            // canvas area
            GeometryReader { geo in
                ZStack {
                    if let image = viewModel.workingImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()

                        if let flat = viewModel.flattenedDrawingImage {
                            Image(uiImage: flat)
                                .resizable()
                                .scaledToFit()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                        }

                        // PencilKit canvas
                        PKCanvas(
                            drawing: $viewModel.drawing,
                            isDrawingEnabled: viewModel.isDrawingEnabled,
                            workingImage: $viewModel.workingImage,
                            canvasFitRect: $viewModel.canvasFitRect,
                            viewModel: viewModel
                        )
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()

                        ForEach($viewModel.textOverlays) { $overlay in
                            let imageSize = viewModel.workingImage!.size
                            let fit = viewModel.fittedRect(for: imageSize, in: geo.size)
                            let viewX = fit.origin.x + (overlay.position.x / imageSize.width) * fit.size.width
                            let viewY = fit.origin.y + (overlay.position.y / imageSize.height) * fit.size.height

                            Text(overlay.text)
                                .font(.custom(overlay.fontName, size: overlay.fontSize * overlay.scale))
                                .foregroundColor(overlay.color)
                                .rotationEffect(overlay.rotation)
                                .position(x: viewX, y: viewY)
                                .gesture(
                                    DragGesture()
                                        .onChanged { value in
                                            let dx = value.translation.width
                                            let dy = value.translation.height
                                            let imgDx = dx / fit.size.width * imageSize.width
                                            let imgDy = dy / fit.size.height * imageSize.height
                                            overlay.position.x += imgDx
                                            overlay.position.y += imgDy
                                        }
                                )
                        }
                    } else {
                        Rectangle().foregroundColor(Color(white: 0.97))
                            .overlay(Text("Нет изображения").foregroundColor(.gray))
                    }
                }
            }

            if viewModel.showFilters {
                FiltersView(vm: viewModel)
            }
        }
        .overlay {
            if viewModel.isLoading {
                AppProgressView()
            }
        }
        .sheet(item: $viewModel.imageSource) { src in
            ImagePicker(sourceType: src.uiSourceType, selectedImage: Binding(get: { viewModel.originalImage }, set: { new in
                if let img = new {
                    viewModel.setImage(img)
                }
                viewModel.imageSource = nil
            }))
        }
        .alert("Выберите источник", isPresented: $viewModel.showSourceAlert) {
            Button("Камера") { viewModel.imageSource = .camera }
            Button("Галерея") { viewModel.imageSource = .library }
            Button("Отмена", role: .cancel) {}
        }
        .sheet(isPresented: $viewModel.showAddTextSheet) {
            AddTextSheet(vm: viewModel)
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let export = viewModel.exportImage {
                ActivityViewController(activityItems: [export])
            } else {
                Text("Нет изображения")
            }
        }
        .banner(
            message: $viewModel.bannerMessage,
            backgroundColor: viewModel.bannerColor.value,
            autoHideAfter: 5,
            bottomPadding: 30
        )
    }
}
