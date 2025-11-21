//
//  WatchSleepManager.swift
//  SleepNoWorry Watch App
//
//  Manages sleep detection and countdown on Apple Watch
//

import Foundation
import HealthKit
import WatchKit

class WatchSleepManager: ObservableObject {
    // MARK: - Published Properties
    @Published var isSleeping: Bool = false
    @Published var isMonitoring: Bool = false
    @Published var sleepStartTime: Date?
    @Published var targetWakeTime: Date?
    @Published var remainingTime: TimeInterval?
    @Published var statusMessage: String = "Ready"

    // MARK: - Private Properties
    private let healthStore = HKHealthStore()
    private var timer: Timer?
    private var targetSleepDuration: TimeInterval = 0
    private var alarmTimer: Timer?
    private var sleepCheckTimer: Timer?

    // MARK: - Monitoring Control
    func startMonitoring(targetSleepDuration hours: Double) {
        isMonitoring = true
        self.targetSleepDuration = hours * 3600
        statusMessage = "Waiting for sleep..."

        // Request HealthKit permissions
        requestHealthKitPermissions()

        // Start checking for sleep
        startSleepDetection()

        // Start UI update timer
        startUIUpdateTimer()

        // Keep watch awake for sleep monitoring
        WKExtension.shared().isFrontmostTimeoutExtended = true
    }

    func stopMonitoring() {
        isMonitoring = false
        isSleeping = false
        sleepStartTime = nil
        targetWakeTime = nil
        remainingTime = nil
        statusMessage = "Stopped"

        // Stop all timers
        timer?.invalidate()
        timer = nil
        alarmTimer?.invalidate()
        alarmTimer = nil
        sleepCheckTimer?.invalidate()
        sleepCheckTimer = nil

        // Restore normal watch behavior
        WKExtension.shared().isFrontmostTimeoutExtended = false
    }

    // MARK: - HealthKit Setup
    private func requestHealthKitPermissions() {
        guard HKHealthStore.isHealthDataAvailable() else {
            statusMessage = "HealthKit unavailable"
            return
        }

        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        healthStore.requestAuthorization(toShare: nil, read: [sleepType]) { success, error in
            DispatchQueue.main.async {
                if !success {
                    self.statusMessage = "Enable HealthKit"
                }
            }
        }
    }

    // MARK: - Sleep Detection
    private func startSleepDetection() {
        // Check for sleep every 30 seconds
        sleepCheckTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.checkForSleepStart()
        }

        // Check immediately
        checkForSleepStart()
    }

    private func checkForSleepStart() {
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        // Look for sleep data in the last 2 minutes
        let now = Date()
        let twoMinutesAgo = now.addingTimeInterval(-120)
        let predicate = HKQuery.predicateForSamples(withStart: twoMinutesAgo, end: now, options: .strictStartDate)

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] query, samples, error in
            guard let self = self,
                  let samples = samples,
                  let sample = samples.first as? HKCategorySample else {
                return
            }

            if sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue {
                self.handleSleepDetected(startTime: sample.startDate)
            }
        }

        healthStore.execute(query)
    }

    private func handleSleepDetected(startTime: Date) {
        DispatchQueue.main.async {
            guard !self.isSleeping else { return }

            self.isSleeping = true
            self.sleepStartTime = startTime
            self.targetWakeTime = startTime.addingTimeInterval(self.targetSleepDuration)
            self.statusMessage = "Sleep detected!"

            // Vibrate to confirm
            WKInterfaceDevice.current().play(.success)

            // Schedule alarm
            self.scheduleAlarm()
        }
    }

    // MARK: - Timer Management
    private func startUIUpdateTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateRemainingTime()
        }
    }

    private func updateRemainingTime() {
        guard let targetWakeTime = targetWakeTime else {
            remainingTime = nil
            return
        }

        let remaining = targetWakeTime.timeIntervalSince(Date())

        if remaining <= 0 {
            triggerAlarm()
        } else {
            remainingTime = remaining
        }
    }

    private func scheduleAlarm() {
        guard let targetWakeTime = targetWakeTime else { return }

        let timeUntilAlarm = targetWakeTime.timeIntervalSince(Date())

        alarmTimer = Timer.scheduledTimer(withTimeInterval: timeUntilAlarm, repeats: false) { [weak self] _ in
            self?.triggerAlarm()
        }
    }

    private func triggerAlarm() {
        DispatchQueue.main.async {
            self.statusMessage = "Wake up!"

            // Vibrate strongly
            WKInterfaceDevice.current().play(.notification)

            // Schedule repeating haptic feedback
            for i in 0..<10 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i)) {
                    WKInterfaceDevice.current().play(.notification)
                }
            }

            // Stop monitoring
            self.stopMonitoring()
        }
    }
}
