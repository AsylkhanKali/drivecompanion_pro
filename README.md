# DriveCompanion Pro

An intelligent iOS driving companion app that monitors driver drowsiness, provides voice interaction, and tracks driving session analytics to enhance road safety.

## 📱 Overview

DriveCompanion Pro uses advanced computer vision and AI to help keep drivers alert and safe on the road. The app monitors the driver's face in real-time, detects drowsiness events, manages a fatigue risk score, and provides an interactive voice companion for support during drives.

## ✨ Features
![WhatsApp Image 2026-02-07 at 20 39 21](https://github.com/user-attachments/assets/c999c098-4d92-4fd0-809e-af24f75b7b84)
![WhatsApp Image 2026-02-07 at 20 39 22](https://github.com/user-attachments/assets/e7bc2f5e-bb2e-4ac0-ac0e-3fbb1ee3d658)
![WhatsApp Image 2026-02-07 at 20 39 22 (1)](https://github.com/user-attachments/assets/57b31282-01c8-4fe2-9af1-10b80ff867d7)

### 1. **Real-Time Drowsiness Detection**
- Uses the front-facing camera to monitor the driver's face
- Detects eye closure using Vision framework face landmarks
- Triggers alerts when eyes are closed for more than 2 seconds
- Plays warning sound and displays visual alert

### 2. **Fatigue Risk Scoring**
- Dynamic fatigue score (0-100) that adjusts based on driver alertness
- +5 points for each drowsiness detection event
- -1 point every 30 seconds without detection
- Color-coded risk levels: Low (green), Moderate (yellow), High (orange), Critical (red)

### 3. **Voice AI Companion**
- Speech-to-text recognition for natural conversation
- Context-aware AI responses using CompanionAIManager
- Text-to-speech for audible companion feedback
- Supportive and safety-focused messaging

### 4. **Periodic Safety Check-Ins**
- Automatic check-ins every 5 minutes
- Companion asks "How are you feeling? Do you need a short break?"
- Helps maintain driver awareness during long trips

### 5. **Drive Session Analytics**
- Tracks session duration, fatigue peak score, and drowsiness events
- Comprehensive session summary view after each drive
- Safety assessment based on driving performance

### 6. **Intuitive Interface**
- Live camera preview with color-coded status border
- Real-time driver status display
- Visual fatigue risk progress bar
- Easy-to-use control buttons

## 🏗️ Architecture

### **Clean Architecture Pattern**
```
DriveCompanion Pro/
├── App/
│   └── DriveCompanionProApp.swift          # App entry point
├── Views/
│   ├── ContentView.swift                    # Main interface
│   └── SessionSummaryView.swift             # Session analytics view
├── Managers/
│   ├── CameraManager.swift                  # AVFoundation camera capture
│   ├── VisionDrowsinessDetector.swift       # Vision-based face detection
│   ├── FatigueScoreManager.swift            # Fatigue scoring logic
│   ├── SpeechManager.swift                  # Speech recognition & TTS
│   └── CompanionAIManager.swift             # AI response generation
└── Models/
    └── DriveSession.swift                   # Session data model
```

### **Key Components**

- **CameraManager**: Handles AVFoundation camera setup and video frame capture
- **VisionDrowsinessDetector**: Uses Vision framework to detect faces and analyze eye closure
- **FatigueScoreManager**: Manages the fatigue risk score with timer-based decrements
- **SpeechManager**: Handles both speech recognition (STT) and synthesis (TTS)
- **CompanionAIManager**: Generates contextual AI responses based on driver input
- **DriveSession**: Model for tracking session metrics

## 📋 Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- Physical iOS device with front camera (required for camera features)

## 🚀 Setup Instructions

### 1. **Clone or Create Project**

Open Xcode and create a new iOS App project:
- Product Name: `DriveCompanion Pro`
- Interface: SwiftUI
- Language: Swift
- Minimum Deployment: iOS 17.0

### 2. **Add Source Files**

Copy all `.swift` files into your Xcode project.

### 3. **Configure Info.plist**

Add the following privacy permission keys to your `Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required to monitor driver drowsiness and ensure your safety.</string>

<key>NSMicrophoneUsageDescription</key>
<string>Microphone access is required for voice interaction with your AI companion.</string>

<key>NSSpeechRecognitionUsageDescription</key>
<string>Speech recognition is required to understand your voice commands and provide assistance.</string>
```

**To add these in Xcode:**
1. Select `Info.plist` in the project navigator
2. Right-click and select "Add Row"
3. Add each key above with its corresponding string value

### 4. **Configure Signing & Capabilities**

1. Select your project in the navigator
2. Select your target under "Targets"
3. Go to "Signing & Capabilities"
4. Select your development team
5. Ensure "Automatically manage signing" is checked

### 5. **Build and Run**

1. Connect a physical iOS device (camera features require real device)
2. Select your device as the build destination
3. Press ⌘+R to build and run

## 📱 How to Use

### **Starting a Drive Session**

1. Launch the app
2. Grant camera, microphone, and speech recognition permissions when prompted
3. Tap "Start Drive" button
4. Position your device so the front camera can clearly see your face
5. The app will begin monitoring for drowsiness

### **During Your Drive**

- **Monitor Status**: Watch the "Driver Status" display for real-time feedback
- **Check Fatigue**: The "Driver Fatigue Risk" bar shows your current alertness level
- **Voice Interaction**: Tap "Talk to Companion" to speak with your AI assistant
- **Respond to Alerts**: If drowsiness is detected, you'll hear an alert sound and see a warning
- **Check-Ins**: Every 5 minutes, the companion will ask how you're feeling

### **Ending a Session**

1. Tap "Stop Drive" when you've reached your destination
2. Review the Session Summary showing:
   - Total drive duration
   - Number of drowsiness events
   - Peak fatigue score
   - Safety assessment

## 🧪 Demo & Testing

### **Test Drowsiness Detection**

1. Start a drive session
2. Close your eyes for 2-3 seconds
3. The app should:
   - Play an alert sound
   - Display "⚠️ Drowsiness Detected"
   - Increase fatigue score by 5 points
   - Show a drowsiness alert dialog

### **Test Voice Companion**

1. During a drive, tap "Talk to Companion"
2. Say something like:
   - "I'm feeling tired"
   - "I'm doing fine"
   - "I need help staying alert"
3. Listen to the AI companion's supportive response

### **Test Fatigue Score**

- Fatigue score increases with each drowsiness event (+5)
- Score decreases slowly over time (-1 every 30 seconds)
- Color changes based on level: Green → Yellow → Orange → Red

### **Test Periodic Check-Ins**

- Wait 5 minutes during an active session
- The companion will automatically speak: "How are you feeling? Do you need a short break?"

## 🔒 Permissions

The app requires three permissions:

1. **Camera**: For real-time face and eye detection
2. **Microphone**: For voice input to the AI companion
3. **Speech Recognition**: For converting speech to text

All permissions are requested at appropriate times during first use.

## 🎯 Key Technologies

- **SwiftUI**: Modern declarative UI framework
- **AVFoundation**: Camera capture and audio playback
- **Vision**: Face detection and landmark analysis
- **Speech**: Speech recognition (STT)
- **AVSpeechSynthesizer**: Text-to-speech (TTS)
- **Combine**: Reactive state management

## ⚠️ Safety Notes

- This app is designed as a **driver safety assistant**, not a replacement for alertness
- Always pull over safely if you feel drowsy
- Use this app as one of many tools to promote safe driving
- Never rely solely on technology for drowsiness detection

## 🛠️ Troubleshooting

**Camera not working:**
- Ensure you're running on a physical device (simulator doesn't have camera)
- Check that camera permissions are granted in Settings > DriveCompanion Pro

**Speech recognition not working:**
- Verify microphone and speech recognition permissions are granted
- Ensure device is not in silent mode
- Check internet connection (speech recognition may require connectivity)

**Face not detected:**
- Ensure adequate lighting
- Position device so your face is clearly visible to the front camera
- Remove sunglasses or items covering your eyes

## 📄 License

This project is created for demonstration purposes. Feel free to modify and use as needed.

## 🤝 Contributing

This is a sample project. For production use, consider:
- More sophisticated eye closure detection algorithms
- Machine learning models for improved accuracy
- Cloud-based session analytics
- Integration with vehicle systems
- Calibration for different lighting conditions

---

**Drive Safe! 🚗💙**
