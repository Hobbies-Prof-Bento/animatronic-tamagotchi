#include "eyes.h"
#include "pins.h"
#include <Wire.h>
#include <Adafruit_SSD1306.h>

// Cada olho em um barramento I2C proprio -> ambos no endereco 0x3C (sem mexer no modulo)
static Adafruit_SSD1306 eyeL(128, 64, &Wire,  -1);
static Adafruit_SSD1306 eyeR(128, 64, &Wire1, -1);
static uint32_t nextBlink = 0, blinkUntil = 0;

void eyesBegin() {
  Wire.begin(PIN_EYE_L_SDA, PIN_EYE_L_SCL, 400000);
  Wire1.begin(PIN_EYE_R_SDA, PIN_EYE_R_SCL, 400000);
  eyeL.begin(SSD1306_SWITCHCAPVCC, 0x3C);
  eyeR.begin(SSD1306_SWITCHCAPVCC, 0x3C);
  eyeL.clearDisplay(); eyeR.clearDisplay(); eyeL.display(); eyeR.display();
}

static void heart(Adafruit_SSD1306& d, int cx, int cy) {
  d.fillCircle(cx - 12, cy - 6, 14, 1); d.fillCircle(cx + 12, cy - 6, 14, 1);
  d.fillTriangle(cx - 26, cy, cx + 26, cy, cx, cy + 28, 1);
}

static void drawEye(Adafruit_SSD1306& d, Mood m, int lookX, bool blink, bool left, bool egg) {
  d.clearDisplay();
  int cx = 64 + lookX, cy = 32;
  if (egg) { d.fillCircle(64, 36, 22, 1); d.fillCircle(64, 22, 16, 1); d.display(); return; }
  if (blink || m == Mood::Sleepy) {              // olho fechado
    d.fillRoundRect(cx - 30, cy - 3, 60, 6, 3, 1);
    if (m == Mood::Sleepy && left) { d.setTextSize(1); d.setTextColor(1); d.setCursor(100, 4); d.print("z Z"); }
    d.display(); return;
  }
  if (m == Mood::Love) { heart(d, cx, cy); d.display(); return; }
  d.fillRoundRect(cx - 26, cy - 26, 52, 52, 14, 1);   // olho base
  switch (m) {
    case Mood::Happy:   d.fillCircle(cx, cy + 44, 40, 0); break;                // sorriso "^"
    case Mood::Sad:     d.fillTriangle(cx - 30, cy - 30, cx + 30, cy - 30, left ? cx + 30 : cx - 30, cy - 6, 0); break;
    case Mood::Angry:   d.fillTriangle(cx - 30, cy - 30, cx + 30, cy - 30, left ? cx - 30 : cx + 30, cy - 4, 0); break;
    case Mood::Hungry:  d.fillRect(cx - 30, cy - 30, 60, 18, 0); d.fillCircle(cx, cy + 6, 6, 0); break;
    default: break;
  }
  d.display();
}

void eyesUpdate(Mood m, int lookX, bool egg) {
  uint32_t now = millis();
  if (now > nextBlink) { blinkUntil = now + 120; nextBlink = now + 2000 + random(4000); }
  bool blink = now < blinkUntil;
  drawEye(eyeL, m, lookX, blink, true, egg);
  drawEye(eyeR, m, lookX, blink, false, egg);
}

void eyesShowText(const char* l1, const char* l2) {
  for (auto* d : { &eyeL, &eyeR }) { d->clearDisplay(); d->setTextColor(1); d->setTextSize(2); d->setCursor(0, 8); }
  eyeL.print(l1); eyeR.print(l2);
  eyeL.display(); eyeR.display();
}
