# Mossgate visual comparison

Both columns use Godot 4.8 stable in GL Compatibility on Mesa llvmpipe at 960 × 540. The loading previews use the same simulated 68% checkpoint for comparison. The remaining captures use a fresh profile with Mica. Startup was separately exercised with the real loader.

| Screen | 0.8.0 | 0.9.0 |
| --- | --- | --- |
| Loading | ![Previous title](loading-before.png) | ![Mossgate dawn](loading.png) |
| Home | ![Previous home](home-before.png) | ![Vehicle showcase](home.png) |
| Map | ![Previous map](map-before.png) | ![Interactive atlas](map.png) |
| Garage | ![Previous garage](garage-before.png) | ![Vehicle inspection](garage.png) |
| Drive | ![Previous HUD](drive-before.png) | ![Live instruments](drive.png) |

The viewport reported 320 → 293 visible draw calls on Home, 380 → 380 on Map, 172 → 172 in Garage and 380 → 380 on Drive. The home camera angle and visibility changed, so the difference cannot be attributed to a specific optimization. These single frames give no evidence of sustained phone performance. The map still renders the world behind its opaque UI.
