/*
 * BLUETOOTH TEST SKETCH
 * ---------------------
 * This sketch simply sends "ADD_BAG" every 2 seconds.
 * Use this to verify your HC-05 wiring and connection.
 * 
 * WIRING:
 * HC-05 VCC -> 5V
 * HC-05 GND -> GND
 * HC-05 RX  -> Pin 12 (Arduino TX)
 * HC-05 TX  -> Pin 11 (Arduino RX)
 */

#include <SoftwareSerial.h>

// Arduino RX (12) <--- HC-05 TX
// Arduino TX (11) <--- HC-05 RX
const int ARDUINO_RX_PIN = 12; 
const int ARDUINO_TX_PIN = 11;

SoftwareSerial BTSerial(ARDUINO_RX_PIN, ARDUINO_TX_PIN);

void setup() {
  Serial.begin(9600);
  BTSerial.begin(9600);
  Serial.println("--- BT TEST MODE ---");
}

void loop() {
  Serial.println("Sending: ADD_BAG");
  BTSerial.println("ADD_BAG"); // Send command to App
  delay(2000);                 // Wait 2 seconds
}
