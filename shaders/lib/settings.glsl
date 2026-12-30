#ifndef AERISYN_SETTINGS
#define AERISYN_SETTINGS

#define AMBIENT_FILL 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define SHADOW_DENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define STRUCTURE_LIGHT 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define OBJECT_LIGHT 1.0 // [0.75 0.9 1.0 1.15 1.3]
#define SUN_BRIGHTNESS 1.0 // [0.75 0.9 1.0 1.1 1.25]
#define NIGHT_BRIGHTNESS 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define BLOCK_LIGHT 1.0 // [0.75 0.9 1.0 1.15 1.3]

#define ATMOSPHERE_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25]
#define HAZE_DENSITY 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5 2.0]
#define TWILIGHT_INTENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define COLOR_WARMTH 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]

#define CLOUDS
#define CLOUD_STEPS 8 // [0 8 14 24]
#define CLOUD_DENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define CLOUD_OPACITY 1.0 // [0.4 0.55 0.7 0.85 1.0]
#define CLOUD_SPEED 1.0 // [0.0 0.5 1.0 1.5 2.0]

#define STARS
#define STAR_BRIGHTNESS 1.0 // [0.5 0.75 1.0 1.25 1.5]

#define CLASSIC_COMETS
#define COMET_DENSITY 1 // [1 2 3]
#define COMET_TRAIL 0.8 // [0.4 0.6 0.8 1.0 1.3]

#define ICONIC_COMET
#define ICONIC_DETAIL
#define ICONIC_FREQUENCY 2 // [1 2 3 4]
#define ICONIC_TRAIL_LENGTH 1.0 // [0.6 0.8 1.0 1.2]
#define ICONIC_TRAIL_INTENSITY 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define ICONIC_GLOW 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define ICONIC_AZIMUTH 270 // [0 45 90 135 180 225 270 315]

#define AURORA
#define AURORA_STEPS 8 // [8 14 22]
#define AURORA_BRIGHTNESS 1.0 // [0.5 0.75 1.0 1.25 1.5]
#define AURORA_SPEED 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define AURORA_COLOR 1 // [0 1 2]

#define PARTICLE_GLOW
#define GLOW_STRENGTH 1.5 // [0.5 0.75 1.0 1.25 1.5 1.75 2.0]
#define BLOCK_GLOW
#define BLOOM
#define BLOOM_STRENGTH 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]

#define SHADOWS
#define SHADOW_SAMPLES 4 // [4 8 12]
#define SHADOW_SOFTNESS 1.0 // [0.5 1.0 1.5 2.0 3.0]
//#define SSAO
#define AO_SAMPLES 8 // [4 8 12]
#define AO_STRENGTH 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define RIM_LIGHT

#define PBR
#define PBR_FORMAT 0 // [0 1]
#define WATER_REFLECTIONS
#define SSR_STEPS 16 // [0 16 32]
#define CAUSTICS

//#define VOLUMETRIC_FOG
#define FOG_STEPS 6 // [6 8 14]
#define FOG_STRENGTH 1.0 // [0.5 0.75 1.0 1.25 1.5]

#define EXPOSURE 1.0 // [0.8 0.9 1.0 1.1 1.2]
#define VIGNETTE_STRENGTH 0.1 // [0.0 0.1 0.2 0.3 0.4]
#define SHARPEN 0.0 // [0.0 0.2 0.4 0.6]
#define STYLE 0 // [0 1 2]
#define TONEMAP 1 // [0 1 2]
#define SATURATION 1.0 // [0.8 0.9 1.0 1.1 1.2]
#define CONTRAST 1.0 // [0.9 0.95 1.0 1.05 1.1]
#define FXAA

#define INFO_NAME 0 // [0]
#define INFO_BUILD 0 // [0]
#define INFO_CODE 0 // [0]
#define INFO_DATE 0 // [0]
#define INFO_AUTHOR 0 // [0]
#define INFO_LOW 0 // [0]
#define INFO_MEDIUM 0 // [0]
#define INFO_HIGH 0 // [0]
#define INFO_ULTRA 0 // [0]
#define INFO_PAINTED 0 // [0]
#define INFO_VIVID 0 // [0]
#define INFO_SOFT 0 // [0]
#define INFO_CLOUD_COST 0 // [0]
#define INFO_LIGHT_COST 0 // [0]
#define INFO_WATER_COST 0 // [0]
#define INFO_POST_COST 0 // [0]
#define INFO_CREATOR 0 // [0]
#define INFO_INSPIRATION 0 // [0]
#define INFO_PLATFORM 0 // [0]

const int shadowMapResolution = 1024; // [1024 1536 2048 3072]
const float shadowDistance = 96.0; // [64.0 96.0 128.0]
const float sunPathRotation = -30.0;

#ifdef CLOUDS
#endif
#ifdef STARS
#endif
#ifdef CLASSIC_COMETS
#endif
#ifdef ICONIC_COMET
#endif
#ifdef ICONIC_DETAIL
#endif
#ifdef AURORA
#endif
#ifdef PARTICLE_GLOW
#endif
#ifdef BLOCK_GLOW
#endif
#ifdef BLOOM
#endif
#ifdef SHADOWS
#endif
#ifdef SSAO
#endif
#ifdef RIM_LIGHT
#endif
#ifdef PBR
#endif
#ifdef WATER_REFLECTIONS
#endif
#ifdef CAUSTICS
#endif
#ifdef VOLUMETRIC_FOG
#endif
#ifdef FXAA
#endif

#endif
