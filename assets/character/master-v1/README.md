# NOVA — master astronaut identity, version 1

This is the definitive visual reference set requested for NOVA. `01-front.png` is the canonical identity anchor; the other six images were generated using that exact image as their character reference. These are coordinated views, expressions and poses of one model, not alternative designs.

## Deliverables

| File | Content |
| --- | --- |
| 01-front.png | Full-body front view, relaxed neutral A-pose |
| 02-three-quarter.png | Full-body three-quarter view |
| 03-side.png | Full-body side profile |
| 04-back.png | Full-body rear view and compact backpack |
| 05-expressions.png | Six helmet/face expressions, three columns by two rows |
| 06-poses.png | Six full-body poses, three columns by two rows |
| 07-rigging-reference.png | Clean front-facing A-pose with separated limbs and subdued reflections |

Expression reading order: top row happy, thinking, sleepy; bottom row surprised, excited, focused.

Pose reading order: top row idle floating, working, waving; bottom row walking, celebrating, resting.

All images use a neutral light studio background, with no captions, logos, watermarks or application UI. The working pose includes a minimal desk/keyboard as its activity prop.

## Identity invariants

- Large softly rounded pearl-white helmet with a broad purple crown insert, thick white lens rim and symmetric circular purple side modules.
- Dark smoked transparent visor framing the same cyan oval irises, dark pupils, bright white catchlights, thin cyan brows and small cyan mouth. Eyelids, gaze and mouth shape change with expression.
- The front reference establishes the compact body and oversized head proportions. Match its silhouette when constructing geometry or animation layers rather than treating individual renders as measured orthographic engineering drawings.
- White woven-texture spacesuit with purple side panels, shoulder straps, wrist cuffs, waist band and ankle cuffs.
- One circular cyan chest core with a purple bezel; do not introduce additional chest-core shapes.
- Rounded white gloves and white astronaut boots with purple soles.
- Compact pearl-white/purple life-support pack, with shoulder connections consistent with the turnaround views.
- Premium stylized 3D appearance with soft studio illumination, satin shell surfaces and restrained emissive cyan.

## Rigging handoff

Use `07-rigging-reference.png` as the front-facing tracing and layer-construction guide. Use the turnaround images to resolve volume and hidden surfaces, the expression sheet to define facial shapes, and the pose sheet to establish motion key poses.

Suggested layer groups: backpack; helmet rear shell; left/right ear modules; face interior; independent eyes/pupils/catchlights/eyelids/brows/mouth; visor reflection and front rim; torso; chest-core bezel and emission; upper arms; forearms/cuffs; gloves; waist/hips; upper legs; lower legs; ankle cuffs; boots; shadow.

The supplied PNGs are visual references. They do not contain an editable mesh, separated vector layers, bones, a `.riv` file or a finished animation. A rig artist still needs to author those layers and transitions. Preserve the current procedural in-app renderer until a real animation asset has been prepared and verified; do not replace it with a floating static picture and call that a complete rig.

## Provenance and reproducibility

Generated with the built-in image-generation tool. The first image was generated from the user's character brief; every subsequent image used that canonical front render as its identity reference. The exact prompt set is in `prompts.json`. Original generated outputs were retained; workspace files are unchanged copies. `manifest.json` records file dimensions and SHA-256 hashes.
