//
//  CameraManager.swift
//  DriveCompanion Pro
//
//  Manages AVFoundation camera capture session
//  Provides video frames for Vision-based face detection
//

import AVFoundation
import UIKit
import Combine

protocol CameraManagerDelegate: AnyObject {
    func didCaptureFrame(_ sampleBuffer: CMSampleBuffer)
}

class CameraManager: NSObject, ObservableObject {
    weak var delegate: CameraManagerDelegate?
    
    // Camera capture components
    private let captureSession = AVCaptureSession()
    private let videoDataOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "com.drivecompanion.camera")
    
    @Published var previewLayer: AVCaptureVideoPreviewLayer?
    
    // MARK: - Setup
    
    override init() {
        super.init()
        // Create preview layer immediately
        DispatchQueue.main.async {
            self.previewLayer = AVCaptureVideoPreviewLayer(session: self.captureSession)
            self.previewLayer?.videoGravity = .resizeAspectFill
        }
    }
    
    /// Configures camera capture session for front camera
    func setupCamera() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            self.captureSession.beginConfiguration()
            self.captureSession.sessionPreset = .high
            
            // Configure front camera input
            guard let frontCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
                  let input = try? AVCaptureDeviceInput(device: frontCamera) else {
                print("❌ Failed to access front camera")
                self.captureSession.commitConfiguration()
                return
            }
            
            if self.captureSession.canAddInput(input) {
                self.captureSession.addInput(input)
            }
            
            // Configure video output
            self.videoDataOutput.setSampleBufferDelegate(self, queue: self.sessionQueue)
            self.videoDataOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
            
            if self.captureSession.canAddOutput(self.videoDataOutput) {
                self.captureSession.addOutput(self.videoDataOutput)
            }
            
            // Set video orientation
            if let connection = self.videoDataOutput.connection(with: .video) {
                if connection.isVideoOrientationSupported {
                    connection.videoOrientation = .portrait
                }
            }
            
            self.captureSession.commitConfiguration()
            
            print("✅ Camera setup completed")
        }
    }
    
    // MARK: - Session Control
    
    /// Starts camera capture
    func startCapture() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if !self.captureSession.isRunning {
                self.captureSession.startRunning()
                print("✅ Camera capture started")
            }
        }
    }
    
    /// Stops camera capture
    func stopCapture() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
                print("⏹ Camera capture stopped")
            }
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        delegate?.didCaptureFrame(sampleBuffer)
    }
}
