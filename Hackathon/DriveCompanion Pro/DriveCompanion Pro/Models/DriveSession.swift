//
//  DriveSession.swift
//  DriveCompanion Pro
//
//  Model representing a single driving session
//  Tracks session metrics including fatigue and drowsiness events
//

import Foundation

struct DriveSession: Identifiable {
    let id = UUID()
    let startTime: Date
    var endTime: Date?
    var duration: TimeInterval {
        guard let endTime = endTime else {
            return Date().timeIntervalSince(startTime)
        }
        return endTime.timeIntervalSince(startTime)
    }
    var fatiguePeakScore: Int = 0
    var numberOfDrowsinessEvents: Int = 0
    
    var durationFormatted: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
