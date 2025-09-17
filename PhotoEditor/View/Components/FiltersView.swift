//
//  FiltersView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

struct FiltersView: View {
    @ObservedObject var vm: EditPhotoViewModel
    let filters = ["CIPhotoEffectMono","CIPhotoEffectChrome","CIPhotoEffectNoir","CISepiaTone","CIColorInvert"]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                Button("None") { vm.selectedFilter = nil }
                ForEach(filters, id: \.self) { f in
                    Button {
                        vm.selectedFilter = f
                    } label: {
                        Text(f.replacingOccurrences(of: "CIPhotoEffect", with: ""))
                            .padding(8)
                            .background(vm.selectedFilter == f ? Color.blue.opacity(0.2) : Color.clear)
                            .cornerRadius(8)
                    }
                }
            }.padding(.horizontal)
        }
        .frame(height: 60)
    }
}
