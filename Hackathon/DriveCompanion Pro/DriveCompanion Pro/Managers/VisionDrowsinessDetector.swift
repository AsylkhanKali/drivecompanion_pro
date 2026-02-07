//
//  VisionDrowsinessDetector.swift
//  DriveCompanion Pro
//
//  Uses Vision framework to detect face and eye landmarks
//  Monitors eye closure duration to detect drowsiness
//

import Vision
import AVFoundation
import UIKit
import Combine

protocol DrowsinessDetectorDelegate: AnyObject {
    func didDetectDrowsiness()
    func didUpdateDriverStatus(_ status: String)
}

class VisionDrowsinessDetector: NSObject, ObservableObject {
    weak var delegate: DrowsinessDetectorDelegate?
    
    // Eye closure tracking
    private var eyesClosedStartTime: Date?
    private let drowsinessThreshold: TimeInterval = 2.0 // 2 seconds
    private var lastDrowsinessAlert = Date.distantPast
    private let drowsinessAlertCooldown: TimeInterval = 5.0
    
    // Vision request
    private lazy var faceDetectionRequest: VNDetectFaceLandmarksRequest = {
        let request = VNDetectFaceLandmarksRequest { [weak self] request, error in
            self?.handleFaceDetection(request: request, error: error)
        }
        return request
    }()
    
    // MARK: - Detection
    
    /// Processes video frame for face and eye detection
    func detectFace(in sampleBuffer: CMSampleBuffer) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let imageRequestHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .leftMirrored, options: [:])
        
        do {
            try imageRequestHandler.perform([faceDetectionRequest])
        } catch {
            print("❌ Vision request error: \(error)")
        }
    }
    
    // MARK: - Face Detection Handler
    
    private func handleFaceDetection(request: VNRequest, error: Error?) {
        guard let results = request.results as? [VNFaceObservation], !results.isEmpty else {
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.didUpdateDriverStatus("No Face Detected")
            }
            resetEyeClosureTracking()
            return
        }
        
        // Process first detected face
        guard let face = results.first,
              let landmarks = face.landmarks else {
            return
        }
        
        // Check for eye landmarks
        guard let leftEye = landmarks.leftEye,
              let rightEye = landmarks.rightEye else {
            return
        }
        
        // Estimate eye closure based on eye aspect ratio
        let areEyesClosed = checkEyesClosed(leftEye: leftEye, rightEye: rightEye)
        
        if areEyesClosed {
            handleEyesClosed()
        } else {
            handleEyesOpen()
        }
    }
    
    // MARK: - Eye Closure Analysis
    
    /// Estimates if eyes are closed based on landmark positions
    private func checkEyesClosed(leftEye: VNFaceLandmarkRegion2D, rightEye: VNFaceLandmarkRegion2D) -> Bool {
        // Calculate eye aspect ratio (simplified detection)
        // In a production app, you'd use more sophisticated algorithms
        let leftEyeHeight = calculateEyeHeight(leftEye)
        let rightEyeHeight = calculateEyeHeight(rightEye)
        
        // Eyes are considered closed if height is below threshold
        let closureThreshold: CGFloat = 0.15
        return leftEyeHeight < closureThreshold && rightEyeHeight < closureThreshold
    }
    
    /// Calculates vertical eye opening ratio
    private func calculateEyeHeight(_ eye: VNFaceLandmarkRegion2D) -> CGFloat {
        let points = eye.normalizedPoints
        guard points.count >= 6 else { return 1.0 }
        
        // Calculate vertical distance between top and bottom eye points
        let topPoint = points[1]
        let bottomPoint = points[4]
        
        return abs(topPoint.y - bottomPoint.y)
    }
    
    // MARK: - Eye State Handlers
    
    private func handleEyesClosed() {
        if eyesClosedStartTime == nil {
            eyesClosedStartTime = Date()
        }
        
        if let startTime = eyesClosedStartTime {
            let closedDuration = Date().timeIntervalSince(startTime)
            
            if closedDuration >= drowsinessThreshold {
                // Check cooldown period to avoid excessive alerts
                let timeSinceLastAlert = Date().timeIntervalSince(lastDrowsinessAlert)
                
                if timeSinceLastAlert >= drowsinessAlertCooldown {
                    DispatchQueue.main.async { [weak self] in
                        self?.delegate?.didDetectDrowsiness()
                        self?.delegate?.didUpdateDriverStatus("⚠️ Drowsiness Detected")
                    }
                    lastDrowsinessAlert = Date()
                }
            }
        }
    }
    
    private func handleEyesOpen() {
        resetEyeClosureTracking()
        DispatchQueue.main.async { [weak self] in
            self?.delegate?.didUpdateDriverStatus("✓ Driver Alert")
        }
    }
    
    private func resetEyeClosureTracking() {
        eyesClosedStartTime = nil
    }
}

// MARK: - Camera Manager Delegate

extension VisionDrowsinessDetector: CameraManagerDelegate {
    func didCaptureFrame(_ sampleBuffer: CMSampleBuffer) {
        detectFace(in: sampleBuffer)
    }
}
