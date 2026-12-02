#include <Arduino.h>

// Fait clignoter les trois LED de la P-NUCLEO-WB55RG et écrit un compteur
// sur la liaison série (115200 bauds, port série virtuel du ST-LINK).

static unsigned long compteur = 0;

void setup() {
  pinMode(LED_BLUE, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_RED, OUTPUT);
  Serial.begin(115200);
  Serial.println("Bonjour P-NUCLEO-WB55 !");
}

void loop() {
  digitalWrite(LED_BLUE, HIGH);
  delay(250);
  digitalWrite(LED_BLUE, LOW);

  digitalWrite(LED_GREEN, HIGH);
  delay(250);
  digitalWrite(LED_GREEN, LOW);

  digitalWrite(LED_RED, HIGH);
  delay(250);
  digitalWrite(LED_RED, LOW);

  Serial.print("Cycle ");
  Serial.println(compteur++);
  delay(250);
}
