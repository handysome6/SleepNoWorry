# Xcode Project Setup Guide

This guide will help you set up the Sleep No Worry project in Xcode from the source files in this repository.

## Quick Start

Since this repository contains the source code but not the Xcode project file (`.xcodeproj`), you'll need to create the Xcode project structure first.

## Method 1: Create Project Manually (Recommended)

### Step 1: Create New iOS App Project

1. Open **Xcode**
2. Select **File > New > Project** (⌘⇧N)
3. Choose **iOS** tab, then **App** template
4. Click **Next**
5. Configure your project:
   - **Product Name**: `SleepNoWorry`
   - **Team**: Select your development team
   - **Organization Identifier**: `com.yourcompany` (or your identifier)
   - **Bundle Identifier**: Will be `com.yourcompany.SleepNoWorry`
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: None
   - **Include Tests**: Optional
6. Click **Next** and choose where to save the project
7. Click **Create**

### Step 2: Add Watch App Target

1. With your project open, select **File > New > Target** (⌘N on targets)
2. Choose **watchOS** tab, then **Watch App for iOS App** template
3. Click **Next**
4. Configure:
   - **Product Name**: `SleepNoWorryWatch`
   - **Bundle Identifier**: Should be `com.yourcompany.SleepNoWorry.watchkitapp`
   - **Include Notification Scene**: No
5. Click **Finish**
6. When prompted to activate scheme, click **Activate**

### Step 3: Add HealthKit Capability

#### For iOS App:
1. Select your project in the navigator
2. Select the **SleepNoWorry** target (iOS)
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **HealthKit**
6. Add **Background Modes**:
   - Check "Background fetch"
   - Check "Remote notifications"

#### For Watch App:
1. Select the **SleepNoWorryWatch** target (watchOS)
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability**
4. Add **HealthKit**

### Step 4: Copy Source Files

Now copy the source files from this repository:

#### iOS App Files:

1. Delete the default `ContentView.swift` created by Xcode
2. Delete the default `SleepNoWorryApp.swift` if it exists
3. Copy these files into your project:

**Main App Files:**
```
SleepNoWorryApp/
├── SleepNoWorryApp.swift
├── ContentView.swift
├── Managers/
│   ├── SleepManager.swift
│   └── NotificationManager.swift
└── Info.plist
```

**To add files in Xcode:**
- Right-click on the SleepNoWorry group
- Select **Add Files to "SleepNoWorry"...**
- Navigate to the repository folder
- Select files
- Make sure **Copy items if needed** is checked
- Target membership: Select **SleepNoWorry** (iOS)

#### Watch App Files:

1. Delete default files in Watch target
2. Copy these files:

**Watch App Files:**
```
SleepNoWorryWatch/
├── SleepNoWorryWatchApp.swift
├── WatchContentView.swift
├── WatchSleepManager.swift
└── Info.plist
```

**To add files in Xcode:**
- Right-click on the SleepNoWorryWatch group
- Select **Add Files to "SleepNoWorryWatch"...**
- Navigate to the repository folder
- Select files
- Make sure **Copy items if needed** is checked
- Target membership: Select **SleepNoWorryWatch** (watchOS)

### Step 5: Configure Info.plist

#### iOS App Info.plist:

1. Open `Info.plist` in the iOS target
2. Add these keys (if not already present):

```xml
<key>NSHealthShareUsageDescription</key>
<string>We need access to your sleep data to detect when you fall asleep and start the countdown timer.</string>

<key>NSHealthUpdateUsageDescription</key>
<string>We need to update your health data to track your sleep sessions.</string>

<key>UIBackgroundModes</key>
<array>
    <string>processing</string>
    <string>remote-notification</string>
</array>
```

Or use the Info.plist editor in Xcode:
- Add row: **Privacy - Health Share Usage Description**
  - Value: "We need access to your sleep data to detect when you fall asleep and start the countdown timer."
- Add row: **Privacy - Health Update Usage Description**
  - Value: "We need to update your health data to track your sleep sessions."

#### Watch App Info.plist:

1. Open `Info.plist` in the Watch target
2. Add:

```xml
<key>NSHealthShareUsageDescription</key>
<string>We need access to your sleep data to detect when you fall asleep.</string>
```

### Step 6: Add Entitlements (Optional but Recommended)

The repository includes entitlement files:

1. Copy `SleepNoWorry.entitlements` to your iOS target folder
2. Copy `SleepNoWorryWatch.entitlements` to your Watch target folder
3. In Xcode project settings, under **Signing & Capabilities**, set the entitlements file path

### Step 7: Build Settings

Ensure these build settings are configured:

#### iOS Target:
- **Deployment Target**: iOS 16.0 or later
- **Supported Destinations**: iPhone

#### Watch Target:
- **Deployment Target**: watchOS 9.0 or later
- **Watch SDK**: watchOS

### Step 8: Build and Run

1. Select your **iPhone** as the run destination (not simulator for full HealthKit)
2. Press **⌘R** to build and run
3. The app will install on your iPhone
4. The Watch app will automatically sync to your paired Apple Watch

## Method 2: Use Swift Package Manager (Alternative)

If you prefer using Swift Package Manager, you can create a `Package.swift`:

```swift
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SleepNoWorry",
    platforms: [
        .iOS(.v16),
        .watchOS(.v9)
    ],
    products: [
        .library(
            name: "SleepNoWorry",
            targets: ["SleepNoWorry"]),
    ],
    targets: [
        .target(
            name: "SleepNoWorry",
            dependencies: []),
    ]
)
```

However, for iOS apps with Watch companions, the traditional Xcode project is recommended.

## Troubleshooting

### Build Errors

**Error: "No such module 'HealthKit'"**
- Solution: Make sure HealthKit capability is added to your target

**Error: "Missing Info.plist values"**
- Solution: Ensure NSHealthShareUsageDescription and NSHealthUpdateUsageDescription are in Info.plist

**Error: "Code signing failed"**
- Solution: Select your development team in Signing & Capabilities

### Watch App Not Installing

- Make sure your Apple Watch is paired and unlocked
- Check that the Watch app bundle identifier is correct (should be iOS bundle ID + `.watchkitapp`)
- Try cleaning build folder: **Product > Clean Build Folder** (⇧⌘K)

### HealthKit Not Working

- HealthKit only works on real devices, not simulator
- Ensure you've granted permissions in Settings > Health > Apps > SleepNoWorry

## File Structure

After setup, your Xcode project should look like:

```
SleepNoWorry/
├── SleepNoWorry.xcodeproj
├── SleepNoWorry/                   (iOS App)
│   ├── SleepNoWorryApp.swift
│   ├── ContentView.swift
│   ├── Managers/
│   │   ├── SleepManager.swift
│   │   └── NotificationManager.swift
│   ├── Info.plist
│   ├── SleepNoWorry.entitlements
│   └── Assets.xcassets/
├── SleepNoWorryWatch/              (Watch App)
│   ├── SleepNoWorryWatchApp.swift
│   ├── WatchContentView.swift
│   ├── WatchSleepManager.swift
│   ├── Info.plist
│   ├── SleepNoWorryWatch.entitlements
│   └── Assets.xcassets/
└── README.md
```

## Next Steps

1. **Test on Device**: Run the app on your iPhone (HealthKit requires real device)
2. **Configure Sleep Tracking**: Set up Sleep schedule in Health app
3. **Enable Sleep Focus**: Configure Focus modes for better sleep detection
4. **Wear Apple Watch**: For best results, wear your watch while sleeping

## Need Help?

- Check the main [README.md](README.md) for usage instructions
- Review Apple's [HealthKit Documentation](https://developer.apple.com/documentation/healthkit)
- Check [WatchKit Documentation](https://developer.apple.com/documentation/watchkit)

---

**Happy Building!** 🚀
