# Rebuild recipes

The numbers and structure needed to rebuild the biggest effects without the original code. Why each exists, its cost and its bugs are in the catalogue: [swarm](catalog.md#particle-swarm-story), [game](catalog.md#beat-the-spread-a-one-button-trading-game), [scorecard](catalog.md#shareable-scorecard), [page wave](catalog-motion.md#page-change-wave), [arrivals](catalog-motion.md#arrival-system). The last three recipes, two from Studio and one from Exchange, link to their entries.

**How sure this is.** Values were copied from the source on 2026-12-25. These sketches were not built or watched in a browser. The wave generator was run in Node and matches the shipped polygons.

Contents: [Particle hero](#particle-hero) · [One-button game and card](#one-button-game-and-card) · [Page-change wave](#page-change-wave) · [Arrival system](#arrival-system) · [Breakable object](#breakable-object) · [One scene for every page](#one-scene-for-every-page) · [Row that sorts into a chart](#row-that-sorts-into-a-chart)

## Particle hero

### Page and renderer
- **Layers,** back to front: huge headline, then the canvas and the portrait `<img>`, then the copy. The canvas comes before the image in the page and both have the same z-index, so the plain image shows on top until the scene is ready.
- **Canvas:** `fixed; top: 0; width: 100%; height: 100lvh; pointer-events: none`, `aria-hidden`.
- **Start:** `Promise.all([import(scene), image.decode()])`. Start the scene, then set the image to `opacity: 0`. On any error leave the image. On unmount, dispose of everything and restore the image.
- **Renderer:** three.js, `alpha: true, antialias: false`, pixel ratio at most 2. Camera: 45 degrees, z = 7. So the canvas is `SPAN = 2 * 7 * tan(π/8)` units tall, and one CSS pixel is `SPAN / height` units.
- **Both materials:** no depth test or write, premultiplied `CustomBlending` (One, OneMinusSrcAlpha). `points.frustumCulled = false`.

### Points: 60,000, one buffer each
| Attribute | Holds |
|---|---|
| `position`, `aPhoto` | A random visible pixel of the portrait, and its colour |
| one `vec3` per shape | Where the dot rests in that shape |
| `aTone` (`vec4`) | Colour in each of the four shapes: 0, 1 or 2 picks one of three theme colours |
| `aSeed` | A random number from 0 to 1 |

Portrait sample: draw it 325 px wide on a canvas, keep pixels with alpha over 140, pick at random. `x = (column + rand)/w - .5`, `y = .5 - (row + rand)/h`, `z = (r+g+b) * .05`.

### Vertex shader
This adds the missing parts to the [catalogue sketch](catalog.md#particle-swarm-story). `a` to `d` are `stage(0.)` to `stage(3.)`.

```glsl
p = vec3(uFrame.xy + position.xy * uFrame.zw, position.z);     // the <img> box, in world units
// place() turns a shape by uYaw, scales it by uScale, and moves it to (uOffset, home, 0)
p = mix(p, place(surface), a); p = mix(p, place(shield), b);
p = mix(p, place(bowl), c);    p = mix(p, pond, d);            // the pond is not turned or scaled
float loose = a*(1.-a) + b*(1.-b) + c*(1.-c) + d*(1.-d);
vec3 drift = vec3(sin(aSeed*91.), cos(aSeed*57.), sin(aSeed*33.));
p += drift * loose * 2.4 * uScale + drift * uBurst * (.3 + aSeed*2.4);
gl_Position = projectionMatrix * mv;                           // mv = modelViewMatrix * vec4(p, 1.)
gl_Position.xy += (wake.xy*.3 + drift.xy*wake.z*.09) * max(a, uBurst) * gl_Position.w;
gl_PointSize = uSize * (.6 + aSeed*.9) / -mv.z;
```
```glsl
// fragment: uSolid .25 glows on dark, 1 paints on light
float k = uAlpha * smoothstep(.5, .2, length(gl_PointCoord - .5));
gl_FragColor = vec4(vColor * k, k * uSolid);                   // convert vColor to sRGB first
```

| Uniform | Wide (1024 px and up) | Narrow |
|---|---|---|
| `uSize` | `height * ratio * .026` | `height * ratio * .02` |
| `uOffset` | `min(2.5, aspect * 1.4)`, beside the text | 0 |
| `uScale` | 1 | `min(.62, aspect * .95, ((room - 48) * SPAN/height) / 3.6)`; `room` is the section's top padding (45svh) |
| `home`, per shape | 0 | `((height - room)/2 - section top) * SPAN/height`, kept within ±5, so the shape scrolls with its section |
| brightness | .6 dark, .85 light | the same x .6 |

- **Every frame:** yaw is `sin(t * .3) * .35`. Cap `dt` at 100 ms. A click on empty space sets `burst = 1`; it decays as `exp(-dt/420)` and `uBurst` eases to it over 70 ms.
- **Pond:** each dot bobs by `sin(x*1.7 + z*2 + t*.9) * .045`. On narrow screens shift the scene left by `2 * clamp(1.5 - aspect)` so the moon stays in view, and lift what is above the water by .45 of that.
- **Between sections with no shape:** ease the dots' alpha to 0 over 250 ms, then stop rendering and set `visibility: hidden`.
- **Portrait plane:** same box as the `<img>`. `dissolve = min(1, morph*2.5 + uBurst*3)`; dots fade in as `min(1, dissolve*2)`. The plane is cut away by noise as `dissolve` rises.

### Scroll to shape
1. Marks are the top of the page (shape 0) and the centre of each section (1 to 4). Find the two marks around the middle of the canvas, and `t`, how far between them it is.
2. `target = i - 1 + clamp((t - .15) / .65)`. On narrow screens the first step uses `(t - .05) / .4`.
3. Wide screens, first dissolve: `goal = target`. Otherwise, when `|target - goal| > .7`, `goal = round(target)`.
4. Run the spring from the catalogue towards `goal`. If the swarm is out of view, jump.
5. On load, start at `round(target)`. Under reduced motion, draw only that, on scroll and resize.

### Shapes
Each is a function that returns one random dot `{at: [x, y, z], tone}`.

| Shape | How a dot is placed |
|---|---|
| Market surface | One of 26 rows: x within ±2, z = (row/25 - .5) x 3.2. Every fifth row is the second colour. Shader: `y = sin(x*1.5 + t*.5)*.35 + sin(z*2.1 - t*.35 + x)*.3`, then tilt to `(y*.85 - z*.52, y*.52 + z*.85)` |
| Shield with tick | y from -1.9 to 1.6. Half width 1.5 above y = .3, then `1.5 * sqrt((y+1.9)/2.2)`. 30% on the tick (-.7,.05), (-.15,-.55), (.8,.7) at z = .3 with .16 of jitter; 32% on the outline; the rest fill two faces at z = ±.2 |
| Mended bowl | Radius `.45 + 1.35*sqrt(t)`, y = -1.1 + 1.9t, tilted .42 rad. 34% on seven random-walk cracks in the second colour, 12% on the rim, the rest on the surface |
| Pond | Water at y = -1.75. 28% on 34 rows of water, 18% on a moon (radius .72 at 2.9, 1.45, -2), 11% on its reflection, .3% fireflies, the rest on four lotuses with rings of 4, 6 and 8 petals. 60% of petal dots sit on the petal's edge |

## One-button game and card

### Rules
```js
gaussian = () => Math.sqrt(-2*Math.log(1-Math.random())) * Math.cos(2*Math.PI*Math.random());
next   = ({level, gap}) => ({ level: level + .45*gaussian(), gap: gap*(1-.03) + gaussian() });
prices = ({level, gap}) => [level + gap/2, level - gap/2];
profit = (entry, gap) => Math.abs(entry) - Math.sign(entry)*gap - 1;      // 1 point of cost per bet
ghost  = (entry, gap) => entry === null ? (Math.abs(gap) >= 6 ? gap : null)
                                        : (Math.sign(entry)*gap <= 3 ? null : entry);
```
- **Phases:** ready, lesson, playing, done. One button places a bet or cashes it in. Open bets close when time runs out.
- **Lesson,** 70 ms a tick: the gap starts at 1.5 and widens by .16 a tick, plus or minus .125. Past 8 it stops and waits for the bet. It then narrows by .16 to under 1, and waits for the cash-in. Then it names the idea.
- **Nudge the button** when a bet would be good (gap 6 or more) or a held bet is up by over 3.
- **Meter:** `gap / 12`, with a mark in the middle.
- **Saved in `localStorage`:** best score per speed, and whether the lesson was done.

### Drawing, in CSS pixels
- 80 ticks are visible. The newest sits at 70% of the width, or 62% under 640 px. `y = h/2 - (value - camera) * (h - 130)/13`.
- **Coil:** 12 zigzags, 38 px right of the head. `heat = min(1, gap/6)`. Half width is `13 - 9*heat`, line `5 - 2*heat`. It is ink, then gold past .55, then pink at 6 or more, where it also shakes by `sin(now/28 + i) * 1.6`.
- **Score pops:** rise 90 px in 1.6 s, `alpha = 1 - age²`, 64 px (44 px on phones).
- **Bets:** a solid line between the prices for yours, a dashed one for the ghost.

### Card
A 1200x630 canvas, always in the dark palette, redrawn as the name is typed. Baselines are given.

| Part | Where | Type |
|---|---|---|
| Background | `#120136`, plus a radial glow `#035aa6` at (1000, 80), radius 800 | |
| Chart of the round | Full width, y = 545 - share of range x 235. Fill `#fcbf1e26`, 4 px lines `#40bad5` and `#fcbf1e` | |
| Name, organisation | (64, 128), (66, 182), at most 640 wide | 800 76 px, 500 34 px |
| Verdict | (66, 244), or 194 without an organisation | 500 34 px |
| Score | Right edge 1136, y 200, at most 420 wide | 800 170 px |
| Number of trades | Right edge 1132, y 250 | 500 30 px |
| Game name, site | (64, 598); right edge 1136, y 598 | 500 26 px, 800 30 px |

Then `canvas.toBlob`, a `File` of type `image/png`, `navigator.canShare(data)`, and `share` or download as in the [catalogue](catalog.md#shareable-scorecard). Give the canvas `role="img"` and a label with the score. Say on the page that nothing is sent.

## Page-change wave

Next.js 16 and React 19. `ViewTransition` is imported from `react`. No config flag was set in the site this comes from, but the installed types lacked it, so it needed a short hand-written type declaration.

```tsx
useLayoutEffect(() => {                       // after the router scrolls, before the snapshot
  const root = document.documentElement;
  root.style.setProperty('--tide-y', `${scrollY}px`);
  root.toggleAttribute('data-tide-turn');
}, [pathname]);
return <ViewTransition key={pathname} enter="page-in" exit="page-out" default="none">
  <div>{children}</div>
</ViewTransition>;
```

### Wave edges
Write the four polygons with a script, so all have the same number of points and can blend.

```js
const wave = (mid, phase) => 'polygon(' + Array.from({ length: 29 }, (_, i) => {
  const x = i / 28, y = mid + 4 * Math.sin(4 * Math.PI * x + phase);
  return `${(x*100).toFixed(1)}% calc(${y.toFixed(1)}vh + var(--tide-y, 0px))`;
}).join(', ') + ', 100% 100%, 0 100%)';
```

| Keyframes | From | To | Time |
|---|---|---|---|
| `front` (the coloured band) | `wave(109, 0)` | `wave(-6, 1.5)` | 520 ms |
| `turn` (the new page) | `wave(130, 1.4)` | `wave(-6, 2.9)` | 640 ms |
| `sink` (the old page) | none | `translateY(-4vh)` | 640 ms |

### CSS
```css
::view-transition { pointer-events: none; }
::view-transition-old(.page-out) { animation: sink 640ms var(--swell) both; }
::view-transition-image-pair(.page-in) { animation: front 520ms var(--swell) both;
  background: linear-gradient(100deg, var(--light) 0 34%, var(--deep) 34.2% 61%, var(--light) 61.2%)
    0 var(--tide-y, 0px) / 100% 130vh no-repeat; }
::view-transition-new(.page-in) { background: #fff; animation: turn 640ms var(--swell) both; }

.site-header { view-transition-name: site-header; }            /* stays put, above the wave */
::view-transition-group(site-header) { animation: none; z-index: 100; }
::view-transition-old(site-header) { display: none; }
::view-transition-new(site-header) { animation: none; }

body > footer { view-transition-name: footer-a; view-transition-class: footer; }
:root[data-tide-turn] body > footer { view-transition-name: footer-b; }
::view-transition-group(.footer) { z-index: -1; }
::view-transition-old(.footer) { animation: sink 640ms var(--swell) both; }
::view-transition-new(.footer) { animation: fade-in 200ms linear 200ms both; }

::view-transition-group(.morph) { animation-duration: .6s; z-index: 50; }

@media (prefers-reduced-motion: reduce) {
  ::view-transition-group(*), ::view-transition-old(*), ::view-transition-new(*) {
    animation-duration: 0s !important; animation-delay: 0s !important; }
  ::view-transition-image-pair(*) { animation: none !important; background: none !important; }
}
```
- `--swell` is in the [motion tokens](catalog-motion.md#motion-tokens). `fade-in` goes from opacity 0.
- **Card icon to photo:** wrap both in `<ViewTransition name={sameName} share="morph" default="none">`. A name may appear only once per page.
- **Weak devices:** drop the band and the sink, and give the new page a 240 ms fade.

## Arrival system

Mark blocks with a class and mount one component in the layout. The script only sets `data-tide` to `wait`, then `in`.

```css
@media (prefers-reduced-motion: no-preference) {
  [data-tide='wait'] { opacity: 0; }
  [data-tide='wait']:focus-within { opacity: 1; }
  [data-tide='in'] { --at: calc(var(--n, 0) * 70ms + var(--rd, 0ms));
    animation: settle 450ms var(--ease) var(--at) backwards; }
}
@keyframes settle { from { opacity: 0; transform: translate(var(--rx, 0), var(--ry, 1.25rem)); } }
@media print { [data-tide] { opacity: 1 !important; } }
```

`--n` is the block's place among those arriving together, 5 at most. `--rd`, `--rx` and `--ry` are optional, per block. For children that follow each other, set `--k` to 0, 1, 2 and so on with `:nth-child()`, up to 6, and add `var(--k) * 70ms` to the delay.

**Script,** beyond the [catalogue sketch](catalog-motion.md#arrival-system):
1. Stop at once if motion is reduced or paused.
2. Measure every block before writing to any, so the page is laid out once.
3. Hide a block only if all of these hold:
   - its top is below 90% of the screen height
   - it can be reached: `top < scrollHeight - scrollY - innerHeight * .1`
   - it is not off to the right (`left < innerWidth`), as in a swipe row
   - it has a size, and is not inside another marked block
4. The main observer plays blocks sorted by top, then left, and stops watching each one.
5. A second observer with no margin catches blocks that never reach the line. If one is still waiting after 600 ms on screen, play it.
6. One MutationObserver handles blocks added later. They play at once if on screen.
7. Another watches the pause attribute. On pause, or when reduced motion turns on, remove `data-tide` everywhere.
8. Blocks marked "late", such as a chat, start only when 60% is visible. Their safety timeout is 2500 ms.

## Breakable object

From the [bowl](catalog.md#bowl-cut-into-shards), [press to break](catalog.md#press-to-break) and [shards carried home](catalog.md#shards-carried-home). Everything comes from `{seed, count, hit}`, so a break can be saved or shared.

### Cut
1. Write the object as `surface(x, y)` over the unit disc, for the inside and the outside. The middle is the foot, the edge is the rim.
2. Pick points with a seeded random. Reject a point closer to another than `gap = .16 + spread * distance to the hit`. `spread = .3 - .16 * |hit|²`, or .3 with no hit. Stop at `count` points or 4000 tries. Never let `gap` depend on `count`.
3. Clip the disc (180 corners) by the half-planes between the points. Remember which neighbour made each edge.
4. Resample each outline every .018, then bend it with one shared noise warp: .085 at frequency 2.6, .02 at 11, .007 at 34. Fade the warp to zero at the rim with `1 - r^8`. Shared edges get the same bend, so pieces fit.
5. Build each piece from 16 rings of the outline, shrunk towards its point, on both skins. Join the skins with a rounded lip at the rim and a rough face at each crack.
6. Make every fifth outline point a link between the two neighbours. The gold threads hang on these.
7. Keep the real number of pieces as `count`. Run it in a worker and transfer the arrays.

### Move
| Moment | Spring stiffness K | Damping |
|---|---|---|
| Floating apart | 4 right after a burst, 16 after 1.3 s, times .7 to 1.4 per piece | .8 |
| In the hand | 210 / (.75 + .35 x lag) | .82 |
| Sent home | 46 | .75 |
| Seated | 240 | .55 |

```js
const D = 2 * Math.sqrt(K) * damp;                    // the same step for place and turn
v += ((goal - x) * K - v * D) * dt;  x += v * dt;     // dt capped at 33 ms
const reach = (start) => Math.min(.35, start * .5);   // how near home it seats; start: the furthest it was carried
```

- **Burst:** speed `(1.7 + 2.6 * exp(-.9 * distance to the blow))`, away from the blow and outwards, plus the push of the finger. Gravity 1.4, floor bounce .3. Multiply `dt` by `slow(t)` from the catalogue. After .86 s hand over to the springs.
- **Seat** when a homing piece is within .055. Push the neighbours by .05 and light the shared seam.
- **Last pieces at the back:** if the nearest open one is over 1.45 rad from the front, turn the object at 1.3 rad a second until it is under .9. Wait 1.5 s after the visitor turned it themselves.
- **Always add** one button that breaks and mends, and a jump to the end state for reduced motion.

## One scene for every page

From the [scene behind every page](catalog.md#one-scene-behind-every-page). Next.js shown; any layout that survives navigation works.

1. **Canvas in the root layout,** `fixed`, `100lvh`, `aria-hidden`, behind `main`. A still picture sits under it. The canvas is transparent until the world says it is ready, and the still layer is then not drawn. [Resize just before a draw](techniques.md#73-resize-a-canvas-just-before-you-draw).
2. **Start late:** after the first paint, ask a spare canvas for `webgl2` and release it. Only then `import()` the engine. Compile the shaders, draw one frame, then set `html[data-live]`.
3. **Sections name a stop:** `<section data-stop="work">`. On each path change, read the list and pass it on.
4. **Position:** `at` is the index of the section whose middle is nearest above the screen's middle, plus the share of the way to the next middle. With a single section it runs from 0 to 1 down the page.
5. **A stop is plain data,** kept free of three.js so the page can import it: `eye`, `look`, `spin`, `apart`, `gold`, `shift` (share of the screen, desktop then phone), `back` (distance on phones), `room`.
6. **Blend** two stops with 15% of rest at each end and a smoothstep. Then chase that pose at `1 - exp(-5 dt)`. A page change just sets a new goal.
7. **Pointer events** go on the window. Ignore controls and the words themselves; everything else may touch the scene. [Claim a finger late](techniques.md#72-claim-a-finger-only-when-it-means-it), so swipes still scroll.
8. **Loop rule:** run only if not paused, not hidden and not reduced motion. Otherwise a `redraw()` that joins many calls into one frame.
9. **Clean up** geometry, materials, targets, passes and listeners in `destroy()`, for a lost context.

## Row that sorts into a chart

From the [row that sorts itself into the order book](catalog.md#row-that-sorts-itself-into-the-order-book). Plain SVG and CSS transforms; React only sets positions. All positions are pixels from the ground line, up is negative.

### Layout
1. **Stage:** measure it with a `ResizeObserver` and draw in the same task. Turn transitions off until 80 ms after the first measurement, so the first picture does not fly in.
2. **Row:** `pitch = width / members`, figure `min(.66 * pitch, 66)` wide, `x = left + pitch * (i + .5)`.
3. **Scale:** units per storey are fixed. Room is made for 2, 3, 4, 6, 8, 11, 15, 20, 28, 40, 60 or 90 storeys, the first that fits the day's tallest. So the scale jumps rarely.
4. **Chart axis:** one plot per price step, empty ones included. Round the ends out to a multiple of 5, show at least 10 steps, and at most 40 (25 on phones) around the middle of the gap. Keep 96 px at the right (58 on phones) for a visitor with no order.
5. **Blocks:** `min(.74 * pitch, 54)` wide, in 84% of the free height. The rest is for the arc of a trade.
6. **Price labels:** name every 1st, 2nd, 5th or 10th step, the first that leaves about 7 px per character.

### Order of layers
Sky, members, blocks, all clipped at the ground line. Then the road, labels, the visitor's figure, the links and the canvas. Members and blocks can so sink out of sight without fading.

### Timing
| Stage | What | Duration | Starts |
|---|---|---|---|
| 1 | Members sink, `cubic-bezier(.5,0,.9,.5)` | 240 ms | `rank * 60` ms; rank is the distance from the visitor, 0 to 1 |
| 2 | The visitor walks, `cubic-bezier(.65,0,.35,1)` | 400 ms | 300 ms |
| 2 | Price ticks draw, left to right | 160 ms | 300 ms, plus up to 240 |
| 3 | Blocks rise, `cubic-bezier(.2,.8,.2,1)` | 320 ms | 700 ms, plus `rank * 180`; rank 0 is the best price |

Back is the same with the roles swapped. Trees and labels return at 850 ms.

```css
.scene[data-moving="true"][data-book="true"] .block {   /* data-moving is set for 1300 ms */
  transition: transform 320ms var(--ease-out); transition-delay: calc(700ms + var(--rank) * 180ms); }
```

- **Two sets of timings:** the slow, delayed ones apply only while `data-moving` is set. A later change of one order uses a plain 450 ms.
- **Blocks slide up out of the ground** at full length, so their windows never stretch.
- **The walk:** a Web Animation on an inner group, 420 ms, three steps of 5 px and up to 3 degrees of lean. Skip it for moves under 12 px.
- **Interrupting:** CSS transitions turn round from where they are, so a quick change of screen needs no code (judgement, not tested).
- **Reduced motion:** no transition on `transform`; opacity fades in 150 ms at most.
