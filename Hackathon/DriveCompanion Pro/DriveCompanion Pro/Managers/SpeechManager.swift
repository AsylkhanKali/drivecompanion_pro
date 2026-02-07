//
//  SpeechManager.swift
//  DriveCompanion Pro
//
//  Manages speech recognition and text-to-speech functionality
//  Handles voice interaction with AI companion
//

import Speech
import AVFoundation
import Combine

class SpeechManager: NSObject, ObservableObject {
    // Published properties
    @Published var isListening = false
    @Published var transcribedText = ""
    
    // Speech recognition
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    // Text-to-speech
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    // Completion handler
    private var transcriptionCompletion: ((String) -> Void)?
    
    // Timer for auto-stop
    private var listeningTimer: Timer?
    
    override init() {
        super.init()
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        speechSynthesizer.delegate = self
    }
    
    // MARK: - Permissions
    
    /// Requests speech recognition and microphone permissions
    func requestPermissions(completion: @escaping (Bool) -> Void) {
        // Request speech recognition
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized:
                    print("✅ Speech recognition authorized")
                    completion(true)
                case .denied:
                    print("❌ Speech recognition denied")
                    completion(false)
                case .restricted:
                    print("❌ Speech recognition restricted")
                    completion(false)
                case .notDetermined:
                    print("⚠️ Speech recognition not determined")
                    completion(false)
                @unknown default:
                    completion(false)
                }
            }
        }
    }
    
    // MARK: - Speech Recognition
    
    /// Starts listening and transcribing speech
    func startListening(completion: @escaping (String) -> Void) {
        print("🎤 Starting to listen...")
        
        // Store completion handler
        transcriptionCompletion = completion
        
        // Cancel any ongoing recognition
        if audioEngine.isRunning {
            stopListening()
            return
        }
        
        // Reset transcribed text
        transcribedText = ""
        
        // Configure audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("❌ Audio session error: \(error)")
            return
        }
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            print("❌ Unable to create recognition request")
            return
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        // Check if speech recognizer is available
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            print("❌ Speech recognizer not available")
            return
        }
        
        // Get audio input node
        let inputNode = audioEngine.inputNode
        
        // Start recognition task
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            var isFinal = false
            
            if let result = result {
                let transcription = result.bestTranscription.formattedString
                DispatchQueue.main.async {
                    self.transcribedText = transcription
                    print("📝 Transcription: \(transcription)")
                }
                isFinal = result.isFinal
            }
            
            if error != nil {
                print("❌ Recognition error: \(error?.localizedDescription ?? "Unknown")")
                self.stopListening()
            }
            
            if isFinal {
                print("✅ Recognition complete")
                let finalText = self.transcribedText
                self.stopListening()
                
                // Call completion handler with final text
                DispatchQueue.main.async {
                    self.transcriptionCompletion?(finalText)
                }
            }
        }
        
        // Configure microphone input
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }
        
        // Start audio engine
        audioEngine.prepare()
        do {
            try audioEngine.start()
            DispatchQueue.main.async {
                self.isListening = true
                print("✅ Audio engine started")
            }
            
            // Auto-stop after 10 seconds
            startListeningTimer()
            
        } catch {
            print("❌ Audio engine error: \(error)")
        }
    }
    
    /// Stops speech recognition
    func stopListening() {
        print("⏹ Stopping listening...")
        
        // Stop timer
        listeningTimer?.invalidate()
        listeningTimer = nil
        
        // Stop audio engine
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        // End recognition
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        recognitionRequest = nil
        recognitionTask = nil
        
        // Reset audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("❌ Error deactivating audio session: \(error)")
        }
        
        DispatchQueue.main.async {
            self.isListening = false
        }
    }
    
    /// Auto-stop listening after timeout
    private func startListeningTimer() {
        listeningTimer?.invalidate()
        listeningTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            print("⏰ Listening timeout - auto stopping")
            let finalText = self.transcribedText
            self.stopListening()
            
            // Call completion with whatever we got
            DispatchQueue.main.async {
                self.transcriptionCompletion?(finalText)
            }
        }
    }
    
    // MARK: - Text-to-Speech
    
    /// Speaks text using AVSpeechSynthesizer
    func speak(_ text: String) {
        print("🔊 Speaking: \(text)")
        
        // Stop any current speech
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5 // Slightly slower for clarity
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        // Configure audio session for playback
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers, .mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("❌ Audio session error: \(error)")
        }
        
        speechSynthesizer.speak(utterance)
    }
    
    /// Stops current speech
    func stopSpeaking() {
        speechSynthesizer.stopSpeaking(at: .immediate)
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension SpeechManager: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        print("✅ Finished speaking")
        
        // Reset audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("❌ Error deactivating audio session: \(error)")
        }
    }
}
