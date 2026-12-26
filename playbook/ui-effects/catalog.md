# Built effects, part 1: scenes, pointer, characters, sound

Every effect of these kinds that my sites already have. Part 2, [catalog-motion.md](catalog-motion.md), covers arrivals, scroll, page changes, controls and demos. [recipes.md](recipes.md) has the numbers to rebuild the biggest ones.

**How sure this is.** Written on 2026-12-25 from the source code, commits and code comments. Nobody watched the effects while writing this, so every "Sees" line is read from code. Browser, phone and Safari behaviour, frame rates and sound quality are not verified unless a line says so. **Studio** was added later the same day, from a working copy that was still being edited. For it I also saw five still screenshots and used its builders' test notes (headless Chrome on one Mac): no real phone, Safari or Firefox. **Exchange** was added last, from source and from its test notes (headless Chrome on one Mac, imitated phones). Nobody watched it in a browser while writing this. Each of its fixes was confirmed on its own case, some only by reading the code; the demo was not tested again as a whole. Nobody tried a real phone, Safari, Firefox or a screen reader.

| Name used here | Site | Stack |
|---|---|---|
| **Portfolio** | [yashsarang.com](https://yashsarang.com). Paths are under `app/` in its repo | Next.js 15, React 19, Tailwind 4, three.js 0.188, no animation library |
| **Insurer** | An insurance company website. Private repo. Whether the version read here is live is not verified | Next.js, plain CSS motion, no animation library |
| **Startup** | My startup's marketing site. Private repo | Next.js, React, the `motion` library |
| **Studio** | My software studio's site. Private repo. Not live when this was written. Paths are under `src/` | Next.js 16, React 19, three.js 0.188, plain CSS, no animation library |
| **Exchange** | A product demo of my software studio: members of a closed group trade a metered unit. All data is invented and labelled as demo data. Private repo. Not hosted when this was written. Paths are under `src/` or `src/components/` | Next.js 16, React 19, SVG, Canvas 2D, plain CSS, no animation library, no backend |

Contents: [Backgrounds and scenes](#backgrounds-and-scenes) · [Pointer and touch](#pointer-and-touch) · [Characters, games and rewards](#characters-games-and-rewards) · [Sound](#sound)

## Backgrounds and scenes

### Living backdrop
- **Where:** Portfolio, every page. Calmer on blog posts.
- **Sees:** slow curtains of colour, map-like contour lines and film grain. It drifts alone, shifts on scroll, and the lines bend and turn gold where the pointer went.
- **Built:** `components/Backdrop.tsx`, `lib/backdropScene.ts`. One full-screen quad in three.js. Four-octave value noise, domain warped. Time x0.03, scroll x0.35, wake offset 0.16, grain 0.035, pixel ratio capped at 1.5. `uCalm` goes from 1 to 0.25 on posts, eased over 400 ms.
- **Cost:** a full-screen shader every frame, and the loop never stops. Scene chunk 2.4 KB gzip, plus three.js (two chunks, about 86 + 52 KB gzip).
- **Fallbacks:** reduced motion draws one still frame, redrawn on resize or theme change. No WebGL: two CSS radial gradients.
- **Pitfalls:** the pattern jumped when the phone toolbar hid, because it was sized from `innerHeight`. Fix: size the canvas `100lvh` and compute from the canvas. `background-attachment: fixed` could repaint on every scroll. Fix: a fixed `::before`.
- **Reuse:** drop-in. Needs the wake field below (or set `uWake` to zero) and four colour variables.

```glsl
vec2 q = vec2(fbm(p*1.3 + t), fbm(p*1.3 + vec2(5.2,1.3) - t));
float h = fbm(p*1.1 + q*1.6 + vec2(t, -t*0.6));
float bands = h * 13.0;
float line = 1.0 - smoothstep(0.0, 1.4, abs(fract(bands - 0.5) - 0.5) / fwidth(bands));
col = mix(col, ink, line * (0.13 + wake.z * 0.75) * uCalm);
```

### Pointer wake field
- **Where:** Portfolio. Feeds the backdrop, the swarm and the portrait.
- **Sees:** nothing by itself. It gives scenes a memory: they trail the cursor and settle.
- **Built:** `lib/wake.ts`. A 96x54 grid of velocity and amount on the CPU, uploaded as a half-float texture. Brush radius 0.085, decay 0.955 and spread 0.16 per frame. Strokes are filled in with up to 12 steps.
- **Cost:** one step per frame however many scenes read it. It rests after 400 idle frames.
- **Fallbacks:** none of its own; the scenes handle that.
- **Pitfalls:** a streak crossed the screen after a pause (fix: start a new line after 150 ms). The idle simulation ran forever (fix: rest). Still open: decay is per frame, so it fades about twice as fast at 120 Hz, and touch moves disturb it until the browser takes over the scroll.
- **Reuse:** drop-in for any shader.

```js
const mean = (cells[l+c] + cells[r+c] + cells[d+c] + cells[u+c]) / 4;
next[k+c] = (cells[k+c] + (mean - cells[k+c]) * 0.16) * 0.955;
// in a shader:  vec4 w = texture2D(uWake, screenUv);  uv -= w.xy * 0.035;
```

### Particle swarm story
- **Where:** Portfolio home page: hero, About, startup, studio and contact sections.
- **Sees:** the portrait dissolves into 60,000 dots, which become a waving market surface, a shield with a tick, a bowl mended with gold, then a pond with moon, lotuses and fireflies. A click on empty space bursts it and it regathers.
- **Built:** `components/Swarm.tsx`, `lib/swarmScene.ts`, `lib/shapes.ts`. three.js `Points` with a `ShaderMaterial`. Each shape is a vertex attribute, and the GPU mixes between them. Each dot has a seed, so dots leave at different times and scatter in flight.
- **Scroll:** scroll only picks the goal shape. A critically damped spring (k = 5 per second, about 90% there in 0.8 s) runs the change, so the visitor never stops on a half-formed cloud. Only the first dissolve on wide screens follows the scroll directly.
- **Cost:** 60k points, pixel ratio capped at 2, 6.2 KB gzip plus three.js. Geometry is built on the main thread at load (time not measured).
- **Fallbacks:** reduced motion: no loop, whole shapes redrawn on scroll, no burst. No WebGL: the portrait image stays. Under 1024 px each shape sits in a gap above its section's text, dimmed to 0.6.
- **Pitfalls:**
  - Half-formed cloud where the visitor stopped. Fix: snap the goal and let a spring run it.
  - Shapes slid against the text on phones, because native scroll runs between frames. Fix: switch the canvas to `absolute` plus `translateY(scrollY)` while anchored.
  - Shapes rescaled in mid-scroll. Fix: size from the `100lvh` canvas.
  - Stray swarm for a second after a reload in mid-page. Fix: start from the current scroll.
  - An empty layer was blended on every scroll frame. Fix: `visibility: hidden`, and stop rendering.
- **Reuse:** the engine adapts: write one function per shape returning `{at, tone}`. Give every shape a meaning in its section. Full numbers: [rebuild recipe](recipes.md#particle-hero).

```glsl
float stage(float k){ return smoothstep(0.,1.,clamp((uMorph-k)*1.6 - aSeed*0.6, 0.,1.)); }
p = mix(p, surface, stage(0.)); p = mix(p, shield, stage(1.));   // and so on
p += drift * loose * 2.4 * uScale;                               // scatter; loose is zero at rest
```
```js
const decay = Math.exp(-5*step), away = morph - goal, push = (speed + 5*away)*step;
morph = goal + (away + push)*decay;
speed = (speed - 5*push)*decay;
```

### Portrait x-ray
- **Where:** Portfolio hero.
- **Sees:** the pointer splits the photo's colours and reveals a dot-matrix version with a gold noisy edge, which then heals. After 3 s idle, a 1.5 s sweep crosses the face every 8 s.
- **Built:** the portrait shader in `lib/swarmScene.ts`. Mask = wake amount plus noise. Red, green and blue are sampled at 1.8x, 1x and 0.3x offsets. 64-column halftone with dot radius from brightness.
- **Cost:** part of the swarm renderer.
- **Fallbacks:** reduced motion: no sweep and no effect. No WebGL: the plain image. On phones the idle sweep is the main way to see it.
- **Pitfalls:** three.js sizes an `<img>` by its layout box, so copy it into a canvas first.
- **Reuse:** any cut-out image, such as a product or logo. It comes with the swarm renderer.

```glsl
float reveal = smoothstep(0.16, 0.2, wake.z + (n-0.5)*0.16);
vec3 photo = vec3(tex(uv-bend*1.8).r, tex(uv-bend).g, tex(uv-bend*0.3).b);
float dotted = smoothstep(0.08, 0.0, length(fract(uv*uCells)-0.5) - light*0.62);
col = mix(photo, data, reveal) + gold*edge*0.8;
```

### Hero layering and phone veil
- **Where:** Portfolio hero.
- **Sees:** a huge name behind (27vw or 16.5vw), the portrait in front, WebGL between them, copy on top. Nothing animates on entry.
- **Built:** stacked layers. On narrow screens, a `mask-image` gradient on the portrait and a multi-stop `color-mix` veil behind the copy.
- **Cost:** CSS only.
- **Fallbacks:** the portrait is a normal priority image until the swarm has decoded it, so there is no blank or jump.
- **Pitfalls:** the veil was a near-solid dark band with a hard edge on phones. Fix: make it clear at both ends.
- **Reuse:** the pattern, with any cut-out photo.

### Ribbon sea with a boat
- **Where:** Insurer hero. A quieter preset runs behind dark sections (opacity .18, pixel ratio 1).
- **Sees:** seven layered waves, each with a twisting ribbon on its crest, and a small boat riding one. Water rises under the pointer, a click sends a ripple, and fast scrolling makes the sea higher and quicker for a moment.
- **Built:** `ribbon-sea.ts`, raw WebGL 1, one triangle, one fragment shader, no library, loaded lazily. Scroll speed over 2400 px/s feeds `surge` (rise rate 6, fall rate 1.6), which drives speed (up to 2.4x) and height (up to 1.8x). Pointer pull decays `exp(-0.8 dt)`.
- **Cost:** one draw call per frame, pixel ratio capped at 2. Stops off screen, in a hidden tab, when paused and on weak devices.
- **Fallbacks:** no WebGL or a lost context: SVG waves on CSS loops (13, 19 and 26 s) with a bobbing SVG boat. Reduced motion: one frame.
- **Pitfalls:** the crest formula exists twice, in the shader and for the boat; change both or the boat leaves the water. WebGL 1 indexes uniform arrays only by the loop counter. Read `scrollY` inside the frame, not in a listener. White text over the ribbons needed opacity limits to keep 4.5:1 contrast (from a code comment).
- **Reuse:** the renderer and the scroll swell. Redraw the shapes for the new brand.

```js
const speed = Math.abs(scrollY - lastY) / dt;            // px/s, per frame
surge += (Math.min(1, speed / 2400) - surge) * (1 - Math.exp(-dt * (speed ? 6 : 1.6)));
time += dt * (1 + 1.4 * surge);
gl.uniform1f(uSurge, surge);   // shader: swing * (1.0 + 0.8 * uSurge)
```

### Dithered noise sea
- **Where:** Startup, behind dark heroes.
- **Sees:** chunky pixel ribbons in brand colours drift; the pointer lifts them with a ripple.
- **Built:** `dither-field.tsx`. Raw WebGL, five-octave domain-warped noise, 4x4 Bayer dither, five colours, 6 px cells, pixel ratio 1, cursor lerp .08. A `bias` keeps the text side calm.
- **Cost:** no library. Paused off screen.
- **Fallbacks:** reduced motion: one still frame, though moving the pointer still redraws it. No WebGL: a plain background.
- **Pitfalls:** a lost WebGL context is not handled. An 80% scrim probably makes it very faint on phones (inferred).
- **Reuse:** drop-in: change the five colours. Add context-loss handling.

```glsl
vec2 q = vec2(fbm(uv*1.6 + vec2(0., t*.04)), fbm(uv*1.6 + vec2(5.2, -t*.03)));
float n = fbm(uv*2.2 + q*1.8 + vec2(t*.02, 0.));
float idx = floor(clamp(n*1.25-.2,0.,1.)*4. + bayer4(cellId) - .5);  // palette step
```

### One scene behind every page
- **Where:** Studio, every page.
- **Sees:** one 3D scene sits behind the whole site. It holds still while a section is read and travels to a new view between sections. A page change is the same kind of journey, with no cut.
- **Built:** `World.tsx` in the root layout holds the only canvas, so it never unmounts. Each section carries `data-stop="name"`. `stops.ts` holds a camera, spin, crack width, gold amount and screen offset per stop, and `poseAt()` blends two of them. The first and last 15% of each gap are rest. The real pose chases the wanted one at `1 - exp(-5 dt)`.
- **Text side:** `camera.setViewOffset` slides the picture sideways or up, so the object stands beside the words without changing its perspective. Screens narrower than 4:5 have their own offset and distance.
- **Cost:** about 160 KB gzip in two script chunks, three.js included (one local build; other code may be in them). The build notes give a median of 9 to 14 ms a frame at 1440x900 and 2x on an Apple M5, on a busy machine.
- **Fallbacks:**
  - WebGL is asked for on a spare canvas first, so a browser without it never downloads three.js. It gets a still picture that stays behind the page: text sections let a little through, and the hero, contact, privacy and 404 views show the bowl. Phones load their own stills (about 40 KB; desktop ones about 120 KB). The still layer is not drawn while the live scene runs, so it is not downloaded then.
  - No JavaScript: the same stills, all text, and no control bar.
  - Reduced motion: no loop. Each section is one still frame, redrawn when the section, size or theme changes.
  - Pause, or a hidden tab: drawing stops. A lost context goes back to the still, and starts again if the browser restores it.
- **Pitfalls:**
  - Keep the scene out of the pages. On a page change only the list of stops changes.
  - Size the canvas `100lvh`, not from `innerHeight`.
  - A still behind the canvas flashed through when a resize cleared it. Fix: [resize just before the draw](techniques.md#73-resize-a-canvas-just-before-you-draw).
  - Moving the window to another screen changes the pixels but not the CSS size: [watch the density](techniques.md#74-notice-a-change-of-pixel-density).
  - On phones the object is small or behind a tint in some sections (open).
- **Reuse:** the structure suits any single-object site: [rebuild recipe](recipes.md#one-scene-for-every-page).

```js
const raw = clamp((at - i - .15) / .7), t = raw * raw * (3 - 2 * raw);    // at = 1.5: halfway from stop 1 to 2
camera.setViewOffset(w, h, -shift.x * w, shift.y * h, w, h);              // move the picture, not the camera
```

### Bowl cut into shards
- **Where:** Studio, every page.
- **Sees:** a hand-thrown bowl in 8 to 17 curved pieces, with rough broken faces and a rounded rim. No two breaks are the same, and pieces near the blow are smaller.
- **Built:** `bowl.ts`, pure geometry with tests. The bowl is a function over a flat disc. The disc is cut into Voronoi cells, one noise warp bends every border, and the result is lifted onto the bowl, so neighbours always fit. A seed, a count and a hit point give the same break every time.
- **In a worker:** `cut.ts` sends the job to `bowl.worker.ts`, which hands the arrays back without copying. If no worker can start, or it fails, the same function runs directly. The next break is cut while the visitor looks at the last one.
- **Cost:** 16 KB source, no physics or boolean library, no model file. The build notes found no main-thread task over 50 ms during a break.
- **Fallbacks:** the direct call. It has not been exercised in a browser.
- **Pitfalls:**
  - A cut can give fewer pieces than asked for. Store the real number, which gives the identical cut.
  - Spacing must not depend on the count. Then 12 pieces are the first 12 of 17.
  - A blow on the rim gave too few pieces. Fix: tighter spacing there.
- **Reuse:** any object that can be written as a surface over a disc: [rebuild recipe](recipes.md#breakable-object).

### Molten gold seams
- **Where:** Studio, every page.
- **Sees:** liquid gold creeps along each crack and closes it as you scroll. While pieces hang apart, gold threads stretch between them, sag, thin and part, and a drop slides down each. A wave of light runs through the seams when the bowl is whole.
- **Built:** `ceramic.ts`. three.js standard materials changed through `onBeforeCompile`.
  - **Flow:** every gold vertex stores its distance from the blow. One uniform says how far the gold has run, so it spreads outwards with a swollen front. Bare clay shows until it arrives.
  - **Per shard:** each shard's gold has its own flow, so a piece placed by hand fuses at once while the rest wait.
  - **Threads:** up to 160 instanced tubes between points both shards share. Everything about their shape is in the vertex shader.
  - **Glaze:** white crackle and poured green, from noise in the object's rest position, so the pattern stays put when it breaks. Bloom at half size.
- **Cost:** part of the scene. One material per shard, kept from bowl to bowl, because a new one would compile again.
- **Fallbacks:** reduced motion: the gold is simply there. No WebGL: the still picture.
- **Pitfalls:**
  - Thin crackle lines shimmered. Fix: never thinner than a pixel; make them paler instead.
  - A narrow mirror shows flat colour. Fix: light panels to reflect, and a lit edge along each seam.
  - Lamps left round white spots. Fix: turn direct highlights down and let the panels shine.
- **Reuse:** the flow attribute works for any fill that spreads along a path. The glaze is specific.

```glsl
vG = smoothstep(aFlow - .10, aFlow + .02, max(uGold, uSeat) * 1.15 - .08);   // aFlow: distance from the blow
float front = 1. - abs(vG * 2. - 1.);
vec3 transformed = position - aOff * (1. - vG * (1. + front * .9));          // thin, swollen at the front, then full
```

### Rooms of sky and raked sand
- **Where:** Studio.
- **Sees:** sky, horizon and sand change colour by section: dusk, a green wall, indigo, and dusk again. Rings are raked in the sand under the bowl, and long lines part round them like water round a stone. Flakes of gold leaf drift, but not over the text.
- **Built:** `stage.ts`. One sky sphere and one flat plane. The furrows are only a bent normal and a darker line in the sand's shader, not geometry. Colours ease at `1 - exp(-2.6 dt)`. The page's own CSS colours change with `html[data-room]`. 90 flakes in one draw call shrink to nothing as they near the text's side of the screen.
- **Cost:** part of the scene.
- **Fallbacks:** the CSS colours change without WebGL too.
- **Pitfalls:** keep the lights the same in every room, or the gold turns red. Fade the furrows out by pixel size, or they flicker in the distance. Smooth skies show bands: add a little dither.
- **Reuse:** the furrow shader is drop-in for any ground plane.

```glsl
// p: point on the sand; R: radius of the rings. Rings inside, a stream that parts round them outside
float line(vec2 p, bool ring){ float r2 = dot(p,p);
  return ring ? sqrt(r2) : (p.y + .55*sin(p.x*.42+.6) + .22*sin(p.x*.93+p.y*.35)) * (1. - R*R/r2); }
// the furrows are sin(line(...) * 23.)
```

### Row of members, where height is quantity
- **Where:** Exchange, every screen. Half the screen high on Overview and Market, a thin strip on the screens where people read.
- **Sees:** 12 houses in front elevation, one per member. Each is as tall as the units that member holds. Storeys that are measured but not issued yet are dashed outlines, and turn solid when issued. The visitor's house carries a flag.
- **Built:** `scene/Scene.tsx`, `Figure.tsx`, `geometry.ts`. SVG in the root layout, so it never unmounts. A wall is a box 1 px high stretched with `scaleY`; storeys, windows and roof travel with `translateY`, 600 ms. One storey is a fixed number of units, printed under the scene beside a drawn mark of that height. A figure is 66% of its plot, 66 px at most.
- **Cost:** SVG and CSS, no library. React draws the row again only when a member's numbers change, not on each frame. Weight and frame rate were not measured.
- **Fallbacks:** the scene is `aria-hidden`, and an HTML table on Overview gives the same numbers. The server draws a first picture at 1200x420. Reduced motion: changes are at once, with a 150 ms fade.
- **Pitfalls:**
  - Houses grew while their units fell, because the scale followed the tallest present holding. Fix: fix the scale for the day, from the opening balance plus everything that can be issued.
  - A part-issued storey looked not issued at all. Fix: draw each window and floor line by the part it stands in.
  - Everyone has a ground floor that stands for nothing. Fix: the key says "Ground floor: not counted".
  - The figures were at first only in the hidden scene. Fix: the table.
  - A stage 1 px wide for a moment can give negative widths. Fix: never plan for less than 240 px.
- **Reuse:** any group whose members each hold an amount. Front elevation gives all of them one baseline, so heights compare fairly.

### Light of the simulated hour
- **Where:** Exchange, behind and on the row.
- **Sees:** dawn, noon, dusk and night pass over the row. Sun and moon cross, shadows swing, walls are lit from the sun's side, windows and lamps come on. Drag the day's curve and the light follows.
- **Built:** `scene/Sky.tsx`, `hourVars()` in `geometry.ts`, `scene.module.css`. The colours are key frames of a paused CSS animation 1440 s long, one second per minute of the day. `--minute` picks the moment through a negative delay. `@property` makes the colours blend. Sunrise is minute 350, sunset 1110. Each theme has its own key frames.
- **Cost:** 11 CSS variables on one element, written only when the clock has moved 0.2 minutes. Never React state.
- **Fallbacks:** reduced motion: the light steps every 30 simulated minutes, and follows the visitor's own drag at once. Text outside the scene never changes with the hour, so its contrast does not depend on the clock.
- **Pitfalls:**
  - The scale mark and dashed storeys vanished at dusk (down to 1.03 to 1), because their colour faded from light to dark through the sky's own brightness. Fix: jump between the two colours, and put a thin line of the opposite colour around them.
  - The site's reduced-motion rule shortens all animations, which would end this one. Fix: exempt it; here it is only a colour table.
  - Order blocks were below 3 to 1 against some skies. Fix: a light line outside the dark edge (no new measurement found).
  - Open: the scene has no check for being off screen, and every data pack has the same daylight.
- **Reuse:** the paused-animation trick suits anything with many colours and one dial. Method: [technique 77](techniques.md#77-many-colours-from-one-dial).

```css
@property --sky-a { syntax: "<color>"; inherits: true; initial-value: #17374b; }
.scene { animation: day 1440s linear both paused; animation-delay: calc(var(--minute) * -1s); }
```

### Row that sorts itself into the order book
- **Where:** Exchange, on opening the Market screen and at the trade stop of the tour. The site's one showpiece.
- **Sees:** the houses sink into the ground. Price ticks draw along the road and the visitor's own house walks to its price. Then blocks rise, nearest the middle first: buyers on the left, sellers on the right. The gap between them is the spread, lit and labelled. Leaving plays it the other way.
- **Built:** `Scene.tsx`, `Book.tsx`, `bookPlan()` in `geometry.ts`. Three stages in 1.2 s: sink 240 ms, walk 400 ms from 300 ms, rise 320 ms from 700 ms. All CSS transitions on `transform`. Every price step has a plot, empty ones too, so distance along the road is true distance in price.
- **Cost:** transforms only; one block per side and price step, 25 steps at most on phones and 40 on wide screens.
- **Fallbacks:** the price ladder beside it is a real table. Reduced motion: the new arrangement appears at once.
- **Pitfalls:**
  - A trading pair covered the block at the next price. Fix: narrower blocks when a neighbour is there.
  - Order blocks and the visitor's house must share one scale, or the picture lies.
  - Open: a very wide book is cut. The scene says so on wide screens, not on phones.
  - Open: half units show windows cut at the ground.
- **Reuse:** any set of things that is also a chart. Numbers: [rebuild recipe](recipes.md#row-that-sorts-into-a-chart).

### Named members sink, anonymous blocks rise
- **Where:** Exchange, inside the sort above.
- **Sees:** nobody's house walks to a price except your own. The blocks are totals per price, with no names.
- **Built:** members and blocks are separate elements. Members move below the ground line behind a clip path; blocks are built from the ladder's price levels, which hold quantities and no member ids. Only the visitor's figure exists in both arrangements.
- **Cost:** a second set of shapes.
- **Fallbacks:** the ladder table also says that other members stay unnamed.
- **Pitfalls:** if a named house walked to its price, everyone would see what that member will pay. Open, read from code: in the row view the link of light still joins the two real houses of a trade.
- **Reuse:** decide who may learn what before you animate identity. A smooth morph is also a disclosure.

### Countable points of light
- **Where:** Exchange, when a trade settles.
- **Sees:** points of light stream along an arc from the seller's roof to the buyer's, and the buyer's windows light up.
- **Built:** `scene/motes.ts`, Canvas 2D over the SVG. One point is a fixed number of units, printed in the key. Speed is always 460 px/s, so only the count says how much moved. A point leaves every 38 ms, faster for large trades so that all have left in 1.5 s. The curve is resampled to 61 evenly spaced points. One glowing dot is drawn once and stamped.
- **Cost:** the loop runs only while points are in the air. Pixel ratio capped at 2, time step at 50 ms.
- **Fallbacks:** reduced motion or paused: no points; the finished link stays for 1.5 s. The trade's state is in words either way.
- **Pitfalls:**
  - One data pack sent only 3 points and the effect was gone in 0.6 s. Fix: a smaller value per point, so the same trade sends 30.
  - The stream crossed the visitor's flag and hid its word. Fix: end the arc at the tip of the pole, and raise it at least 150 px (90 on phones).
  - Fade a glow to its own colour at zero strength. Plain `transparent` can grey the edge.
  - Clear the points on a resize or a new arrangement, and still call their "done".
- **Reuse:** `motes.ts` is about 175 lines and needs only a curve. Most [home-energy cards](https://github.com/flixlix/power-flow-card-plus) change the speed instead, which nobody can count.

## Pointer and touch

### Cursor ribbon and click sparks
- **Where:** Portfolio, every page.
- **Sees:** two coloured lines chase the mouse at different speeds with a tinted area between (two prices, as in a pairs trade). A click throws 22 sparks. The normal cursor stays.
- **Built:** `components/CursorRibbon.tsx`, Canvas 2D. Two 26-point chains with follow constants 62 and 36. Sparks at 80 to 400 px/s, gravity 600, life 0.63 s.
- **Cost:** no library, pixel ratio capped at 2. The loop stops when nothing moves.
- **Fallbacks:** only with `(hover: hover)` and no reduced-motion preference; otherwise the canvas is hidden.
- **Pitfalls:** an empty full-screen canvas was still composited on touch devices. Fix: `hidden`.
- **Reuse:** drop-in.

```js
let target = mouse;
for (const p of points) {
  const k = 1 - Math.exp(-dt * pull);     // pull 62 and 36
  p.x += (target.x - p.x) * k; p.y += (target.y - p.y) * k;
  target = p;
}
frame = length > 1 || sparks.length ? requestAnimationFrame(tick) : 0;
```

### Twisting pointer ribbon
- **Where:** Insurer, on chosen sections.
- **Sees:** a two-sided ribbon follows the mouse, twists, and vanishes when it rests.
- **Built:** `ribbon-wake.tsx`, Canvas 2D, 24 points, each easing to the one before (`1 - exp(-30 dt)`). Half width is `14 * sin(pi i/23) * cos(0.5 i + t)`; its sign picks the face colour.
- **Cost:** no library. The loop runs only while points are over 0.5 px from the target.
- **Fallbacks:** fine pointers only. Off under reduced motion, pause and weak devices.
- **Pitfalls:** stroke each quad to close hairline gaps. Listen on the section, not the window.
- **Reuse:** drop-in; change the two face colours.

### Pixel trail
- **Where:** Startup.
- **Sees:** square cells light up under the cursor and shrink as they fade.
- **Built:** `pixel-trail.tsx`, Canvas 2D, 28 px grid, alpha minus .035 per frame, gaps between samples filled in.
- **Cost:** tiny. The loop runs only while cells live.
- **Fallbacks:** off under reduced motion and on touch.
- **Pitfalls:** the fade is per frame, so it is twice as fast at 120 Hz. Multiply by `dt` when reusing.
- **Reuse:** drop-in. A lot of effect for very few lines.

```js
cells.set(`${cx},${cy}`, 1);
for (const [k,a] of cells) { const inset = (1-a)*size*.35; draw(k, inset, a);
  a - fade <= 0 ? cells.delete(k) : cells.set(k, a - fade); }
```

### Tilt card
- **Where:** all three sites: Portfolio (lead article), Insurer (photo frames), Startup (cards, with glare).
- **Sees:** the card leans toward the pointer in 3D. On Startup a highlight moves across it.
- **Built:** pointer position written to CSS variables, no re-render. Portfolio: up to about 6 degrees, `perspective(900px)`, 0.2 s. Insurer: 5 degrees, 200 ms. Startup: 8 degrees, perspective 1200, spring 150/18, glare spring 200/30.
- **Cost:** about 20 lines, no library needed.
- **Fallbacks:** off for touch (Portfolio, Insurer) and under reduced motion (all three).
- **Pitfalls:** the Insurer version does not check the pause button.
- **Reuse:** take `components/TiltCard.tsx` from Portfolio. Use it on one card per page.

```js
el.style.setProperty("--tilt-x", `${-y*12}deg`);   // x and y run from -0.5 to 0.5
el.style.setProperty("--tilt-y", `${x*12}deg`);
```

### Skill sphere
- **Where:** Portfolio, `/skills`.
- **Sees:** a dotted globe with skill names on it. Pick a group and it swings to the front with gold spokes. Drag to spin; it coasts.
- **Built:** `components/SkillSphere.tsx`. Canvas 2D plus real `<li>` labels and a hand-written projection, no three.js. 1400 Fibonacci dots. Drag 0.006 rad per px, coast 900 ms, turn 220 ms by the shortest way.
- **Cost:** 8 KB source. The loop does not pause off screen (open gap).
- **Fallbacks:** reduced motion: no sway or coast, instant turns. No JavaScript: a text list. Phones: `touch-pan-y`, so only horizontal drags spin it.
- **Pitfalls:** `movementX` differs on touch (fix: use `clientX` differences). A second finger made it jump (fix: lock the `pointerId`).
- **Reuse:** drop-in with `{category, skills[]}`.

```js
const y = 1 - ((i+0.5)/n)*2, r = Math.sqrt(1-y*y), a = i*Math.PI*(3-Math.sqrt(5));
const turn = Math.atan2(-x, z) - yaw;
goalYaw = yaw + Math.atan2(Math.sin(turn), Math.cos(turn));   // shortest way round
```

### Press to break
- **Where:** Studio, hero and contact, on the whole bowl.
- **Sees:** press and it trembles, with the seams near the finger glowing. Let go and it bursts from that point. A quick press gives 8 pieces, half a second 12, over 1.1 s 17.
- **Built:** `play.ts`. The press starts cutting at once and cuts again at each tier. On release: 45 ms of nothing, a crack, then time slows to about 5% while the shards hang for .86 s. 64 instanced chips fly out. The camera shakes; the page does not.
- **Cost:** part of the scene; no physics library. The build notes give 57 to 60 frames a second while breaking.
- **Fallbacks:** a button breaks it too, from the keyboard as well. Reduced motion: the new break is simply there.
- **Pitfalls:**
  - Only the words themselves refuse a press. A heading's box is far wider than its text and blocked the shards beside it.
  - Moving more than 12 px turns the press into a spin of the bowl.
  - A swipe that starts on the bowl must still scroll: [claim a finger late](techniques.md#72-claim-a-finger-only-when-it-means-it). A cancelled pointer breaks nothing.
  - Not tried on a real phone.
- **Reuse:** the timing suits any "break it" moment. Tiers and springs: [rebuild recipe](recipes.md#breakable-object).

```js
const pieces = (held) => (held < .5 ? 8 : held < 1.1 ? 12 : 17);
const slow = (t) => (t < .045 ? 0 : .055 + .945 * Math.exp(-(((t - .045) / .15) ** 2)));   // speed of time after the blow
```

### Shards carried home
- **Where:** Studio, hero and contact.
- **Sees:** drag a shard and it follows with weight, trailing gold and lighting up as it nears its place. Then it jumps in and its neighbours shiver. A tap sends one home by itself. At the end a line says how many pieces you placed by hand, and in how many seconds.
- **Built:** `play.ts`, `Toy.tsx`, `Result.tsx`. One damped spring per shard. It seats within .35 units of home, and never before half the distance it was carried. When the last shards are behind the bowl, the bowl turns to bring one forward.
- **Cost:** part of the scene. Hit tests check bounding spheres first, because each piece has thousands of triangles.
- **Fallbacks:** one button mends everything, and the right arrow key places one shard (announced to screen readers, with no visible hint). Reduced motion: pieces land at once.
- **Pitfalls:**
  - A fixed seating distance caught shards that already floated near home. Fix: the "half the distance" rule.
  - A finger on a shard is claimed only after 150 ms or a sideways first move, so up and down still scrolls ([how](techniques.md#72-claim-a-finger-only-when-it-means-it)). One pointer owns the gesture, and a cancelled one seats nothing.
  - Count honestly: the button and the key never count as "by hand", and the clock starts at the first touch.
  - Single shards are small targets. Fix: on touch, a loose shard can be picked up to 24 px outside its edge.
  - The result panel covered the main button on phones. Fix: on portrait screens it takes the place of the header.
- **Reuse:** a repair toy for any object in parts.

### Cracked word in the headline
- **Where:** Studio, one word of the hero title.
- **Sees:** press the word and it falls apart, then comes back with gold in the joins. The same crack is there after a reload. Nothing hints at it.
- **Built:** `lib/crack.ts` with a test, `Crack.tsx`. Copies of the word, each clipped to one Voronoi piece, lie over a gold copy. Web Animations, 1900 ms. Everything is in percent of the word, so it should survive a resize (not tested).
- **Cost:** 5 KB source, no library, no WebGL.
- **Fallbacks:** the real word stays in the heading for screen readers; only its colour goes. Reduced motion or pause: the crack appears at once.
- **Pitfalls:** wait for `document.fonts.ready` before drawing a saved crack. Straight cuts look machined, so bend them with a sine.
- **Reuse:** drop-in for any large word.

## Characters, games and rewards

### Capybara mascot
- **Where:** Portfolio, every page. It is also the favicon.
- **Sees:** a small animal walks the bottom edge, sits, naps, and wears an orange on its head. Click: it hops and says a line. Drag: it tilts, kicks and says "Wheee."; drop it near the bottom and it falls with one soft bounce, drop it higher and it stays. It comments once per section and ends up soaking in the contact pond.
- **Built:** `components/Capybara.tsx`, SVG strings in `lib/critters.ts`. A frame loop moves one fixed `div` with `transform`; moods `sit, walk, sleep, held, soak` swap CSS classes. Walk 48 px/s, gravity 2400, bounce -0.3, tilt clamped at 28 degrees, drag threshold 6 px, 78 px wide on phones and 112 px elsewhere.
- **Cost:** 11 KB source. The loop runs on every page, never pauses, and reads two rects a frame.
- **Fallbacks:** reduced motion: no wandering, still draggable. Arrow keys move it 24 px. No JavaScript: invisible.
- **Pitfalls:**
  - A vertical swipe on it blocked scrolling. Fix: ignore mostly-vertical touch moves; `pointercancel` releases it without placing it.
  - A mouse click focused it, so arrow keys stopped scrolling the page. Fix: `preventDefault` on mousedown.
  - Its transform was rewritten for minutes after a drag. Fix: snap a tilt under 0.01 to 0.
  - Measuring the bubble after writing styles forced a second layout. Fix: measure first.
- **Reuse:** the behaviour engine ports; swap the art and the lines. Set the section ids in `remarks` and one empty anchor element for its "home".

```js
p.pond = clamp(p.pond + (wantPond ? dt : -dt) / 0.7, 0, 1);
const t = p.pond * p.pond * (3 - 2 * p.pond);
y = mix(p.y, feetInWater, t) - Math.sin(Math.PI * t) * 120;   // hop into the pond
p.tilt = clamp(p.tilt + (newX - p.x) * 0.5, -28, 28);         // on drag
p.tilt *= Math.exp(-dt * 7);
```

### Achievements and toast
- **Where:** Portfolio. Five to find: a profitable trade, beating the ghost, greeting the capybara, opening the command menu, reaching the end of the home page.
- **Sees:** a pill such as "Mean reverter unlocked. 1 of 5 found." slides up and leaves after 4 s.
- **Built:** `lib/achievements.ts` (localStorage plus a `CustomEvent`), `components/AchievementToast.tsx`, 0.3 s CSS.
- **Cost:** about 1 KB source.
- **Fallbacks:** blocked storage: the toast still shows. Reduced motion: instant. `role="status"`.
- **Pitfalls:** wrap every `localStorage` access in `try`.
- **Reuse:** drop-in; change the list.

```js
export function unlock(id) { const have = unlocked(); if (have.includes(id)) return;
  try { localStorage.setItem(KEY, JSON.stringify([...have, id])); } catch {}
  window.dispatchEvent(new CustomEvent("achievement", { detail: id })); }
```

### Command menu with hidden commands
- **Where:** Portfolio, Cmd/Ctrl+K, or the nav button ("Menu" on phones).
- **Sees:** a dialog with a `$` prompt. It jumps to sections, copies the email, switches theme and shows achievements. Hidden commands answer only to their full text, for example `sudo hire yash` and `buy low sell high`.
- **Built:** `components/CommandPalette.tsx`. A native `<dialog>` with `showModal()`, ARIA combobox and listbox.
- **Cost:** 161 lines, no library.
- **Fallbacks:** weak on phones: the other nav links are hidden there, so without JavaScript there is no nav (inferred). Copying the email and the achievements list exist only here. It has no open animation to reduce.
- **Pitfalls:** iOS zoomed the page on focus. Fix: 16 px input text on coarse pointers. Keep a plain menu for phones without JavaScript. Open gap: the label shows ⌘K on every system.
- **Reuse:** drop-in; replace the command list.

```js
const matches = commands.filter((c) => (c.hidden ? c.name === typed : c.name.toLowerCase().includes(typed)));
const text = await command.run(); if (text) setOutput(text); else dialog.close();
```

### Beat the Spread, a one-button trading game
- **Where:** Portfolio home page.
- **Sees:** a duck and the capybara ride two price lines joined by a coil that tightens, turns gold then pink, and shakes when stretched. One button: "Bet they'll come back", then "Cash in". A guided practice round comes first, and ends by naming the idea: pairs trading.
- **Built:** `components/BeatTheSpread.tsx`, `lib/spread.ts` with a test. Canvas 2D. A random walk plus a mean-reverting gap. Relaxed is 115 ms x 350 ticks (about 40 s), fast is 60 ms x 500 (30 s). The data is simulated and the page says so.
- **Cost:** 17 KB source, no library. Pauses when scrolled away.
- **Fallbacks:** reduced motion: no bob or shake; the lines still move, because the player started them. `role="status"` coach line. No JavaScript: blank.
- **Pitfalls:** the last "Cash in" tap started a new game (fix: 700 ms guard). `backdrop-blur` on the card was redrawn every frame (fix: removed). The practice button used `disabled` (fix: `aria-disabled` plus a guard).
- **Reuse:** the content is specific. Take the smooth ticks, score pops, tension meter, one-line coach and practice round. Rules and drawing values: [rebuild recipe](recipes.md#one-button-game-and-card).

```js
clock += dt; while (clock >= ms) { clock -= ms; if (!advance()) { clock = 0; break; } }
const f = waiting || clock === 0 ? 1 : clock / ms;
const head = a[end-1] + (a[end] - a[end-1]) * f;         // smooth between ticks
camera += ((headA+headB)/2 - camera) * Math.min(1, dt/500);
```

### Ghost opponent
- **Where:** Portfolio, inside the game.
- **Sees:** a rival with its own bet marker and live score, and a verdict at the end.
- **Built:** `ghostMove` in `lib/spread.ts`. A fixed rule printed under the game: bet at gap 6, close at 3, same cost. It is not a replay of anyone's run.
- **Cost:** a few lines.
- **Fallbacks:** none needed.
- **Pitfalls:** none recorded. Print the rule, so the opponent is honest.
- **Reuse:** a transparent baseline opponent for any skill toy.

### Shareable scorecard
- **Where:** Portfolio, after a round.
- **Sees:** a 1200x630 card with your name (live as you type), verdict, score and the chart of the round you played. "Share card" or "Download".
- **Built:** `lib/scorecard.ts`, `components/Scorecard.tsx`. Canvas 2D, fonts awaited with `document.fonts.load`, text shrinks to fit (18 px minimum), Web Share with files.
- **Cost:** no library, nothing leaves the browser.
- **Fallbacks:** no file sharing: it downloads.
- **Pitfalls:** ignore `AbortError`, which only means the visitor closed the share sheet.
- **Reuse:** drop-in pattern for any quiz or calculator result. Layout: [rebuild recipe](recipes.md#card).

```js
do ctx.font = `${weight} ${fitted}px ${font}`; while (ctx.measureText(v).width > width && --fitted > 18);
if (!navigator.canShare?.(data)) return download(file);
try { await navigator.share(data); } catch (e) { if (e.name !== "AbortError") download(file); }
```

### Lantern send-off (contact)
- **Where:** Portfolio contact section, "Come sit by the pond".
- **Sees:** write a message, press "Release the lantern", and a glowing lantern with your words rises, sways and shrinks away. Then the mail app opens.
- **Built:** `components/PondContact.tsx`. CSS keyframes, 9 s ease-in; `mailto:` after 900 ms. The site itself sends nothing, and the page says so.
- **Cost:** CSS only.
- **Fallbacks:** open gap: under reduced motion no lantern shows and nothing replaces it. Add a plain confirmation line. No JavaScript: the form only reloads the page and sends nothing (inferred); the plain email link under it still works.
- **Pitfalls:** the delay was cut from 1600 to 900 ms because Safari prompts if mail opens over 1 s after the click (not verified on a device).
- **Reuse:** "your message visibly leaves" suits any form.

```css
@keyframes lantern {
  0% { transform: translate(0,4rem) scale(.5); opacity:0 } 8% { transform:none; opacity:1 }
  30% { transform: translate(1rem,-1rem) rotate(2deg) }
  60% { transform: translate(6rem,-40svh) scale(.7) rotate(-4deg); opacity:1 }
  100% { transform: translate(16rem,-110svh) scale(.3) rotate(5deg); opacity:0 } }
```

### Pennant burst
- **Where:** Insurer, after a completed form or checkout, or a quiz score of 80% or more.
- **Sees:** 18 small slanted flags thrown up once, falling and fading. It replaces confetti with the brand's own shape.
- **Built:** `pennant-burst.tsx`, Web Animations API, 1500 to 1900 ms, with fixed pseudo-random offsets.
- **Cost:** 18 elements for 2 s, no library.
- **Fallbacks:** nothing under reduced motion or pause. `aria-hidden`, `pointer-events: none`.
- **Pitfalls:** mount it only after a real success.
- **Reuse:** drop-in; change the shape.

```js
const side = i / (n - 1) * 2 - 1, x = side * 190 + (i * 37) % 40 - 20;
const up = 150 + (i * 53) % 90 - Math.abs(side) * 60, turn = side * 160 + (i * 71) % 120;
flag.animate([{ transform: 'scaleX(0)', opacity: 1 },
  { transform: `translate(${x*.8}px, ${-up}px) rotate(${turn*.6}deg)`, offset: .4, opacity: 1 },
  { transform: `translate(${x}px, 60px) rotate(${turn}deg)`, opacity: 0 }],
  { duration: 1500 + (i * 97) % 400, delay: (i % 5) * 25, fill: 'backwards' });
// each flag is 1.5rem x .5rem with skewX(-24deg); ease out on the way up, ease in on the way down
```

### Carved companion
- **Where:** Studio: hero, services, contact and the 404 page. On portrait screens it is not in services, and in the hero only on tablets.
- **Sees:** a small glazed animal with one ear mended in gold. It hops, looks round at a visitor who points at it and stays put, and hops after the pointer where there is no text. Pick it up and drop it: it tips over and rights itself. It dozes after 24 s without attention, is thrown clear when the bowl breaks, and sits inside the finished bowl at contact.
- **Built:** one module of its own in `world/`, no model file. 17 ellipsoids melt into one distance field, marching cubes turn it into a mesh, and each vertex is then moved onto the true surface so a coarse 48-cell grid looks smooth. Face, paws and crackle are painted in the shader. It moves as one solid piece, so there is no skeleton. A small set of moods like the [mascot](#capybara-mascot) runs it.
- **Cost:** 28 KB source, 13 KB gzip, loaded after the scene is ready. Carving takes about .1 to .5 s in turns of about 10 ms. Its share of a frame is not settled: a median of 1.2 ms on a busy machine.
- **Fallbacks:** one constant switches it off, and then its code is not downloaded. Reduced motion: it sits still. No WebGL: it is not there.
- **Pitfalls:**
  - Keep it off the text: each section has a box beside the words, in screen units. A test runs three minutes of wandering.
  - It can pass through a shard for a moment while thrown clear (open).
  - It seemed to float in the phone hero, where no sand shows. Fix: leave it out there.
  - Dragging has no keyboard way, and touch dragging was not tested.
- **Reuse:** the carving method, with other ellipsoids. The behaviour assumes something in the middle to avoid.

```js
let d = 9;                                               // smooth union of ellipsoids
for (const l of lumps) { const e = ellipsoid(l, x, y, z), h = l.soft && Math.max(l.soft - Math.abs(d - e), 0) / l.soft;
  d = Math.min(d, e) - h * h * l.soft / 4; }
```

### Same break again: saved cracks and a challenge link
- **Where:** Studio.
- **Sees:** your break is still there after a reload. After mending it you can copy a link; whoever opens it gets the same break and one line that invites them to mend it.
- **Built:** `lib/share.ts` with a test. The break is `seed.count.x.y`, a few digits, used both in `localStorage` and after `#break=` in the address. The link wins over storage.
- **Cost:** a few lines, no server. A fragment is not sent to the server.
- **Fallbacks:** blocked storage: the toy works and forgets. No clipboard: the link appears in a selected field.
- **Pitfalls:**
  - Treat both sources as hostile: a strict pattern, then ranges, then ignore.
  - Keep the hit point in whole thousandths, or the link gives a slightly different cut.
  - Listen for `hashchange`, for links opened in a tab that already shows the site.
  - When the visitor makes a new break, remove the old one from the address.
- **Reuse:** any toy whose state comes from a seed.

```js
if (!/^\d{1,5}\.\d{1,2}(\.-?\d{1,4}\.-?\d{1,4})?$/.test(code)) return;
const [seed, count, x, y] = code.split(".").map(Number);
if (count < 8 || count > 17 || (x !== undefined && Math.hypot(x, y) > 1000)) return;
```

### Share card from the live scene
- **Where:** Studio, after mending.
- **Sees:** a 1080x1350 picture of your own mended bowl, close up, with its number, your result and the dare. The companion is on it only when it sits in the bowl. It opens the share sheet, or downloads.
- **Built:** `picture()` in `engine.ts` resizes the renderer to the card, moves to a portrait camera, draws one frame, and puts everything back in a microtask. `drawCard()` copies it to a 2D canvas and adds the words. The rest is as in the [scorecard](#shareable-scorecard).
- **Cost:** one extra frame, no library, nothing uploaded.
- **Fallbacks:** no file sharing: it downloads. Without WebGL there is no toy, so no card.
- **Pitfalls:**
  - A WebGL canvas is empty after its task. Copy it before the first `await`.
  - Drawing the card moved the companion on screen. Fix: hide or keep it for that one frame, and do not step it.
  - Cropping the page's own view gave a tiny bowl on phones. Fix: a separate close-up.
  - The share sheet was tested only with a stand-in.
- **Reuse:** drop-in idea for any 3D scene the visitor changes.

### The missing piece (404)
- **Where:** Studio, page not found.
- **Sees:** one large shard lies in the raked sand, with the companion beside it. It can be picked up, turned and put down somewhere else. The words say the piece is missing, and a plain link goes home.
- **Built:** a stop named `lone` in the same scene. The other shards sink under the sand.
- **Cost:** nothing beyond the scene.
- **Fallbacks:** the text and the link need no script. The status is a real 404.
- **Pitfalls:** the companion covered part of the shard. Fix: it sits behind it, so the whole outline shows.
- **Reuse:** show one part of the site's main object as the thing that is lost. For a drawn or [Rive](techniques.md#55-rive) character instead, see [Rive's error pages](https://rive.app/blog/8-error-pages-made-with-rive).

## Sound

### Ambient jazz, synthesised
- **Where:** Portfolio, a music-note button in the nav. Off by default.
- **Sees and hears:** electric piano, bass, brushes and sparse vibraphone. It plays on across pages, pauses in a hidden tab and is not remembered between visits.
- **Built:** `lib/jazz.ts` with a test. Web Audio only: 72 bpm, swing 0.64, 12 chords, five phrases with a small Markov chain. A scheduler wakes every 120 ms and books 500 ms ahead.
- **Cost:** 11 KB source, no audio files.
- **Fallbacks:** starts only on a click, which autoplay rules require.
- **Pitfalls:** never replay missed beats after a stall (the `if` in the sketch). The bass may be faint on phone speakers. The iPhone silent-switch setting is not verified on a device, and the mix was balanced from measurements, not by ear.
- **Reuse:** drop-in. `composer()` and `band()` are separate, so another style needs only a new score.

```js
const book = () => {
  if (next < ctx.currentTime) next = ctx.currentTime + 0.05;   // never replay missed beats
  while (next < ctx.currentTime + 0.5) { play(next, score(beat++)); next += BEAT; }
};
timer = setInterval(book, 120);
```

### Struck clay and plucked notes
- **Where:** Studio, a "Play sound" button (then "Mute sound"). Off on every visit.
- **Sees and hears:** a dry crack and falling crumbs when the bowl breaks, a clay tap when a shard is touched, and a plucked note for each shard seated, one step higher each time. So mending by hand plays a tune. A quiet stray note now and then.
- **Built:** `lib/sound.ts`, 3.5 KB source, Web Audio only. Clay is four sines at 1, 2.32, 3.87 and 5.4 times the pitch. The crack is .35 s of fading noise through a 2100 Hz band-pass. Notes come from an eight-note Japanese scale on D. A compressor sits at the end.
- **Cost:** no audio files.
- **Fallbacks:** the audio context is made only by the button. Nothing depends on sound.
- **Pitfalls:** nobody has listened to it yet, so treat the mix as untested. Do not read `audio.state` for the label: a new context inside a click may already say "running".
- **Reuse:** the rising note suits any task with steps.

```js
const clay = (f, level) => [[1,1],[2.32,.6],[3.87,.34],[5.4,.18]].forEach(([m, a]) => tone(f * m, level * a, .9 / m));
const join = () => pluck(SCALE[step++ % SCALE.length] * 1.5);      // back to 0 when it breaks or is whole
```

## Credits

Portfolio's footer thanks the sites whose ideas it borrowed: a racing driver's site (portrait painting), Emotion Agency (morphing particles, contact as a place), GoodGrowth (fading cursor wake), Loopsii (demos on the page), Color Hunt and three.js. The links are in `components/PondContact.tsx`. Credit ideas when reusing them, and never take the assets.
