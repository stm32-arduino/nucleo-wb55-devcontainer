#include <Arduino.h>

// Reçoit des caractères sur la liaison série (115200 bauds) pour piloter les
// trois LED de la P-NUCLEO-WB55RG : 'b' (bleu), 'g' (vert), 'r' (rouge),
// '0' (tout éteindre).

static bool bleu = false;
static bool vert = false;
static bool rouge = false;

void setup() {
  pinMode(LED_BLUE, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_RED, OUTPUT);
  Serial.begin(115200);
  Serial.println("Envoyez b (bleu), g (vert), r (rouge) ou 0 (éteindre).");
}

void loop() {
  while (Serial.available() > 0) {
    char c = static_cast<char>(Serial.read());
    if (c == 'b' || c == 'B') {
      bleu = !bleu;
      digitalWrite(LED_BLUE, bleu ? HIGH : LOW);
      Serial.println(bleu ? "LED bleue allumée" : "LED bleue éteinte");
    } else if (c == 'g' || c == 'G') {
      vert = !vert;
      digitalWrite(LED_GREEN, vert ? HIGH : LOW);
      Serial.println(vert ? "LED verte allumée" : "LED verte éteinte");
    } else if (c == 'r' || c == 'R') {
      rouge = !rouge;
      digitalWrite(LED_RED, rouge ? HIGH : LOW);
      Serial.println(rouge ? "LED rouge allumée" : "LED rouge éteinte");
    } else if (c == '0') {
      bleu = vert = rouge = false;
      digitalWrite(LED_BLUE, LOW);
      digitalWrite(LED_GREEN, LOW);
      digitalWrite(LED_RED, LOW);
      Serial.println("Toutes les LED éteintes");
    }
  }
}
