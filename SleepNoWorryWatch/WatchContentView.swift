//
//  WatchContentView.swift
//  SleepNoWorry Watch App
//
//  Main view for Apple Watch showing sleep timer status
//

import SwiftUI
import HealthKit

struct WatchContentView: View {
    @StateObject private var watchSleepManager = WatchSleepManager()
    @State private var selectedHours: Double = 7.5

    let presetDurations: [Double] = [6.0, 7.0, 7.5, 8.0, 9.0]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 15) {
                    // Status Icon
                    Image(systemName: watchSleepManager.isSleeping ? "moon.zzz.fill" : "moon.fill")
                        .font(.system(size: 40))
                        .foregroundColor(watchSleepManager.isSleeping ? .blue : .white)
                        .symbolEffect(.pulse, isActive: watchSleepManager.isSleeping)

                    // Status Message
                    Text(watchSleepManager.statusMessage)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    if !watchSleepManager.isMonitoring {
                        // Duration Picker
                        Picker("Duration", selection: $selectedHours) {
                            ForEach(presetDurations, id: \.self) { duration in
                                Text("\(formatDuration(duration))h").tag(duration)
                            }
                        }
                        .labelsHidden()
                        .frame(height: 80)

                        // Start Button
                        Button(action: {
                            watchSleepManager.startMonitoring(targetSleepDuration: selectedHours)
                        }) {
                            Label("Start", systemImage: "play.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                    } else {
                        // Countdown Display
                        if let remaining = watchSleepManager.remainingTime {
                            VStack(spacing: 5) {
                                Text("Time Left")
                                    .font(.caption2)
                                    .foregroundColor(.gray)

                                Text(formatTimeRemaining(remaining))
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                            }
                        }

                        if let wakeTime = watchSleepManager.targetWakeTime {
                            Text("Wake: \(formatTime(wakeTime))")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }

                        // Stop Button
                        Button(action: {
                            watchSleepManager.stopMonitoring()
                        }) {
                            Label("Stop", systemImage: "stop.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }
                }
                .padding()
            }
            .navigationTitle("Sleep Timer")
        }
    }

    // MARK: - Helper Functions
    private func formatDuration(_ hours: Double) -> String {
        let wholeHours = Int(hours)
        let minutes = Int((hours - Double(wholeHours)) * 60)
        if minutes == 0 {
            return "\(wholeHours)"
        }
        return "\(wholeHours).\(minutes == 30 ? "5" : "0")"
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func formatTimeRemaining(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = Int(seconds) / 60 % 60
        return String(format: "%02d:%02d", hours, minutes)
    }
}

#Preview {
    WatchContentView()
}
