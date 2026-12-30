<p align="center">
  <img src=".github/assets/Aerisyn-Shaders.png" alt="Aerisyn Banner">
</p>

**Aerisyn** is a Minecraft shader focused on atmosphere first. It draws from the soft, painted skies and quiet starlit nights of anime cinema, especially the emotional twilight and comet-filled scenes of ***Kimi no Na Wa***.

The goal is simple : a dreamlike look that still runs well on modest hardware. Clean sky gradients, layered and volumetric clouds, balanced lighting, and a night that feels alive without heavy post-processing.

## Atmosphere

Sky color transitions are smooth from day through golden hour into deep twilight. Clouds sit in soft layers with optional volumetric detail. Horizon haze stays light so the world never feels washed out.

At night the sky supports two comet styles. Classic falling comets keep a calm presence. A rarer animated comet uses the distinctive cyan-to-magenta trail inspired by the film. Soft aurora can appear as a slow, shifting glow that stays in the background rather than competing with the stars.

## Nighttime Glow

Every particle receives a clear emissive response after dark. Sparks, dust, rain, fire, and ambient effects become small beacons without overexposing the scene. Controlled bloom supports the effect so the glow reads cleanly at a distance.

## Lighting and Materials

Version 1.3.0 improves dark-to-light balance across structures, objects, and terrain. Ambient fill lifts shadowed areas just enough to keep builds readable. Soft directional shadows and ambient occlusion add depth without muddy blacks. Exposure and tonemapping are tuned so midtones stay clear from day through night.

Supported features include :

- PBR (labPBR / oldPBR) when resource packs provide maps
- Atmospheric scattering
- Volumetric clouds and fog
- Soft directional shadows and ambient occlusion
- Planar reflection with screen-space reflection fallback
- Water caustics and Fresnel response
- Emissive bloom

All of the heavier effects scale with quality profiles so lower-end systems can keep the atmosphere while dropping cost elsewhere.

## Performance

Aerisyn ships with clear profiles. Low and Medium target integrated graphics and older laptops. Higher profiles unlock full volumetric detail, stronger reflections, and richer aurora. The pack is designed so the core look remains intact even when expensive passes are reduced.

## Compatibility

- [**Iris Shaders**](https://modrinth.com/mod/iris) (Recommended)
- [**OptiFine**](https://optifine.net/)
- Minecraft **1.16.x** through **26.4**

Client-side only. Drop the pack into your shaderpacks folder and select it.

## Identity

**Aerisyn** is not trying to be the most realistic or the most feature-dense shader available. It is built around a specific mood: painted dusk, quiet nights, soft motion in the sky, and particles that still glow when the world goes dark.

## Authors and License

- Authors : **XzeelArcadia** and **Lumistra Labs**  
- License : [**GNU General Public License v3.0 (GPL-3.0)**](LICENSE)
- Inspiration : [**Kimi no Na wa.**](https://kiminona.com/) **by Makoto Shinkai**
