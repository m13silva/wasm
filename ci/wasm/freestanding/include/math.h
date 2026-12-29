#pragma once
#define isnan(x) __builtin_isnan(x)
#define isinf(x) __builtin_isinf(x)
#define isfinite(x) __builtin_isfinite(x)
#define NAN __builtin_nanf("")
#define INFINITY __builtin_inff()
float sqrtf(float);
double sqrt(double);
float fabsf(float);
double fabs(double);
float fminf(float, float);
float fmaxf(float, float);
float floorf(float);
float ceilf(float);
float roundf(float);
float sinf(float);
float cosf(float);
float atan2f(float, float);
float powf(float, float);
float expf(float);
float logf(float);
float fmodf(float, float);
