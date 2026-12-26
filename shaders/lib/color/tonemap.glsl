#ifndef LIB_COLOR_TONEMAP
#define LIB_COLOR_TONEMAP
#include "/lib/color/color.glsl"

vec3 tonemapReinhard(vec3 color) {
  color = max(color, 0.0);
  return color / (1.0 + color);
}

vec3 tonemapExponential(vec3 color) {
  return 1.0 - exp(-max(color, 0.0));
}

vec3 tonemapTanh(vec3 color) {
  return tanh(clamp(color, 0.0, 20.0));
}

vec3 tonemapHejl(vec3 color) {
  vec3 x = clamp(color - 0.004, 0.0, 1e10);
  return srgbToLinear((x * (6.2 * x + 0.5)) / (x * (6.2 * x + 1.7) + 0.06));
}

vec3 tonemapHable(vec3 color) {
  const float A = 0.15;
  const float B = 0.50;
  const float C = 0.10;
  const float D = 0.20;
  const float E = 0.02;
  const float F = 0.30;
  const float W = 11.2;
  vec3 x = 2.0 * clamp(color, 0.0, W * 0.5);
  vec3 mapped = (x * (A * (1.0 - E / F) * x + B * (C - E / F))) / (x * (A * x + B) + D * F);
  const float white = (W * (A * (1.0 - E / F) * W + B * (C - E / F))) / (W * (A * W + B) + D * F);
  return clamp(mapped / white, 0.0, 1.0);
}

vec3 tonemapLottes(vec3 color) {
  const float a = 1.6;
  const float d = 0.977;
  const float b = 1.0730397117173704;
  const float c = 0.16741993817791725;
  vec3 x = clamp(color, 0.0, 8.0);
  vec3 mapped = pow(x, vec3(a)) / (b * pow(x, vec3(a * d)) + c);
  return clamp(mapped, 0.0, 1.0);
}

vec3 tonemapUchimura(vec3 color) {
  const float P = 1.0;
  const float m = 0.22;
  const float c = 1.33;
  const float shoulderStart = m + (P - m) * 0.4;
  const float shoulderWidth = P - shoulderStart;
  vec3 x = max(color, 0.0);
  vec3 toe = m * pow(min(x, m) / m, vec3(c));
  vec3 toeBlend = smoothstep(0.0, m, x);
  vec3 low = mix(toe, min(x, shoulderStart), toeBlend);
  vec3 shoulder = P - shoulderWidth * exp(-max(x - shoulderStart, 0.0) / shoulderWidth);
  vec3 mapped = mix(low, shoulder, step(shoulderStart, x));
  return clamp(mapped, 0.0, 1.0);
}

// Stephen Hill fit 
// MIT: licenses/BakingLab-MIT.txt
vec3 tonemapACES(vec3 color) {
  const mat3 inputMatrix =
    mat3(0.59719, 0.07600, 0.02840, 0.35458, 0.90834, 0.13383, 0.04823, 0.01566, 0.83777);
  const mat3 outputMatrix =
    mat3(1.60475, -0.10208, -0.00327, -0.53108, 1.10813, -0.07276, -0.07367, -0.00605, 1.07602);
  vec3 x = inputMatrix * clamp(color, 0.0, 1e10);
  vec3 mapped = (x * (x + 0.0245786) - 0.000090537) / (x * (0.983729 * x + 0.4329510) + 0.238081);
  return clamp(outputMatrix * mapped, 0.0, 1.0);
}

// default look approximation 
// MIT: licenses/threejs-MIT.txt
vec3 tonemapAgX(vec3 color) {
  const mat3 toRec2020 =
    mat3(0.6274, 0.0691, 0.0164, 0.3293, 0.9195, 0.0880, 0.0433, 0.0113, 0.8956);
  const mat3 toRec709 =
    mat3(1.6605, -0.1246, -0.0182, -0.5876, 1.1329, -0.1006, -0.0728, -0.0083, 1.1187);
  const mat3 inset = mat3(0.856627153315983, 0.137318972929847, 0.111898212999950,
                          0.095121240538159, 0.761241990602591, 0.076799418603190,
                          0.048251606145858, 0.101439036467562, 0.811302368396859);
  const mat3 outset = mat3(1.127100581814437, -0.141329763498438, -0.141329763498438,
                           -0.110606643096603, 1.157823702216272, -0.110606643096603,
                           -0.016493938717835, -0.016493938717835, 1.251936406595041);
  const float minEv = -12.47393;
  const float maxEv = 4.026069;
  vec3 x = inset * (toRec2020 * clamp(color, 0.0, 1e10));
  x = clamp((log2(max(x, 1e-10)) - minEv) / (maxEv - minEv), 0.0, 1.0);
  x = (((((15.5 * x - 40.14) * x + 31.96) * x - 6.868) * x + 0.4298) * x + 0.1191) * x - 0.00232;
  x = pow(max(outset * x, 0.0), vec3(2.2));
  x = toRec709 * x;
  return clamp(x, 0.0, 1.0);
}

// Khronos PBR Neutral, Copyright 2024 The Khronos Group Inc.
// Apache-2.0: licenses/Apache-2.0.txt
// modified to clamp input and output
vec3 tonemapPBRNeutral(vec3 color) {
  const float startCompression = 0.8 - 0.04;
  const float desaturation = 0.15;
  color = max(color, 0.0);
  float x = min(color.r, min(color.g, color.b));
  float offset = x < 0.08 ? x * (1.0 - 6.25 * x) : 0.04;
  color -= offset;
  float peak = max(color.r, max(color.g, color.b));
  if(peak < startCompression) return color;
  const float d = 1.0 - startCompression;
  float newPeak = 1.0 - d * d / (peak + d - startCompression);
  color = (color / peak) * newPeak;
  float g = 1.0 - 1.0 / (1.0 + desaturation * (peak - newPeak));
  color = mix(color, vec3(newPeak), g);
  return clamp(color, 0.0, 1.0);
}

#endif
