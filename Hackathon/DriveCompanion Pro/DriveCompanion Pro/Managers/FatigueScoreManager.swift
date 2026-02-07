//
//  FatigueScoreManager.swift
//  DriveCompanion Pro
//
//  Manages driver fatigue risk score calculation
//  Score ranges from 0-100 based on drowsiness events
//

import Foundation
import Combine

class FatigueScoreManager: ObservableObject {
    // Published properties for UI updates
    @Published var fatigueScore: Int = 0
    @Published var drowsinessEvents: Int = 0
    
    private var decreaseTimer: Timer?
    
    init() {
        startDecreaseTimer()
    }
    
    // MARK: - Score Management
    
    /// Increases fatigue score when drowsiness is detected
    func recordDrowsinessEvent() {
        fatigueScore = min(100, fatigueScore + 5)
        drowsinessEvents += 1
    }
    
    /// Starts timer to gradually decrease score every 30 seconds
    private func startDecreaseTimer() {
        decreaseTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.decreaseScore()
        }
    }
    
    /// Decreases fatigue score by 1 point
    private func decreaseScore() {
        if fatigueScore > 0 {
            fatigueScore -= 1
        }
    }
    
    /// Resets all scores for new session
    func reset() {
        fatigueScore = 0
        drowsinessEvents = 0
    }
    
    /// Returns fatigue level description
    var fatigueLevel: String {
        switch fatigueScore {
        case 0..<20:
            return "Low"
        case 20..<50:
            return "Moderate"
        case 50..<80:
            return "High"
        default:
            return "Critical"
        }
    }
    
    deinit {
        decreaseTimer?.invalidate()
    }
}
