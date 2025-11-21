# Sleep No Worry

A smart iOS and Apple Watch app that monitors your sleep and wakes you up after a specific duration of actual sleep time.

## Features

- **Intelligent Sleep Detection**: Uses HealthKit to automatically detect when you fall asleep
- **Custom Sleep Duration**: Set your desired sleep time (e.g., 7.5 hours)
- **Automatic Timer Start**: The countdown begins only when sleep is detected
- **Apple Watch Support**: Full companion app for monitoring and controlling from your wrist
- **Smart Notifications**: Get notified when sleep is detected and when it's time to wake up
- **Beautiful UI**: Modern SwiftUI interface with intuitive controls

## How It Works

1. **Select Your Sleep Duration**: Choose how long you want to sleep (4-12 hours)
2. **Start Monitoring**: Tap "Start Sleep Timer" and go to bed
3. **Automatic Detection**: The app monitors your sleep data through HealthKit
4. **Sleep Detected**: When you fall asleep, the countdown timer starts automatically
5. **Wake Up Alarm**: You'll be woken up exactly after your desired sleep duration

## Requirements

- iOS 16.0 or later
- watchOS 9.0 or later
- iPhone with HealthKit support
- Apple Watch (recommended for best sleep detection)
- HealthKit permissions enabled

## Setup Instructions

### 1. Open in Xcode

1. Open Xcode (version 14.0 or later)
2. Select **File > New > Project**
3. Choose **iOS > App** template
4. Name it `SleepNoWorry`
5. Bundle Identifier: `com.yourcompany.SleepNoWorry`
6. Interface: SwiftUI
7. Language: Swift

### 2. Add Watch App Target

1. In Xcode, go to **File > New > Target**
2. Select **watchOS > Watch App**
3. Name it `SleepNoWorryWatch`
4. Bundle Identifier: `com.yourcompany.SleepNoWorry.watchkitapp`

### 3. Configure Capabilities

#### iOS App Target:
1. Select the iOS app target in Xcode
2. Go to **Signing & Capabilities** tab
3. Add the following capabilities:
   - **HealthKit**: Enable HealthKit capability
   - **Background Modes**: Enable "Background processing" and "Remote notifications"
   - **Push Notifications**: Enable push notifications

#### Watch App Target:
1. Select the Watch app target
2. Go to **Signing & Capabilities** tab
3. Add **HealthKit** capability

### 4. Copy Source Files

Copy the files from this repository to your Xcode project:

**iOS App Files** (add to iOS target):
- `SleepNoWorryApp/SleepNoWorryApp.swift`
- `SleepNoWorryApp/ContentView.swift`
- `SleepNoWorryApp/Managers/SleepManager.swift`
- `SleepNoWorryApp/Managers/NotificationManager.swift`
- `SleepNoWorryApp/Info.plist`
- `SleepNoWorryApp/SleepNoWorry.entitlements`

**Watch App Files** (add to Watch target):
- `SleepNoWorryWatch/SleepNoWorryWatchApp.swift`
- `SleepNoWorryWatch/WatchContentView.swift`
- `SleepNoWorryWatch/WatchSleepManager.swift`
- `SleepNoWorryWatch/Info.plist`
- `SleepNoWorryWatch/SleepNoWorryWatch.entitlements`

### 5. Configure Info.plist

The Info.plist files are already configured with the necessary permissions. Make sure the following keys are present:

**iOS App Info.plist:**
- `NSHealthShareUsageDescription`: "We need access to your sleep data to detect when you fall asleep and start the countdown timer."
- `NSHealthUpdateUsageDescription`: "We need to update your health data to track your sleep sessions."

**Watch App Info.plist:**
- `NSHealthShareUsageDescription`: "We need access to your sleep data to detect when you fall asleep."

### 6. Build and Run

1. Select your iPhone as the run destination
2. Click **Run** (⌘R) to build and install the app
3. The Watch app will automatically install on your paired Apple Watch

## Usage Guide

### iPhone App

1. **Launch the app** on your iPhone
2. **Grant HealthKit permissions** when prompted
3. **Select sleep duration** using preset buttons (6h, 7h, 7.5h, 8h, 9h) or the slider
4. **Tap "Start Sleep Timer"** before going to bed
5. **Go to sleep** - the app will detect when you fall asleep
6. **Wake up refreshed** when the alarm sounds after your selected sleep duration

### Apple Watch App

1. **Open the app** on your Apple Watch
2. **Select duration** using the digital crown
3. **Tap "Start"** to begin monitoring
4. **View countdown** in real-time
5. **Feel haptic alerts** when it's time to wake up

## Technical Details

### Sleep Detection

The app uses HealthKit's `HKCategoryTypeIdentifier.sleepAnalysis` to detect sleep:
- Monitors for sleep data every 30-60 seconds
- Detects "asleep" state (not just "in bed")
- Triggers countdown timer when sleep is confirmed

### Notifications

- **Sleep Detected**: Confirms when sleep monitoring has started
- **Wake Up Alarm**: Critical alert to wake you up
- **Background Processing**: Continues monitoring even when app is in background

### Data Privacy

- All sleep data is processed locally on your device
- No data is sent to external servers
- HealthKit permissions required only for sleep detection
- You can revoke permissions anytime in iOS Settings

## Troubleshooting

### Sleep Not Detected

- Ensure you're wearing your Apple Watch while sleeping
- Check that HealthKit permissions are granted
- Make sure Sleep Focus is enabled on your devices
- Sleep tracking must be configured in the Health app

### Notifications Not Working

- Enable notifications for SleepNoWorry in iOS Settings
- Check that Do Not Disturb allows critical alerts
- Verify Background App Refresh is enabled

### Apple Watch Not Syncing

- Ensure both devices are on the same Apple ID
- Check that Bluetooth is enabled
- Restart both iPhone and Apple Watch
- Re-pair the Watch if necessary

## Future Enhancements

- [ ] Smart wake window (wake up within X minutes of target time during light sleep)
- [ ] Sleep quality analysis and statistics
- [ ] Multiple alarm sounds
- [ ] Sleep history tracking
- [ ] Integration with sleep cycles (90-minute intervals)
- [ ] Siri shortcuts support
- [ ] Widgets for quick access

## Contributing

This is an open-source project. Contributions are welcome!

## License

MIT License - feel free to use and modify as needed.

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

---

**Note**: This app requires actual sleep data from HealthKit. For best results:
- Wear your Apple Watch while sleeping
- Enable Sleep tracking in the Health app
- Set up Sleep Focus mode
- Charge your watch before bed (or use theater mode to save battery)

**Sweet dreams and worry-free sleep!** 🌙😴
