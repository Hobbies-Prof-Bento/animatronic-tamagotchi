#pragma once
#include "pet.h"
void eyesBegin();
void eyesUpdate(Mood m, int lookX, bool egg);   // chamar a cada ~30 ms
void eyesShowText(const char* l1, const char* l2); // menu/status nos olhos
