# Cinematic pass

1. Capture Home, Garage and a fixed rainy ford approach on the recovered baseline. Retain mobile GL Compatibility, existing four mesh assemblies, independent wheels, HDR panorama, instanced trees and adjustable shadow distance.
2. Add rain-sensitive paint and glazing, replace CPU particle boxes with GPU billboards and apply restrained contrast and fog scattering. Use a half-rate mirrored camera only for nearby water on the two highest tiers. Preserve the panorama fallback and disable the extra pass outside play.
3. Offer optional speed-dependent peripheral blur below the HUD. Keep sharp defaults. Avoid full volumetric ray marching, depth of field and screen-space ambient occlusion on the mobile renderer. Keep contact darkening and emissive lamp materials.
4. Exercise the 5 quality tiers, save migration, rain, reflective water and vehicle loading. Compare local frames. Require Android profiling before making performance claims.

## Implementation and verification

Rain now uses one GPU billboard per drop instead of a box per CPU particle. At Ultra, 700 streaks need 1,400 input triangles instead of 8,400. This is a geometry count, not a GPU time estimate. Wetness changes paint roughness and sky response. ACES tone mapping and directional fog run in the environment. A separate film shader on Medium and above tints highlights and shadows and applies optional radial speed blur before the driving controls. It does not use per-object velocity buffers. Blur defaults off. Schema 5 adds the setting and loads older save data with blur off.

The ford mirror renders every other frame at 288 pixels wide on High or 416 on Ultra. It operates near the river with a short far plane and excludes water and rain. Elsewhere the water uses the HDR panorama. No oblique clipping is applied, so inspect bank edges and lag when panning quickly. Rocks are grouped by 64 m cells and the 43 bridge boards share a MultiMesh. The physics colliders have not moved.

Run `godot --path game --resolution 960x540 --fixed-fps 60 --audio-driver Dummy --script res://tests/render.gd` with a display and an isolated XDG_DATA_HOME to reproduce the frames. The automated check exercises all tiers, schema 4 migration, blur persistence, the ford pass, vehicle changes and driving. Real-device validation must cover thermal throttling, touch input, rendering artifacts, wet trails and camera motion. Recheck appearance on Android before considering release.

## Local measurements

Godot 4.7.2 Compatibility on Mesa llvmpipe, 960 × 540, fixed simulation clock. Main viewport visible draw calls in sampled frames with the same camera script.

| Scene | Recovered baseline | Preview |
| --- | ---: | ---: |
| Home | 387 | 391 |
| Garage | 481 | 481 |
| Rainy ford, Ultra | 961 | 580 |

The ford main view dropped 381 calls (39.6%). Shadow passes, the extra mirror viewport, shader costs and device frame rates are outside these counts.
