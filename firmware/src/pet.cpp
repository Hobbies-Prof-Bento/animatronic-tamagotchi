#include "pet.h"
#include <Preferences.h>

static Preferences prefs;

void Pet::begin() {
  prefs.begin("monstro", false);
  if (prefs.getBytesLength("state") == sizeof(PetState)) {
    PetState tmp; prefs.getBytes("state", &tmp, sizeof(tmp));
    if (tmp.magic == st.magic) st = tmp;
  }
}
void Pet::save() { prefs.putBytes("state", &st, sizeof(st)); }
void Pet::reset() { st = PetState(); save(); }

void Pet::tick(float m) {
  if (st.stage == Stage::Egg) {          // ovo choca em 2 minutos
    st.ageMin += m;
    if (st.ageMin >= 2) { st.stage = Stage::Baby; st.ageMin = 0; }
    return;
  }
  st.ageMin += m;
  float k = st.sleeping ? 0.3f : 1.0f;
  st.hunger  = clamp(st.hunger + 0.8f * m * k);
  st.happy   = clamp(st.happy - 0.5f * m * k);
  st.hygiene = clamp(st.hygiene - 0.3f * m);
  st.energy  = clamp(st.energy + (st.sleeping ? 2.0f : -0.4f) * m);
  if (st.sleeping && st.energy >= 100) st.sleeping = false;
  bool neglect = st.hunger > 80 || st.hygiene < 20 || st.happy < 15;
  st.health = clamp(st.health + (neglect ? -0.5f : 0.2f) * m);
  evolve();
}

void Pet::evolve() {
  if (st.stage == Stage::Baby && st.ageMin > 60 * 24)      st.stage = Stage::Child;
  if (st.stage == Stage::Child && st.ageMin > 60 * 24 * 4) st.stage = Stage::Adult;
}

void Pet::feed()  { if (st.sleeping) return; st.hunger = clamp(st.hunger - 30); st.hygiene = clamp(st.hygiene - 5); st.careScore++; save(); }
void Pet::play()  { if (st.sleeping) return; st.happy = clamp(st.happy + 20); st.energy = clamp(st.energy - 10); st.hunger = clamp(st.hunger + 5); st.careScore++; save(); }
void Pet::clean() { st.hygiene = 100; st.careScore++; save(); }
void Pet::pet()   { st.happy = clamp(st.happy + 8); save(); }
void Pet::toggleSleep() { st.sleeping = !st.sleeping; save(); }

Mood Pet::mood() const {
  if (st.sleeping) return Mood::Sleepy;
  if (st.hunger > 70) return Mood::Hungry;
  if (st.energy < 20) return Mood::Sleepy;
  if (st.health < 40 || st.hygiene < 20) return Mood::Angry;
  if (st.happy > 85) return Mood::Love;
  if (st.happy > 60) return Mood::Happy;
  if (st.happy < 30) return Mood::Sad;
  return Mood::Neutral;
}
