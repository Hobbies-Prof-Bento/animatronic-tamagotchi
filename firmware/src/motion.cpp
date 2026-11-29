#include "motion.h"
#include "pins.h"
#include <ESP32Servo.h>
#include <Preferences.h>

static const uint8_t pins[AXES] = { PIN_SERVO_PAN, PIN_SERVO_JAW, PIN_SERVO_ARM_L, PIN_SERVO_ARM_R };
static const int8_t  lo[AXES]   = { -60,  0, -30, -30 };   // limites mecanicos (graus)
static const int8_t  hi[AXES]   = {  60, 30, 120, 120 };   // braco: 0 = abaixado, 120 = pra cima
static const int8_t  dir[AXES]  = {  1,  1,  1, -1 };      // braco direito espelhado
int8_t servoTrim[AXES] = {0, 0, 0, 0};
static Servo sv[AXES];
struct Move { float from, to; uint32_t t0; uint16_t dur; bool active; uint32_t lastActive; } mv[AXES];
static const uint8_t MAX_SIMULT = 2;  // limita corrente de pico na bateria

static void ensureAttached(int i) { if (!sv[i].attached()) { sv[i].setPeriodHertz(50); sv[i].attach(pins[i], 500, 2400); } }
static void writeDeg(int i, float d) { sv[i].write(constrain(90 + dir[i] * (int)(d + servoTrim[i]), 0, 180)); }

void motionBegin() {
  Preferences p; p.begin("monstro", true); p.getBytes("trim", servoTrim, sizeof(servoTrim)); p.end();
  for (int i = 0; i < AXES; i++) { mv[i] = {0, 0, 0, 1, false, 0}; motionSet((Axis)i, 0, 1); }
}

void motionSet(Axis a, int deg, uint16_t ms) {
  deg = constrain(deg, lo[a], hi[a]);
  mv[a] = { mv[a].to, (float)deg, millis(), (uint16_t)max<int>(ms, 1), true, millis() };
}

static int movingCount() { int n = 0; for (int i = 0; i < AXES; i++) if (mv[i].active && sv[i].attached()) n++; return n; }

void motionUpdate() {
  uint32_t now = millis();
  for (int i = 0; i < AXES; i++) {
    Move& m = mv[i];
    if (m.active) {
      if (!sv[i].attached()) { if (movingCount() >= MAX_SIMULT) continue; ensureAttached(i); m.t0 = now; }
      float t = min(1.0f, (now - m.t0) / (float)m.dur);
      float e = t < 0.5f ? 2 * t * t : 1 - powf(-2 * t + 2, 2) / 2;   // ease in-out
      writeDeg(i, m.from + (m.to - m.from) * e);
      if (t >= 1) { m.active = false; m.lastActive = now; }
    } else if (sv[i].attached() && now - m.lastActive > 300) {
      sv[i].detach();   // sem zumbido e sem consumo parado
    }
  }
}

bool motionIdle() { for (auto& m : mv) if (m.active) return false; return true; }
void motionWait() { while (!motionIdle()) { motionUpdate(); delay(5); } }

void jawFollow(float amp) {
  ensureAttached(JAW);
  writeDeg(JAW, hi[JAW] * constrain(amp, 0.0f, 1.0f));
  mv[JAW].to = 0; mv[JAW].active = false; mv[JAW].lastActive = millis();
}
