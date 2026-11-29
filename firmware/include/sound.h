#pragma once
#include <Arduino.h>
enum class Sfx { Hatch, Happy, Eat, Sad, Sleep, Beep, Hungry };
void soundBegin();
void soundPlay(Sfx s);
void soundNote(float hz, int ms);   // nota unica (0 = pausa), usada na danca   // bloqueante curto (< 600 ms)
