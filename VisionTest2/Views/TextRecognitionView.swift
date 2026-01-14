import SwiftUI
import PhotosUI

struct TextRecognitionView: View {

    @StateObject private var viewModel = TextRecognitionViewModel()
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Text("앨범에서 이미지 선택")
                        .font(.headline)
                }
                .onChange(of: selectedItem) { viewModel.handlePhotoItem($0) }

                if let message = viewModel.errorMessage {
                    Text(message)
                        .foregroundStyle(.red)
                        .font(.caption)
                }

                // 원본 이미지 + 박스
                if let uiImage = viewModel.selectedImage {
                    GeometryReader { geo in
                        ZStack(alignment: .topLeading) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: geo.size.width, height: geo.size.height)

                            ForEach(viewModel.recognizedTexts) { item in
                                let r = viewModel.rectInView(
                                    from: item.boundingBox,
                                    imageSize: uiImage.size,
                                    containerSize: geo.size
                                )

                                Rectangle()
                                    .stroke(.red, lineWidth: 2)
                                    .frame(width: r.width, height: r.height)
                                    .offset(x: r.minX, y: r.minY)
                            }
                        }
                    }
                    .frame(height: 280)
                    .clipped()
                }

                // (디버그) 전처리된 이미지 확인
//                if let processed = viewModel.processedImage {
//                    VStack(alignment: .leading, spacing: 8) {
//                        Text("전처리된 이미지(디버그)")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//
//                        Image(uiImage: processed)
//                            .resizable()
//                            .scaledToFit()
//                            .frame(height: 160)
//                            .clipped()
//                    }
//                }

                // 인식된 텍스트 목록
                List(viewModel.recognizedTexts) { item in
                    Text(item.content)
                }
            }
            .padding()
            .navigationTitle("Vision OCR + Boxes")
        }
    }
}

