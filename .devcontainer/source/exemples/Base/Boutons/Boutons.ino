#include <Arduino.h>

// Pilote les trois LED avec les trois boutons de la P-NUCLEO-WB55RG :
//   SW1_BTN -> LED_BLUE
//   SW2_BTN -> LED_GREEN
//   SW3_BTN -> LED_RED
// Les boutons sont actifs à l'état bas (INPUT_PULLUP).

static bool etatPrecedent1 = false;
static bool etatPrecedent2 = false;
static bool etatPrecedent3 = false;

void setup() {
  pinMode(LED_BLUE, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_RED, OUTPUT);
  pinMode(SW1_BTN, INPUT_PULLUP);
  pinMode(SW2_BTN, INPUT_PULLUP);
  pinMode(SW3_BTN, INPUT_PULLUP);
  Serial.begin(115200);
  Serial.println("Appuyez sur SW1, SW2 ou SW3.");
}

void loop() {
  bool b1 = digitalRead(SW1_BTN) == LOW;
  bool b2 = digitalRead(SW2_BTN) == LOW;
  bool b3 = digitalRead(SW3_BTN) == LOW;

  digitalWrite(LED_BLUE, b1 ? HIGH : LOW);
  digitalWrite(LED_GREEN, b2 ? HIGH : LOW);
  digitalWrite(LED_RED, b3 ? HIGH : LOW);

  if (b1 != etatPrecedent1) {
    Serial.println(b1 ? "SW1 appuyé (LED bleue)" : "SW1 relâché");
    etatPrecedent1 = b1;
  }
  if (b2 != etatPrecedent2) {
    Serial.println(b2 ? "SW2 appuyé (LED verte)" : "SW2 relâché");
    etatPrecedent2 = b2;
  }
  if (b3 != etatPrecedent3) {
    Serial.println(b3 ? "SW3 appuyé (LED rouge)" : "SW3 relâché");
    etatPrecedent3 = b3;
  }

  delay(20);
}
