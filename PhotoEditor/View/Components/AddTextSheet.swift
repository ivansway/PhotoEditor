//
//  AddTextSheet.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

struct AddTextSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var vm: EditPhotoViewModel
    @State private var text: String = "Новый текст"
    @State private var fontSize: CGFloat = 32
    @State private var color: Color = .white
    @State private var rotation: Double = 0

    var body: some View {
        NavigationView {
            Form {
                Section { TextField("Текст", text: $text) }
                Section { Slider(value: $fontSize, in: 12...72, step: 1) { Text("Размер") } }
                Section { ColorPicker("Цвет", selection: $color) }
                Section {
                    VStack(alignment: .leading) {
                        Text("Поворот: \(Int(rotation))°")
                        Slider(value: $rotation, in: -180...180, step: 1)
                    }
                }
            }
            .navigationBarTitle("Добавить текст", displayMode: .inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        // Изображение располагаем по центру изображения
                        if let image = vm.workingImage {
                            let center = CGPoint(x: image.size.width/2, y: image.size.height/2)
                            let overlay = TextOverlayModel(text: text, fontSize: fontSize, color: color, position: center, rotation: .degrees(rotation))
                            vm.textOverlays.append(overlay)
                        } else {
                            let overlay = TextOverlayModel(text: text, fontSize: fontSize, color: color, position: CGPoint(x: 100, y: 100), rotation: .degrees(rotation))
                            vm.textOverlays.append(overlay)
                        }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
        }
    }
}
