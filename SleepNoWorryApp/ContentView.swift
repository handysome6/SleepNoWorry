//
//  ContentView.swift
//  SleepNoWorry
//
//  Main view for selecting sleep duration and monitoring sleep status
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var sleepManager: SleepManager
    @State private var selectedHours: Double = 7.5
    @State private var isMonitoring: Bool = false

    // Preset sleep durations
    let presetDurations: [Double] = [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0]

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {
                    // Status Section
                    statusSection

                    // Sleep Duration Selector
                    if !isMonitoring {
                        durationSelectorSection
                    }

                    // Countdown Display
                    if isMonitoring {
                        countdownSection
                    }

                    Spacer()

                    // Action Button
                    actionButton
                }
                .padding()
            }
            .navigationTitle("Sleep No Worry")
        }
    }

    // MARK: - Status Section
    private var statusSection: some View {
        VStack(spacing: 10) {
            Image(systemName: sleepManager.isSleeping ? "moon.zzz.fill" : "moon.fill")
                .font(.system(size: 60))
                .foregroundColor(.white)
                .symbolEffect(.pulse, isActive: sleepManager.isSleeping)

            Text(sleepManager.statusMessage)
                .font(.headline)
                .foregroundColor(.white)

            if sleepManager.sleepStartTime != nil {
                Text("Sleep detected: \(formattedTime(sleepManager.sleepStartTime!))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding()
        .background(Color.black.opacity(0.2))
        .cornerRadius(20)
    }

    // MARK: - Duration Selector
    private var durationSelectorSection: some View {
        VStack(spacing: 20) {
            Text("Select Sleep Duration")
                .font(.title2)
                .fontWeight(.semibold)

            // Preset buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(presetDurations, id: \.self) { duration in
                        Button(action: {
                            selectedHours = duration
                        }) {
                            VStack {
                                Text("\(formatDuration(duration))")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                Text("hours")
                                    .font(.caption)
                            }
                            .frame(width: 80, height: 80)
                            .background(selectedHours == duration ? Color.blue : Color.gray.opacity(0.3))
                            .foregroundColor(.white)
                            .cornerRadius(15)
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Custom duration slider
            VStack {
                Text("Custom: \(formatDuration(selectedHours)) hours")
                    .font(.headline)

                Slider(value: $selectedHours, in: 4.0...12.0, step: 0.5)
                    .accentColor(.blue)
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(15)
        }
    }

    // MARK: - Countdown Section
    private var countdownSection: some View {
        VStack(spacing: 20) {
            Text("Time Remaining")
                .font(.title2)
                .fontWeight(.semibold)

            if let remaining = sleepManager.remainingTime {
                Text(formatTimeRemaining(remaining))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
            } else {
                Text("--:--:--")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
            }

            if sleepManager.targetWakeTime != nil {
                Text("Wake time: \(formattedTime(sleepManager.targetWakeTime!))")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding()
        .background(Color.black.opacity(0.2))
        .cornerRadius(20)
    }

    // MARK: - Action Button
    private var actionButton: some View {
        Button(action: {
            if isMonitoring {
                stopMonitoring()
            } else {
                startMonitoring()
            }
        }) {
            Text(isMonitoring ? "Stop Monitoring" : "Start Sleep Timer")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(isMonitoring ? Color.red : Color.blue)
                .cornerRadius(15)
        }
    }

    // MARK: - Actions
    private func startMonitoring() {
        isMonitoring = true
        sleepManager.startMonitoring(targetSleepDuration: selectedHours)
    }

    private func stopMonitoring() {
        isMonitoring = false
        sleepManager.stopMonitoring()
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

    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func formatTimeRemaining(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = Int(seconds) / 60 % 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
}

#Preview {
    ContentView()
        .environmentObject(SleepManager())
}
