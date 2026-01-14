import SwiftUI
import PhotosUI

struct TextRecognitionView: View {

    @StateObject private var viewModel = TextRecognitionViewModel()
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 16) {

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Text("앨범에서 이미지 선택")
                    .font(.headline)
            }
            .onChange(of: selectedItem) { viewModel.handlePhotoItem($0) }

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
                .frame(height: 320)
                .clipped()
            }

            // 텍스트 목록도 같이 보기(디버깅에 도움)
            List(viewModel.recognizedTexts) { item in
                Text(item.content)
            }
        }
        .padding()
    }
}

