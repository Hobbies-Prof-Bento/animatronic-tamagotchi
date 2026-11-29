#pragma once
#include <Arduino.h>
// 4 servos SG90: cabeca (gira), boca, braco esquerdo, braco direito
enum Axis { PAN, JAW, ARM_L, ARM_R, AXES };
void motionBegin();
void motionSet(Axis a, int deg, uint16_t ms = 400); // alvo em graus (0 = posicao neutra)
void motionUpdate();                                 // chamar no loop
bool motionIdle();
void motionWait();                                   // bloqueia ate terminar os movimentos
void jawFollow(float amp);                           // 0..1, chamado pelo som (boca "fala")
extern int8_t servoTrim[AXES];
