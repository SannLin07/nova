# Approved NOVA runtime artwork, version 1

Derived with OpenAI image generation from `../master-v1/01-front.png`. The exact generation prompts are in `prompts.json`. Original master images are unmodified. The two PNGs have transparent alpha and preserve the pearl-white, violet and cyan identity. This is a native Flutter 2.5D puppet, not a 3D mesh or Rive asset.

## Files

- `helmet.png`: front-facing helmet with a blank smoked visor. Eyes, brows and mouth are drawn and animated independently at runtime.
- `body-atlas.png`: sixteen detached suit pieces in a 4 × 4 grid. Row 1 is torso/hips/backpack/collar; row 2 is paired upper arms/forearms; row 3 is paired thighs/lower legs with boots; row 4 is paired relaxed gloves/open palms.
- `rig.json`: seventeen named source rectangles in original pixel coordinates, including helmet. Upper arms and thighs select their upper segments so elbow/knee joints can rotate independently.

No image pixels were programmatically edited. The runtime selects atlas rectangles with Canvas.drawImageRect. Both immutable decoded textures are shared across character instances for the application lifetime; failed loads expose a retry control and can be retried.

## Runtime contract

`NovaCharacter` renders a 320 × 360 internal artboard into configurable widget bounds. `NovaRigPose` owns independent shoulder, elbow, hip, knee, head and torso angles. Idle breathing/hover, wave, thinking, focus typing, celebration, rest, encouragement and walking use the same layers and joints. Spring transitions capture the current pose before accepting another state.

`NovaExpression` supports happy, thinking, sleepy, surprised, excited and focused. Live cyan irises, pupils/catchlights, eyebrows and mouth blend independently from body poses. Pointer gaze eases toward the cursor; a short blink repeats during ambient motion. Focus adds a holographic typing surface. Celebration particles replay only for a changed reward event ID or entry into a reward mood.

App/system reduced motion, TickerMode and app background state stop continuous tickers and particles while retaining a readable static pose. The motion preference is also passed through the app MediaQuery. Universe previews do not award XP. Greeting triggers an existing short semantic reaction and returns to the latest persistent activity.

Side/back views remain master references; this front-facing runtime does not simulate a full 3D turnaround. No new animation package, platform service, backend field or save migration is required.

The motion roadmap adds look-around, paused and sleeping semantic states to the same rig. Sleep closes the eyes and slows ambient body movement. Focus/rest energy changes core brightness through a radial gradient, and suit previews blend hue/tint independently from pose transitions. `MotionTokens` centralizes shared durations; no Rive file or extra character artwork is introduced.
