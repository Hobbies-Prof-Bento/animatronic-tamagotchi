// Monstrinho - firmware base v0.1.0 (ESP32 DevKit V1)
#include <Arduino.h>
#include <Preferences.h>
#include "pins.h"
#include "pet.h"
#include "eyes.h"
#include "motion.h"
#include "sound.h"

Pet pet;
enum MenuItem { M_NONE, M_FEED, M_PLAY, M_DANCE, M_CLEAN, M_SLEEP, M_STATUS, M_COUNT };
static const char* menuName[] = { "", "Comer", "Brincar", "Dancar", "Limpar", "Dormir", "Status" };
int menu = M_NONE; uint32_t menuTimeout = 0;
uint32_t lastTick = 0, lastSave = 0, nextIdle = 0, lastTouch = 0;
int lookX = 0; Mood lastMood = Mood::Neutral;
uint16_t touchBase[2];

// ---------- entradas ----------
struct Btn { uint8_t pin; bool last; uint32_t t; };
Btn btn[3] = { {PIN_BTN_A, true, 0}, {PIN_BTN_B, true, 0}, {PIN_BTN_C, true, 0} };
bool pressed(int i) {
  bool v = digitalRead(btn[i].pin);
  if (v != btn[i].last && millis() - btn[i].t > 40) { btn[i].last = v; btn[i].t = millis(); return !v; }
  return false;
}
bool touched(int i) {   // 0 = cabeca, 1 = barriga
  uint16_t v = touchRead(i ? PIN_TOUCH_BELLY : PIN_TOUCH_HEAD);
  return v < touchBase[i] * 0.7f;
}
float batteryV() { return analogReadMilliVolts(PIN_VBAT) * 2 / 1000.0f; }

// ---------- expressoes (olhos + servos + som) ----------
void arms(int l, int r, uint16_t ms = 300) { motionSet(ARM_L, l, ms); motionSet(ARM_R, r, ms); }
void express(Mood m) {
  switch (m) {
    case Mood::Happy:  arms(40, 40); break;
    case Mood::Love:   arms(110, 110, 500); break;         // abraco
    case Mood::Sad:    arms(-20, -20, 900); motionSet(PAN, -20, 1200); break;
    case Mood::Sleepy: arms(0, 0, 1200); motionSet(PAN, 0, 1500); break;
    case Mood::Hungry: arms(70, 0); break;                  // mao na barriga
    case Mood::Angry:  arms(100, 100, 150); break;          // bracos pra cima, estilo Frankenstein
    default:           arms(10, 10); break;
  }
}
void nod()   { for (int i = 0; i < 2; i++) { motionSet(JAW, 25, 150); motionWait(); motionSet(JAW, 0, 150); motionWait(); } }
void shake() { for (int i = 0; i < 2; i++) { motionSet(PAN, 25, 200); motionWait(); motionSet(PAN, -25, 200); motionWait(); } motionSet(PAN, 0); }

// Dancinha: melodia de 8 tempos com passos de braco/cabeca (no maximo 2 servos por vez)
void dance() {
  static const float mel[] = { 392, 0, 523, 0, 392, 330, 392, 0, 440, 0, 523, 0, 587, 523, 440, 0 };
  for (int b = 0; b < 16; b++) {
    switch (b % 4) {
      case 0: motionSet(ARM_L, 110, 180); motionSet(PAN, -30, 180); break;
      case 1: motionSet(ARM_L, 0, 180);   motionSet(ARM_R, 110, 180); break;
      case 2: motionSet(ARM_R, 0, 180);   motionSet(PAN, 30, 180); break;
      case 3: arms(80, 80, 180); break;
    }
    uint32_t t = millis();
    soundNote(mel[b], 160);
    while (millis() - t < 220) { motionUpdate(); delay(5); }
  }
  arms(0, 0); motionSet(PAN, 0); motionWait();
}

// ---------- modo teste / calibracao (ligar segurando A + C) ----------
void testMode() {
  eyesShowText("TESTE", "v0.1");
  soundPlay(Sfx::Beep);
  const char* nm[] = { "CABECA", "BOCA", "BR.ESQ", "BR.DIR" };
  int axis = 0;
  while (true) {
    char buf[16]; snprintf(buf, sizeof buf, "%+d", servoTrim[axis]);
    eyesShowText(nm[axis], buf);
    motionSet((Axis)axis, 0, 200); motionUpdate();
    if (pressed(0)) servoTrim[axis]--;
    if (pressed(2)) servoTrim[axis]++;
    if (pressed(1)) {
      if (++axis == AXES) {
        Preferences p; p.begin("monstro", false); p.putBytes("trim", servoTrim, sizeof servoTrim); p.end();
        eyesShowText("Toque", "cab/bar"); uint32_t t = millis();
        while (millis() - t < 8000) { if (touched(0)) eyesShowText("CABECA", "OK"); if (touched(1)) eyesShowText("BARRIGA", "OK"); delay(50); }
        snprintf(buf, sizeof buf, "%.2fV", batteryV()); eyesShowText("BAT", buf); delay(2000);
        ESP.restart();
      }
    }
    delay(20);
  }
}

void setup() {
  Serial.begin(115200);
  for (auto& b : btn) pinMode(b.pin, INPUT_PULLUP);
  touchBase[0] = touchRead(PIN_TOUCH_HEAD); touchBase[1] = touchRead(PIN_TOUCH_BELLY);
  eyesBegin(); soundBegin(); motionBegin(); pet.begin();
  if (!digitalRead(PIN_BTN_A) && !digitalRead(PIN_BTN_C)) testMode();
  if (!digitalRead(PIN_BTN_A) && !digitalRead(PIN_BTN_B)) { pet.reset(); eyesShowText("NOVO", "OVO"); delay(1500); }
  lastTick = millis();
  Serial.printf("Monstrinho FW %s\n", FW_VERSION);
}

void loop() {
  uint32_t now = millis();
  bool wasEgg = pet.s().stage == Stage::Egg;
  if (now - lastTick >= 60000) { pet.tick((now - lastTick) / 60000.0f); lastTick = now; }
  if (wasEgg && pet.s().stage != Stage::Egg) { soundPlay(Sfx::Hatch); dance(); }
  if (now - lastSave > 300000) { pet.save(); lastSave = now; }

  // botoes: A = proximo item, B = confirmar, C = cancelar
  if (pressed(0)) { menu = menu % (M_COUNT - 1) + 1; menuTimeout = now + 5000; soundPlay(Sfx::Beep); }
  if (pressed(2)) { menu = M_NONE; }
  if (pressed(1) && menu != M_NONE) {
    switch (menu) {
      case M_FEED:  if (pet.s().hunger < 10) { shake(); soundPlay(Sfx::Sad); } else { pet.feed(); soundPlay(Sfx::Eat); nod(); } break;
      case M_PLAY:  pet.play(); soundPlay(Sfx::Happy); shake(); break;
      case M_DANCE: if (pet.s().energy < 15) { soundPlay(Sfx::Sleep); } else { pet.play(); dance(); } break;
      case M_CLEAN: pet.clean(); soundPlay(Sfx::Happy); break;
      case M_SLEEP: pet.toggleSleep(); soundPlay(Sfx::Sleep); break;
      case M_STATUS: {
        char a[12], b[12]; snprintf(a, 12, "F%d H%d", (int)(100 - pet.s().hunger), (int)pet.s().happy);
        snprintf(b, 12, "E%d L%d", (int)pet.s().energy, (int)pet.s().hygiene);
        eyesShowText(a, b); delay(2500); break;
      }
    }
    menu = M_NONE;
  }
  if (menu != M_NONE && now > menuTimeout) menu = M_NONE;

  // toque: cabeca = carinho, barriga = comer
  if (now - lastTouch > 1500) {
    if (touched(0)) { pet.pet(); soundPlay(Sfx::Happy); arms(110, 110, 300); lastTouch = now; }
    else if (touched(1)) { pet.feed(); soundPlay(Sfx::Eat); lastTouch = now; }
  }

  // comportamento ocioso: olhar em volta
  Mood m = pet.mood();
  if (m != lastMood) { express(m); if (m == Mood::Hungry) soundPlay(Sfx::Hungry); lastMood = m; }
  if (now > nextIdle && !pet.s().sleeping && motionIdle()) {
    int p = random(-40, 41); motionSet(PAN, p, 600 + random(600)); lookX = p / 4;
    nextIdle = now + 3000 + random(6000);
  }

  motionUpdate();
  static uint32_t lastFrame = 0;
  if (now - lastFrame > 33) {
    if (menu != M_NONE) eyesShowText(">", menuName[menu]);
    else eyesUpdate(m, lookX, pet.s().stage == Stage::Egg);
    lastFrame = now;
  }
}
