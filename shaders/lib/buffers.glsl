#ifndef LIB_BUFFERS
#define LIB_BUFFERS
// generated file

/*
const int colortex0Format = RGBA16F;
const bool colortex0Clear = true;
*/
uniform sampler2D colortex0;
#define colortexColor colortex0
/*
const int colortex1Format = RGBA;
const bool colortex1Clear = true;
*/
uniform sampler2D colortex1;
#define colortexNormalData colortex1
/*
const int colortex2Format = RGBA;
const bool colortex2Clear = true;
*/
uniform sampler2D colortex2;
#define colortexLightData colortex2

#if defined(FSH) && defined(PROGRAM_GBUFFERS_ARMOR_GLINT)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_BASIC)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_BEACONBEAM)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_BLOCK)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_BLOCK_TRANSLUCENT)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_CLOUDS)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_ENTITIES)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_ENTITIES_TRANSLUCENT)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_HAND)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_HAND_WATER)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_SKYBASIC)
/* RENDERTARGETS: 0,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_SKYTEXTURED)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_SPIDEREYES)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_TERRAIN)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_TEXTURED)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_TEXTURED_LIT)
/* RENDERTARGETS: 0,1,2 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_WATER)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_GBUFFERS_WEATHER)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_DEFERRED)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_COMPOSITE)
/* RENDERTARGETS: 0 */
#endif
#if defined(FSH) && defined(PROGRAM_FINAL)
/* RENDERTARGETS: 0 */
#endif
#endif
