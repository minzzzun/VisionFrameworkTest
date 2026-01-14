//
//  TextRecognitionView.swift
//  VisionTest2
//
//  Created by 김민준 on 1/14/26.
//

import SwiftUI
import PhotosUI
import Combine

struct TextRecognitionView: View {
    @StateObject var viewModel = TextRecognitionViewModel()
    @State var selectedItem: PhotosPickerItem?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16){
                PhotosPicker(
                    selection: $selectedItem,
                    matching: .images
                ){
                    Text("앨범에서 이미지 선택")
                        .font(.headline)
                }
                .onChange(of: selectedItem) {
                    viewModel.handlePhotoItem($0)
                }
                
                if let image = viewModel.selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 250)
                }
                
//                if viewModel.isLoading {
//                    ProgressView("텍스트 인식중")
//                }
                
                List(viewModel.recognizedTexts){ text in
                    Text(text.content)
                }
                
                Spacer()
                
            }
            .padding()
            .navigationTitle("Vision OCR Test")
        }
    }
}
