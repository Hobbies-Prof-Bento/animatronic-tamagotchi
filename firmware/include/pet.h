#pragma once
#include <Arduino.h>

enum class Stage : uint8_t { Egg, Baby, Child, Adult };
enum class Mood  : uint8_t { Happy, Neutral, Sad, Sleepy, Hungry, Angry, Love };

struct PetState {
  uint32_t magic = 0x4D4F4E30; // "MON0"
  Stage stage = Stage::Egg;
  uint32_t ageMin = 0;      // idade em minutos de jogo
  float hunger = 20;        // 0 = cheio, 100 = faminto
  float happy = 70;         // 0-100
  float energy = 80;        // 0-100
  float hygiene = 90;       // 0-100
  float health = 100;       // 0-100
  bool sleeping = false;
  uint16_t careScore = 0;   // define a evolucao
};

class Pet {
public:
  void begin();
  void tick(float minutes);   // avanca o tempo de jogo
  void feed();
  void play();
  void clean();
  void pet();                 // carinho na cabeca
  void toggleSleep();
  Mood mood() const;
  const PetState& s() const { return st; }
  void save();
  void reset();
private:
  PetState st;
  void evolve();
  static float clamp(float v) { return v < 0 ? 0 : (v > 100 ? 100 : v); }
};
