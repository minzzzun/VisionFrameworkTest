//
//  TextRecognitionViewModel.swift
//  VisionTest2
//
//  Created by 김민준 on 1/14/26.
//

import SwiftUI
import Vision
import PhotosUI
import Combine


@MainActor
final class TextRecognitionViewModel: ObservableObject {
    //MARK: - State
    @Published var selectedImage: UIImage?
    @Published var recognizedTexts: [RecognizeText] = []
    @Published var errorMessage: String?
    

    //MARK: - Entry Point
    func handlePhotoItem(_ item: PhotosPickerItem?){
        guard let item else { return }
        
        Task {
            await loadImage(from: item)
            recognizeText()
        }
        
    }
    
    //MARK: - Image Load
    func loadImage(from item: PhotosPickerItem) async {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        selectedImage = image
    }
    
    
    
    //MARK: - Vision logic
    func recognizeText(){
        // 1. Vision은 CGImage를 많이 사용해서 cgImage로 변환
        guard let image = selectedImage,
              let cgImage = image.cgImage else { return }
        
        // 2. 이전 OCR 결과 지우고 시작
        recognizedTexts = []
        
        // 3. VNRecognizeTextRequest 만들기
        // - VNRecognizeTextRequest: Vision에게 이 이미지에서 글자를 찾아줘라고 요청하는 객체
        // - { request, error in ... }: OCR이 끝난 뒤 자동으로 호출되는 "결과 콜백"
        // - [weak self]: 메모리 누수 방지
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let self else { return }
            
            // 에러처리
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            
            // 4. 결과 꺼내기
            // - request.result 는 Any 타입이라서 원하는 타입으로 캐스팅 필요
            // - VNRecognizedTextObservation: 이 영역에 글자가 있을 가능성이 있어요 같은 결과 덩어리
            let observations = request.results as? [VNRecognizedTextObservation] ?? []
            
            // 5. 텍스트 문자열로 변환
            // topCandidates(1): Vision이 인식한 글자 후보 중 상위 1개만 가져옴
            // .first?.string: 그 후보의 실제 문자열
            // .compactMap: nil은 버리고 문자열만 모음
            // .map: 문자열을 모델(RecognizeText)로 포장
            self.recognizedTexts = observations
                .compactMap { $0.topCandidates(1).first?.string }
                .map { RecognizeText(content:  $0 )}
            
        }
        
        //6. 인식 옵션 설정
        // - recognitionLevel
        // .accurate: 정확도 높음, 대신 느릴 수 있음
        // .fast: 더 빠름, 대신 정확도 떨어질 수 있음
        // - usesLanguageCorrection: 맞춤법 보정 같은걸 시도해서 정확도 올림
        // - recognitionLangauges: 영어만 인식하도록
        // 한국어도 하려면 ["ko", "en"]
        
        request.recognitionLevel = VNRequestTextRecognitionLevel.accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["en"]
        
        // 7. 실제 실행
        // VNImageRequestHandler: 이 이미지에 대해 Vision 요청들을 실행하는 실행기
        // perfrom([request]): 요청 실행
        // DispatchQueue.global: 무거운 작업이라 백그라운드에서 진행
        let handler = VNImageRequestHandler(cgImage: cgImage)
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }
}
