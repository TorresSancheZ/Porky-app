// Porky/Features/Movimientos/ReceiptOCR.swift
import UIKit
import Vision

enum ReceiptOCR {
    static func recognizeLines(in image: UIImage) async -> [String] {
        guard let cg = image.cgImage else { return [] }
        return await withCheckedContinuation { continuation in
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["es-ES", "en-US"]
            request.usesLanguageCorrection = true
            let handler = VNImageRequestHandler(cgImage: cg, orientation: cgOrientation(image.imageOrientation))
            DispatchQueue.global(qos: .userInitiated).async {
                try? handler.perform([request])
                let obs = (request.results as? [VNRecognizedTextObservation]) ?? []
                // Vision usa origen abajo-izquierda (y=1 arriba); ordenar arriba→abajo.
                let lines = obs
                    .sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }
                    .compactMap { $0.topCandidates(1).first?.string }
                continuation.resume(returning: lines)
            }
        }
    }

    private static func cgOrientation(_ o: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch o {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
