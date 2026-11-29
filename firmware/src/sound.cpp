#include "sound.h"
#include "pins.h"
#include <driver/i2s.h>
#include "motion.h"

static const int RATE = 16000;

void soundBegin() {
  i2s_config_t cfg = {};
  cfg.mode = (i2s_mode_t)(I2S_MODE_MASTER | I2S_MODE_TX);
  cfg.sample_rate = RATE;
  cfg.bits_per_sample = I2S_BITS_PER_SAMPLE_16BIT;
  cfg.channel_format = I2S_CHANNEL_FMT_ONLY_LEFT;
  cfg.communication_format = I2S_COMM_FORMAT_STAND_I2S;
  cfg.dma_buf_count = 4; cfg.dma_buf_len = 256;
  i2s_pin_config_t pins = {};
  pins.bck_io_num = PIN_I2S_BCLK; pins.ws_io_num = PIN_I2S_LRC;
  pins.data_out_num = PIN_I2S_DIN; pins.data_in_num = I2S_PIN_NO_CHANGE;
  i2s_driver_install(I2S_NUM_0, &cfg, 0, nullptr);
  i2s_set_pin(I2S_NUM_0, &pins);
}

// Sintetiza uma nota quadrada suave com envelope (som "8-bit" de bichinho virtual)
static void tone_(float f0, float f1, int ms, float vol = 0.25f) {
  int n = RATE * ms / 1000; int16_t buf[128]; float ph = 0; size_t w;
  for (int i = 0; i < n; i += 128) {
    for (int j = 0; j < 128; j++) {
      float t = (float)(i + j) / n, f = f0 + (f1 - f0) * t;
      ph += f / RATE; if (ph > 1) ph -= 1;
      float env = t < 0.1f ? t * 10 : 1 - (t - 0.1f) / 0.9f;
      buf[j] = (ph < 0.5f ? 1 : -1) * env * vol * 32767;
    }
    i2s_write(I2S_NUM_0, buf, sizeof(buf), &w, portMAX_DELAY);
    jawFollow(min(1.0f, (float)i / n * 10) * (1 - (float)i / n));   // boca acompanha o envelope
  }
}

void soundPlay(Sfx s) {
  switch (s) {
    case Sfx::Hatch:  tone_(400, 800, 120); tone_(800, 1200, 120); tone_(1200, 1600, 200); break;
    case Sfx::Happy:  tone_(880, 880, 80); tone_(1320, 1320, 120); break;
    case Sfx::Eat:    for (int i = 0; i < 3; i++) tone_(300, 200, 70); break;
    case Sfx::Sad:    tone_(600, 300, 400); break;
    case Sfx::Sleep:  tone_(500, 350, 300, 0.12f); break;
    case Sfx::Hungry: tone_(700, 500, 150); tone_(700, 500, 150); break;
    default:          tone_(1000, 1000, 40); break;
  }
  i2s_zero_dma_buffer(I2S_NUM_0);
  jawFollow(0);
}

void soundNote(float f, int ms) { if (f <= 0) { delay(ms); return; } tone_(f, f, ms, 0.2f); }
