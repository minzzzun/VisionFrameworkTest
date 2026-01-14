//
//  RecognizeText.swift
//  VisionTest2
//
//  Created by 김민준 on 1/14/26.
//

import Foundation
import CoreGraphics


struct RecognizeText: Identifiable {
    let id = UUID()
    let content: String
    let boundingBox: CGRect
}
