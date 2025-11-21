//
//  NotificationManager.swift
//  SleepNoWorry
//
//  Manages local notifications and alarms
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    // MARK: - Authorization
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Sleep Detected Notification
    func sendSleepDetectedNotification(wakeTime: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Sleep Detected! 🌙"
        content.body = "Your alarm is set for \(formatTime(wakeTime))"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "sleep-detected",
            content: content,
            trigger: nil // Send immediately
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending sleep notification: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Wake Up Alarm Notification
    func sendWakeUpNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Wake Up! ⏰"
        content.body = "Time to wake up! You've completed your sleep cycle."
        content.sound = .defaultCritical // Critical sound for alarm
        content.categoryIdentifier = "WAKE_ALARM"

        let request = UNNotificationRequest(
            identifier: "wake-alarm",
            content: content,
            trigger: nil // Send immediately
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending alarm notification: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Schedule Wake Up Alarm
    func scheduleWakeUpAlarm(at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Wake Up! ⏰"
        content.body = "Time to wake up! You've completed your sleep cycle."
        content.sound = .defaultCritical
        content.categoryIdentifier = "WAKE_ALARM"

        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "wake-alarm-scheduled",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling alarm: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Cancel Notifications
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }

    // MARK: - Helper Functions
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
