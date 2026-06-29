/*
 * ECO-RECYCLE DZ - COMPLETE SYSTEM (2-TIER + SERVO)
 * -------------------------------------------------
 * 1. SMART LID: Opens automatically when App connects (Pin 3 HIGH).
 * 2. GATE SCANNER: Uses verified "Gate" settings (20cm trigger).
 * 3. LOGIC: 2 Categories (Bag vs Bottle) using 150ms threshold.
 *
 * Wiring:
 * - HC-SR04 Trig -> Pin 9
 * - HC-SR04 Echo -> Pin 10
 * - HC-05 RX     -> Pin 11
 * - HC-05 TX     -> Pin 12
 * - HC-05 STATE  -> Pin 3 (Required for Lid!)
 * - Servo        -> Pin 6
 */

#include <SoftwareSerial.h>
#include <Servo.h>

// --- PINS ---
const int PIN_BT_STATE = 3;   // Bluetooth Connection Status
const int PIN_SERVO    = 6;   // Servo Motor
const int PIN_US_TRIG  = 9;   // Ultrasonic Trigger
const int PIN_US_ECHO  = 10;  // Ultrasonic Echo
// --- BLUETOOTH PINS (CROSS-CONNECTION) ---
// Arduino RX (12) <--- connects to ---> HC-05 TX
// Arduino TX (11) <--- connects to ---> HC-05 RX
const int ARDUINO_RX_PIN = 12; 
const int ARDUINO_TX_PIN = 11;

// --- CALIBRATION DATA ---
const int BIN_WIDTH_CM = 34;  
const int TRIGGER_DIST = 20;  // Trigger if object is closer than 20cm

// --- SERVO SETTINGS ---
const int LID_OPEN     = 90;
const int LID_CLOSE    = 0;

// --- VARIABLES ---
SoftwareSerial BTSerial(ARDUINO_RX_PIN, ARDUINO_TX_PIN); // (RX, TX)
Servo lidServo;

bool isLidOpen = false;
unsigned long lastConnectionTime = 0;

void setup() {
  Serial.begin(9600);   
  BTSerial.begin(9600); 
  
  pinMode(PIN_US_TRIG, OUTPUT);
  pinMode(PIN_US_ECHO, INPUT);
  pinMode(PIN_BT_STATE, INPUT);
  
  lidServo.attach(PIN_SERVO);
  lidServo.write(LID_CLOSE); // Start Locked
  
  Serial.println("--- SYSTEM READY: 2-TIER + SERVO ---");
  Serial.print("Wall: "); Serial.print(BIN_WIDTH_CM); Serial.println(" cm");
  Serial.print("Trigger: < "); Serial.print(TRIGGER_DIST); Serial.println(" cm");
}

void loop() {
  // ==========================================
  // 1. SMART LID LOGIC
  // ==========================================
  bool signalHigh = (digitalRead(PIN_BT_STATE) == HIGH);

  if (signalHigh) {
    lastConnectionTime = millis();
    // Open immediately if connected
    if (!isLidOpen) {
      Serial.println(">> Connected! Opening Lid.");
      lidServo.write(LID_OPEN);
      isLidOpen = true;
      delay(200); 
    }
  } 
  else {
    // Only close if signal lost for > 2 seconds (Debounce/Safety)
    if (isLidOpen && (millis() - lastConnectionTime > 2000)) {
      Serial.println(">> Disconnected. Closing Lid.");
      lidServo.write(LID_CLOSE);
      isLidOpen = false;
      delay(200);
    }
  }

  // ==========================================
  // 2. ULTRASONIC SCANNING (Only if Lid Open)
  // ==========================================
  if (isLidOpen) {
    runGateScanner();
    // Short delay to stabilize sensor
    delay(10); 
  }
}

// The Counting Logic (Ultrasonic Gate)
void runGateScanner() {
  // Quick ping
  digitalWrite(PIN_US_TRIG, LOW); delayMicroseconds(2);
  digitalWrite(PIN_US_TRIG, HIGH); delayMicroseconds(10);
  digitalWrite(PIN_US_TRIG, LOW);
  long duration = pulseIn(PIN_US_ECHO, HIGH, 6000); // 6ms timeout
  long distance = (duration == 0) ? BIN_WIDTH_CM : (duration * 0.034 / 2);

  // If beam broken
  if (distance < TRIGGER_DIST) {
    unsigned long startBlock = millis();
    
    // Wait until clear (Blocking here is okay for short drops)
    while (distance < TRIGGER_DIST) {
      // Keep pinging
      digitalWrite(PIN_US_TRIG, LOW); delayMicroseconds(2);
      digitalWrite(PIN_US_TRIG, HIGH); delayMicroseconds(10);
      digitalWrite(PIN_US_TRIG, LOW);
      duration = pulseIn(PIN_US_ECHO, HIGH, 6000);
      distance = (duration == 0) ? BIN_WIDTH_CM : (duration * 0.034 / 2);
      
      // Failsafe
      if (millis() - startBlock > 2000) break;
    }
    
    unsigned long blockTime = millis() - startBlock;
    
    // Classify
    if (blockTime > 15) {
      Serial.print("   Valid Object. Time: "); 
      Serial.print(blockTime); Serial.println(" ms");

      if (blockTime < 85) {
        // Tier 1: Fast (Bag / Can)
        BTSerial.println("ADD_BAG");
        Serial.println("   Result: BAG (+2)");
      } 
      else {
        // Tier 3: Slow (Large 1.5L Bottle)
        BTSerial.println("ADD_SMALL");
        Serial.println("   Result: SMALL BOTTLE (+5)");
      }
      
      delay(400); // Cooldown (Faster)
    }
  }
}
