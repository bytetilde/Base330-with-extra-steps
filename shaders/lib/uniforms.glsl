#ifndef LIB_UNIFORMS
#define LIB_UNIFORMS

#include "/lib/buffers.glsl"

uniform sampler2D lightmap;
uniform sampler2D mclightmap;
uniform sampler2D gtexture;
uniform sampler2D normals;
uniform sampler2D specular;

uniform sampler3D blueNoiseTex;

uniform float alphaTestRef = 0.1;
uniform vec4 entityColor;

uniform int renderStage;

uniform float viewHeight;
uniform float viewWidth;

uniform float near;
uniform float far;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;

uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

uniform vec3 fogColor;
uniform vec3 skyColor;

const float PI = 3.141592653589793;
const float INVPI = 0.3183098861837907;

#endif
