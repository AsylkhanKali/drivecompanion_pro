//
//  SessionSummaryView.swift
//  DriveCompanion Pro
//
//  Displays summary of completed driving session
//  Shows key metrics and safety statistics
//

import SwiftUI

struct SessionSummaryView: View {
    let session: DriveSession
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        
                        Text("Drive Session Complete")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    .padding(.top, 40)
                    
                    // Session metrics
                    VStack(spacing: 20) {
                        MetricCard(
                            icon: "clock.fill",
                            title: "Duration",
                            value: session.durationFormatted,
                            color: .blue
                        )
                        
                        MetricCard(
                            icon: "exclamationmark.triangle.fill",
                            title: "Drowsiness Events",
                            value: "\(session.numberOfDrowsinessEvents)",
                            color: session.numberOfDrowsinessEvents > 5 ? .red : .orange
                        )
                        
                        MetricCard(
                            icon: "gauge.high",
                            title: "Peak Fatigue Score",
                            value: "\(session.fatiguePeakScore)",
                            color: fatigueColor(for: session.fatiguePeakScore)
                        )
                        
                        // Safety assessment
                        SafetyAssessmentView(session: session)
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Dismiss button
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Close")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Helper Functions
    
    private func fatigueColor(for score: Int) -> Color {
        switch score {
        case 0..<20: return .green
        case 20..<50: return .yellow
        case 50..<80: return .orange
        default: return .red
        }
    }
}

// MARK: - Metric Card Component

struct MetricCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Safety Assessment Component

struct SafetyAssessmentView: View {
    let session: DriveSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "shield.fill")
                    .foregroundColor(assessmentColor)
                Text("Safety Assessment")
                    .font(.headline)
            }
            
            Text(assessmentMessage)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(assessmentColor.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var assessmentColor: Color {
        if session.numberOfDrowsinessEvents == 0 && session.fatiguePeakScore < 20 {
            return .green
        } else if session.numberOfDrowsinessEvents < 3 && session.fatiguePeakScore < 50 {
            return .yellow
        } else {
            return .orange
        }
    }
    
    private var assessmentMessage: String {
        if session.numberOfDrowsinessEvents == 0 && session.fatiguePeakScore < 20 {
            return "Excellent! You maintained good alertness throughout your drive."
        } else if session.numberOfDrowsinessEvents < 3 && session.fatiguePeakScore < 50 {
            return "Good drive. A few moments of fatigue detected. Consider more breaks on longer trips."
        } else {
            return "Multiple drowsiness events detected. Please ensure adequate rest before your next drive."
        }
    }
}

// MARK: - Preview

#Preview {
    SessionSummaryView(session: DriveSession(
        startTime: Date().addingTimeInterval(-1200),
        endTime: Date(),
        fatiguePeakScore: 35,
        numberOfDrowsinessEvents: 2
    ))
}
