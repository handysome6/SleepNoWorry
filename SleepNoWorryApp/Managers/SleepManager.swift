//
//  SleepManager.swift
//  SleepNoWorry
//
//  Manages sleep detection and countdown timer
//

import Foundation
import HealthKit
import Combine

class SleepManager: ObservableObject {
    // MARK: - Published Properties
    @Published var isSleeping: Bool = false
    @Published var sleepStartTime: Date?
    @Published var targetWakeTime: Date?
    @Published var remainingTime: TimeInterval?
    @Published var statusMessage: String = "Ready to monitor your sleep"

    // MARK: - Private Properties
    private let healthStore = HKHealthStore()
    private var sleepQuery: HKObserverQuery?
    private var timer: Timer?
    private var targetSleepDuration: TimeInterval = 0
    private var alarmTimer: Timer?

    // MARK: - HealthKit Setup
    func requestHealthKitPermissions() {
        guard HKHealthStore.isHealthDataAvailable() else {
            statusMessage = "HealthKit not available"
            return
        }

        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        healthStore.requestAuthorization(toShare: nil, read: [sleepType]) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.statusMessage = "Ready to monitor your sleep"
                } else {
                    self.statusMessage = "Please enable HealthKit access in Settings"
                }
            }
        }
    }

    // MARK: - Monitoring Control
    func startMonitoring(targetSleepDuration hours: Double) {
        targetSleepDuration = hours * 3600 // Convert hours to seconds
        statusMessage = "Monitoring for sleep... Go to bed when ready"

        // Start monitoring sleep data
        startSleepDetection()

        // Start timer to update UI
        startUIUpdateTimer()
    }

    func stopMonitoring() {
        // Stop sleep detection
        if let query = sleepQuery {
            healthStore.stop(query)
            sleepQuery = nil
        }

        // Stop timers
        timer?.invalidate()
        timer = nil
        alarmTimer?.invalidate()
        alarmTimer = nil

        // Reset state
        isSleeping = false
        sleepStartTime = nil
        targetWakeTime = nil
        remainingTime = nil
        statusMessage = "Monitoring stopped"
    }

    // MARK: - Sleep Detection
    private func startSleepDetection() {
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        // Query for sleep data
        sleepQuery = HKObserverQuery(sampleType: sleepType, predicate: nil) { [weak self] query, completionHandler, error in
            self?.checkForSleepStart()
            completionHandler()
        }

        if let query = sleepQuery {
            healthStore.execute(query)
        }

        // Also check immediately and periodically
        checkForSleepStart()
    }

    private func checkForSleepStart() {
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        // Look for sleep data in the last 5 minutes
        let now = Date()
        let fiveMinutesAgo = now.addingTimeInterval(-300)
        let predicate = HKQuery.predicateForSamples(withStart: fiveMinutesAgo, end: now, options: .strictStartDate)

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] query, samples, error in
            guard let self = self,
                  let samples = samples,
                  let sample = samples.first as? HKCategorySample else {
                return
            }

            // Check if it's "asleep" state (not in bed)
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
            self.statusMessage = "Sleep detected! Timer started"

            // Schedule alarm
            self.scheduleAlarm()

            // Send notification
            NotificationManager.shared.sendSleepDetectedNotification(wakeTime: self.targetWakeTime!)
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
            // Alarm time reached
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
            self.statusMessage = "Wake up! Time to rise"
            NotificationManager.shared.sendWakeUpNotification()

            // Play alarm sound (handled by notification)
            // In a real app, you might want to play a custom sound here

            // Stop monitoring after alarm
            self.stopMonitoring()
        }
    }
}
