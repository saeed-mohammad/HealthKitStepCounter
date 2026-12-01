# HealthKit Step Counter (MVVM)

## 📌 Overview
This is a simple **iOS app** that reads and writes step count data using **Apple HealthKit**.  
It started as a basic HealthKit learning project and then evolved into an **MVVM-structured** app with a simple UI.

## 🛠 Features
- Request permission to read and write step count data from HealthKit.
- Display today’s total steps.
- Add manual steps (for testing purposes).
- **MVVM architecture** for clean code separation.

## ⚙ Setup & Requirements
1. **Enable HealthKit in Xcode**
   - Go to **Signing & Capabilities** → **+ Capability** → **HealthKit**.

2. **Add Privacy Usage Descriptions in Info.plist**
   ```xml
   <key>Privacy - Health Share Usage Description</key>
   <string>We use your step count to track your activity.</string>
   <key>Privacy - Health Update Usage Description</key>
   <string>We update your step count for testing purposes.</string>
   ```

3. **Set your signing team**
   - The project ships with the author's development team. Select your own team under **Signing & Capabilities** to build for a device.

## 🧪 Running in the Simulator
- The simulator has no real step data, so "Steps today" starts at 0.
- Tap **Add 5 step** to write test samples; the total updates after each save.
- If Health access is denied, the app shows an alert instead of failing silently.

## 🗂 Structure
- `Model/HealthKitManager.swift` – HealthKit authorization, query and save, returning `Result` values.
- `ViewModel/HealthViewModel.swift` – exposes `stepsToday` and `onError` callbacks to the UI.
- `View/ViewController.swift` – displays the step count, adds steps, refreshes when the app becomes active.
