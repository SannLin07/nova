# NOVA character assets

Current app behavior: faces follow the semantic activity and short action reactions automatically. Universe no longer exposes manual move/expression selectors. `CharacterConfiguration.expression` carries a temporary discovery/customization expression; expiry or a critical focus/rest action clears it and restores the real activity.

The definitive production visual identity is now in [master-v1/README.md](master-v1/README.md). It includes a canonical front reference, three-quarter/side/back views, six expressions, six activity poses and a clean rigging reference. The seven image files, prompts and manifest are packaged in `NOVA-Master-Character-v1.zip`.

The app now uses transparent artwork derived from the approved front view, with a native Flutter 2.5D rig. See [runtime-v1/README.md](runtime-v1/README.md) for the asset map and motion contract. This replaces the former procedural astronaut artwork. Editable 3D geometry and an authored Rive file remain separate deliverables.

## Runtime renderer and animation contract

Runtime proportions use a 320×360 artboard. Keep the same body, helmet, face, palette and materials in every pose. The renderer articulates separate raster head, torso, arms, gloves and legs, with live facial geometry, hologram and particles. Only the two runtime textures and rig map are bundled; the master sheets and ZIP remain design references.

| Production deliverable | Status |
| --- | --- |
| Front/master visual identity | Delivered in master-v1 and used by the layered runtime |
| Idle, happy, working, celebration, thinking, tired, encouraging, walking | Articulated Flutter implementation with spring transitions |
| Happy, thinking, sleepy, surprised, excited and focused faces | Live facial geometry, blinking and pointer gaze |
| Side, back and three-quarter references | Delivered in master-v1 as generated visual references |
| Transparent animation layers | Delivered helmet and sixteen suit parts in runtime-v1 |
| Blender/3D source | Missing |
| Licensed authored Rive rig | Missing |
| Decorative Lottie files | Not added; procedural effects currently used |

## Proposed Rive contract — not verified against an asset

Artboard `Nova`; state machine `NovaController`.
- `characterState`: number, mapping idle=0/happy=1/thinking=2/working=3/celebrating=4/tired=5/encouraging=6/walking=7.
- `isFloating`: boolean.
- `energyLevel`: number in [0,1].
- `celebrationTrigger`: trigger consumed once per distinct event ID.
- `isReducedMotion`: boolean; settle into readable static pose, suppress particles.

Screens request semantic states through CharacterController. The current Flutter renderer uses those states directly. Validate artboard/input types, missing-state fallback, disposal, asset version, authorship/license and supported runtime versions before adding a real Rive asset; never silently claim Rive loaded.
