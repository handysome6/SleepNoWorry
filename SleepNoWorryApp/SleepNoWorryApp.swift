//
//  SleepNoWorryApp.swift
//  SleepNoWorry
//
//  Main entry point for the SleepNoWorry iOS app
//

import SwiftUI

@main
struct SleepNoWorryApp: App {
    @StateObject private var sleepManager = SleepManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sleepManager)
                .onAppear {
                    // Request notification permissions on app launch
                    NotificationManager.shared.requestAuthorization()
                    // Request HealthKit permissions
                    sleepManager.requestHealthKitPermissions()
                }
        }
    }
}
