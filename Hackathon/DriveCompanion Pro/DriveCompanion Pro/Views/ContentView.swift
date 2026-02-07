//
//  ContentView.swift
//  DriveCompanion Pro
//
//  Main interface for DriveCompanion Pro
//  Integrates camera monitoring, fatigue tracking, and voice interaction
//

import SwiftUI
import AVFoundation
import Combine
import Speech  // ← ADD THIS LINE

class ContentViewModel: ObservableObject {
    // State managers
    @Published var fatigueManager = FatigueScoreManager()
    @Published var speechManager = SpeechManager()
    
    // Camera and detection
    @Published var cameraManager = CameraManager()
    @Published var drowsinessDetector = VisionDrowsinessDetector()
    
    // Session management
    @Published var isMonitoring = false
    @Published var currentSession: DriveSession?
    @Published var showSessionSummary = false
    
    // UI state
    @Published var driverStatus = "Not Monitoring"
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    // Timers
    var checkInTimer: Timer?
    
    // Permissions
    @Published var showPermissionAlert = false
    @Published var permissionMessage = ""
    
    init() {
        setupDelegates()
    }
    
    private func setupDelegates() {
        cameraManager.delegate = drowsinessDetector
        drowsinessDetector.delegate = self
    }
    
    var statusColor: Color {
        switch driverStatus {
        case "✓ Driver Alert":
            return .green
        case "⚠️ Drowsiness Detected":
            return .red
        case "No Face Detected":
            return .orange
        default:
            return .gray
        }
    }
}

// MARK: - Drowsiness Detector Delegate

extension ContentViewModel: DrowsinessDetectorDelegate {
    func didDetectDrowsiness() {
        // Play alert sound
        AudioServicesPlaySystemSound(1005)
        
        // Update UI
        alertMessage = "Drowsiness detected! Please stay alert or take a break."
        showAlert = true
        
        // Update fatigue score
        fatigueManager.recordDrowsinessEvent()
        
        // Speak warning
        speechManager.speak("Alert! Drowsiness detected. Please stay focused or consider taking a break.")
    }
    
    func didUpdateDriverStatus(_ status: String) {
        driverStatus = status
    }
}

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Camera preview
                    CameraPreviewView(cameraManager: viewModel.cameraManager)
                        .frame(height: 300)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(viewModel.statusColor, lineWidth: 4)
                        )
                        .padding()
                    
                    // Status display
                    StatusCardView(
                        status: viewModel.driverStatus,
                        statusColor: viewModel.statusColor
                    )
                    .padding(.horizontal)
                    
                    // Fatigue risk progress
                    FatigueProgressView(
                        score: viewModel.fatigueManager.fatigueScore,
                        level: viewModel.fatigueManager.fatigueLevel
                    )
                    .padding()
                    
                    Spacer()
                    
                    // Control buttons
                    VStack(spacing: 16) {
                        // Start/Stop drive button
                        Button(action: { toggleMonitoring() }) {
                            HStack {
                                Image(systemName: viewModel.isMonitoring ? "stop.circle.fill" : "play.circle.fill")
                                    .font(.title2)
                                Text(viewModel.isMonitoring ? "Stop Drive" : "Start Drive")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.isMonitoring ? Color.red : Color.green)
                            .cornerRadius(12)
                        }
                        
                        // Talk to companion button
                        Button(action: { talkToCompanion() }) {
                            HStack {
                                Image(systemName: viewModel.speechManager.isListening ? "mic.fill" : "mic.circle.fill")
                                    .font(.title2)
                                Text(viewModel.speechManager.isListening ? "Listening..." : "Talk to Companion")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.speechManager.isListening ? Color.orange : Color.blue)
                            .cornerRadius(12)
                        }
                        .disabled(!viewModel.isMonitoring)
                        .opacity(viewModel.isMonitoring ? 1.0 : 0.5)
                    }
                    .padding()
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("DriveCompanion Pro")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Drowsiness Alert", isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.alertMessage)
            }
            .alert("Permissions Required", isPresented: $viewModel.showPermissionAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.permissionMessage)
            }
            .sheet(isPresented: $viewModel.showSessionSummary) {
                if let session = viewModel.currentSession {
                    SessionSummaryView(session: session)
                }
            }
            .onAppear {
                setupManagers()
            }
        }
    }
    
    // MARK: - Setup
    
    private func setupManagers() {
        viewModel.cameraManager.setupCamera()
    }
    
    // MARK: - Monitoring Control
    
    private func toggleMonitoring() {
        if viewModel.isMonitoring {
            stopMonitoring()
        } else {
            startMonitoring()
        }
    }
    
    private func startMonitoring() {
        // Request camera permission
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    // Start session
                    viewModel.currentSession = DriveSession(startTime: Date())
                    viewModel.fatigueManager.reset()
                    
                    // Start camera
                    viewModel.cameraManager.startCapture()
                    
                    // Start periodic check-ins
                    startCheckInTimer()
                    
                    viewModel.isMonitoring = true
                    viewModel.driverStatus = "Monitoring"
                } else {
                    viewModel.permissionMessage = "Camera access is required for drowsiness detection."
                    viewModel.showPermissionAlert = true
                }
            }
        }
    }
    
    private func stopMonitoring() {
        // Stop camera
        viewModel.cameraManager.stopCapture()
        
        // Stop timers
        viewModel.checkInTimer?.invalidate()
        viewModel.checkInTimer = nil
        
        // Update session
        viewModel.currentSession?.endTime = Date()
        viewModel.currentSession?.fatiguePeakScore = viewModel.fatigueManager.fatigueScore
        viewModel.currentSession?.numberOfDrowsinessEvents = viewModel.fatigueManager.drowsinessEvents
        
        viewModel.isMonitoring = false
        viewModel.driverStatus = "Not Monitoring"
        
        // Show summary
        viewModel.showSessionSummary = true
    }
    
    // MARK: - Check-in Timer
    
    private func startCheckInTimer() {
        viewModel.checkInTimer = Timer.scheduledTimer(withTimeInterval: 300.0, repeats: true) { _ in
            performCheckIn()
        }
    }
    
    private func performCheckIn() {
        let message = CompanionAIManager.generateCheckInMessage()
        viewModel.speechManager.speak(message)
    }
    
    // MARK: - Voice Interaction
    private func startListeningToUser() {
        print("👂 Starting to listen to user...")
        
        viewModel.speechManager.startListening { [self] transcription in
            print("📝 Got transcription: \(transcription)")
            handleTranscription(transcription)
        }
    }
    private func talkToCompanion() {
        print("🗣 Talk to Companion button pressed")
        
        if viewModel.speechManager.isListening {
            // Stop listening
            viewModel.speechManager.stopListening()
        } else {
            // Check permissions first
            SFSpeechRecognizer.authorizationStatus()
            let status = SFSpeechRecognizer.authorizationStatus()
            
            if status == .authorized {
                // Already authorized, start listening
                startListeningToUser()
            } else {
                // Request permissions
                viewModel.speechManager.requestPermissions { [self] granted in
                    if granted {
                        startListeningToUser()
                    } else {
                        viewModel.permissionMessage = "Microphone and speech recognition permissions are required for voice interaction."
                        viewModel.showPermissionAlert = true
                    }
                }
            }
        }
    }
    
    private func handleTranscription(_ text: String) {
        print("💬 Handling transcription: \(text)")
        
        guard !text.isEmpty else {
            print("⚠️ Empty transcription")
            viewModel.speechManager.speak("I didn't catch that. Please try again.")
            return
        }
        
        // Generate AI response
        let response = CompanionAIManager.generateReply(text: text)
        print("🤖 AI Response: \(response)")
        
        // Small delay before speaking to ensure audio session is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.viewModel.speechManager.speak(response)
        }
    }
}

// MARK: - Camera Preview Component

struct CameraPreviewView: UIViewRepresentable {
    let cameraManager: CameraManager
    
    class PreviewUIView: UIView {
        override class var layerClass: AnyClass {
            return AVCaptureVideoPreviewLayer.self
        }
        
        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            return layer as! AVCaptureVideoPreviewLayer
        }
    }
    
    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.backgroundColor = .black
        
        // Wait a bit for the camera to be set up
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let previewLayer = self.cameraManager.previewLayer {
                view.videoPreviewLayer.session = previewLayer.session
                view.videoPreviewLayer.videoGravity = .resizeAspectFill
            }
        }
        
        return view
    }
    
    func updateUIView(_ uiView: PreviewUIView, context: Context) {
        if let previewLayer = cameraManager.previewLayer {
            uiView.videoPreviewLayer.session = previewLayer.session
        }
    }
}

// MARK: - Status Card Component

struct StatusCardView: View {
    let status: String
    let statusColor: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Driver Status")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(status)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(statusColor)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Fatigue Progress Component

struct FatigueProgressView: View {
    let score: Int
    let level: String
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Driver Fatigue Risk")
                    .font(.headline)
                Spacer()
                Text("\(score)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(fatigueColor)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.2))
                    
                    // Progress
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [fatigueColor.opacity(0.7), fatigueColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(score) / 100)
                }
            }
            .frame(height: 20)
            
            HStack {
                Text("Level: \(level)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    private var fatigueColor: Color {
        switch score {
        case 0..<20: return .green
        case 20..<50: return .yellow
        case 50..<80: return .orange
        default: return .red
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
