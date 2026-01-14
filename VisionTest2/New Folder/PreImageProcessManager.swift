//
//  PreImageProcessManager.swift
//  VisionTest2
//
//  Created by 김민준 on 1/14/26.
//

import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

final class PreImageProcessManager {

    static let shared = PreImageProcessManager()
    private init() {}

    private let context = CIContext()

    /// OCR용 전처리:
    /// 1) 흑백(채도 0)
    /// 2) 대비 증가
    /// 3) 밝기 약간 조정
    /// 4) 샤픈(글자 선명)
    /// 5) (옵션) 노이즈 감소
    func processForOCR(image: UIImage) -> CGImage? {
        guard let ciImage = CIImage(image: image) else { return nil }

        // 1) 흑백 + 대비/밝기
        let colorControls = CIFilter.colorControls()
        colorControls.inputImage = ciImage
        colorControls.saturation = 0.0     // 흑백
        colorControls.contrast = 1.3       // 대비 올리기 (1.0이 기본)
        colorControls.brightness = 0.05    // 너무 어두우면 살짝 올리기

        guard let step1 = colorControls.outputImage else { return nil }

        // 2) 샤픈 (글자 경계선 선명)
        let sharpen = CIFilter.sharpenLuminance()
        sharpen.inputImage = step1
        sharpen.sharpness = 0.6            // 0~2 정도, 과하면 글자 깨져 보일 수 있음

        guard let step2 = sharpen.outputImage else { return nil }

        // 3) (옵션) 노이즈 감소 - 필요 없으면 이 블록 통째로 제거해도 됨
        let noiseReduction = CIFilter.noiseReduction()
        noiseReduction.inputImage = step2
        noiseReduction.noiseLevel = 0.02   // 0~0.1 정도
        noiseReduction.sharpness = 0.4

        let finalImage = noiseReduction.outputImage ?? step2

        // CIImage -> CGImage
        let extent = finalImage.extent
        return context.createCGImage(finalImage, from: extent)
    }
    
    
    func processForOCRUIImage(image: UIImage) -> UIImage? {
        guard let cg = processForOCR(image: image) else { return nil }
        return UIImage(cgImage: cg)
    }
}

