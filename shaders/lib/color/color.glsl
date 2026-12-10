#ifndef LIB_COLOR
#define LIB_COLOR
vec3 srgbToLinear(vec3 c) {
  return pow(c, vec3(2.2));
}
vec3 linearToSrgb(vec3 c) {
  return pow(c, vec3(1.0 / 2.2));
}

vec4 linearToSrgb(vec4 c) {
  return vec4(linearToSrgb(c.rgb), c.a);
}
vec4 srgbToLinear(vec4 c) {
  return vec4(srgbToLinear(c.rgb), c.a);
}

float srgbToLinear(float c) {
  return pow(c, 2.2);
}
float linearToSrgb(float c) {
  return pow(c, 1.0 / 2.2);
}

#endif
