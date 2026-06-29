# ♻️ Eco-Recycle DZ: Smart Waste Management System

An IoT-enabled smart waste management and recycling system that pairs a hardware-integrated smart recycling bin with a cross-platform mobile application. The system simplifies plastic recycling by automating bin lids, classifying waste size using ultrasonic scanning, and rewarding users with redeemable points via **Algérie Poste (CCP)**.

---

## 🌟 Key Features

### 📡 IoT Smart Bin (Arduino)
* **Automatic Lid Access**: The bin's lid opens automatically via a servo motor when the mobile app connects via Bluetooth (sensing the HC-05 state) and closes upon disconnection.
* **Ultrasonic Waste Scanner**: Uses an ultrasonic beam (HC-SR04) to detect when waste is dropped and measures the occlusion time to categorize the waste.
* **Object Classification**:
  * **Short block time (<85ms)**: Classified as **Plastic Bag/Can** (2 points).
  * **Long block time (≥85ms)**: Classified as **Plastic Bottle** (5 points).

### 📱 Mobile Dashboard (Flutter)
* **Seamless Sync**: Auto-connects to the `"HC-05"` Bluetooth module in the background with automatic reconnection retry logic.
* **Algérie Poste CCP Redemptions**: An integrated CCP withdrawal sheet allows users to cash out points directly to their bank accounts (10 Points = 3 DZD, with a minimum threshold of 200 DZD).
* **Impact Tracking & Gamification**: Tracks CO₂ saved (kg), energy conserved (kWh), and plastic diverted (kg). Awards progress levels (from *Eco Rookie* to *Sustainability Legend*) and unlockable badges.
* **Interactive Smart Map**: Integrates `flutter_map` (OpenStreetMap) showing bin locations (ESI, ENSM, Polytech) and live occupancy status (Available/Full).
* **Bilingual Support**: Full support for both English (LTR) and Arabic (RTL - "محيطي+") locales.
* **Dual Theme Design**: Premium Dark Theme styling by default with a glowing green neon aesthetic, plus a fallback Light Theme.

---

## 📐 System Architecture

### 📁 Directory Layout
The project is split into clean, modular components:

```
├── android/                  # Android native project files
├── ios/                      # iOS native project files
├── assets/                   # App assets (icons, splash screens, success audio)
├── arduino/                  # IoT Hardware sketches
│   ├── smart_bin/            # Main smart bin controller
│   │   └── smart_bin.ino     # Servo & ultrasonic sensor logic
│   └── bt_test/              # Bluetooth simulator for debugging
│       └── bt_test.ino       # Loop transmitter code
└── lib/                      # Flutter app source code
    ├── main.dart             # App entry point, Provider configurations, and routing
    ├── models/               # Data structures (Transaction model)
    ├── providers/            # State management (Recycling, Theme, Language)
    ├── services/             # Bluetooth, Auth, and Storage services
    ├── screens/              # App pages (Home, Impact, Map, Marketplace, Wallet, etc.)
    └── widgets/              # Reusable UI widgets (Pills, Cards, CCP Redeem button)
```

---

## 🔌 Hardware Schematics & Wiring

### HC-05 Bluetooth Module
| HC-05 Pin | Arduino Pin | Description |
| :--- | :--- | :--- |
| **VCC** | 5V | Power |
| **GND** | GND | Ground |
| **TX** | Pin 12 (RX) | SoftwareSerial Receive |
| **RX** | Pin 11 (TX) | SoftwareSerial Transmit |
| **STATE** | Pin 3 | High when paired, Low when disconnected |

### HC-SR04 Ultrasonic Sensor
| HC-SR04 Pin | Arduino Pin | Description |
| :--- | :--- | :--- |
| **VCC** | 5V | Power |
| **GND** | GND | Ground |
| **Trig** | Pin 9 | Trigger Pin |
| **Echo** | Pin 10 | Echo Pin |

### Servo Motor (SG90 or MG996R)
| Servo Wire | Connection | Description |
| :--- | :--- | :--- |
| **Red** | 5V | External 5V supply recommended |
| **Brown/Black** | GND | Common Ground |
| **Yellow/Orange** | Pin 6 | PWM Signal |

---

## 🛠️ Installation & Setup

### 1. Arduino Setup
1. Open the [smart_bin.ino](file:///c:/Users/Abdelamid/Desktop/Bin-Code/arduino/smart_bin/smart_bin.ino) sketch in the Arduino IDE.
2. Ensure you have the `Servo.h` library installed (built-in).
3. Connect your Arduino Uno/Nano and select the corresponding board and COM port.
4. Upload the code.

### 2. Flutter App Setup
1. Ensure you have Flutter SDK installed (`>=3.0.0 <4.0.0`).
2. Run the following command in the project root to fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Pair the HC-05 module with your Android device via system Bluetooth settings (Default PIN is usually `1234` or `0000`).
4. Build and run the app:
   ```bash
   flutter run
   ```

---

## 🔄 Sequence Workflow

```mermaid
sequenceDiagram
    participant User
    participant App as Mobile App (Flutter)
    participant Bin as Smart Bin (Arduino)
    
    App->>Bin: Auto-connects to HC-05 via Bluetooth
    Bin->>Bin: Detects STATE Pin goes HIGH
    Bin->>Bin: Opens Lid (Servo: 90°)
    User->>Bin: Drops plastic bottle through the lid
    Bin->>Bin: Ultrasonic beam triggers (<20cm)
    Bin->>Bin: Calculates block time (e.g. 120ms)
    Bin->>App: Sends command via Bluetooth ("ADD_SMALL")
    App->>App: Plays success chime & registers transaction (+5 Pts)
    App->>User: Displays success toast and updates point counts
```
