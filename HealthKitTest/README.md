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
