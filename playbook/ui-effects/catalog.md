# Built effects, part 1: scenes, pointer, characters, sound

Every effect of these kinds that my sites already have. Part 2, [catalog-motion.md](catalog-motion.md), covers arrivals, scroll, page changes, controls and demos. [recipes.md](recipes.md) has the numbers to rebuild the four biggest ones.

**How sure this is.** Written on 2026-12-25 from the source code, commits and code comments. Nobody watched the effects while writing this, so every "Sees" line is read from code. Browser, phone and Safari behaviour, frame rates and sound quality are not verified unless a line says so.

| Name used here | Site | Stack |
|---|---|---|
| **Portfolio** | [yashsarang.com](https://yashsarang.com). Paths are under `app/` in its repo | Next.js 15, React 19, Tailwind 4, three.js 0.188, no animation library |
| **Insurer** | An insurance company website. Private repo. Whether the version read here is live is not verified | Next.js, plain CSS motion, no animation library |
| **Startup** | My startup's marketing site. Private repo | Next.js, React, the `motion` library |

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

## Credits

Portfolio's footer thanks the sites whose ideas it borrowed: a racing driver's site (portrait painting), Emotion Agency (morphing particles, contact as a place), GoodGrowth (fading cursor wake), Loopsii (demos on the page), Color Hunt and three.js. The links are in `components/PondContact.tsx`. Credit ideas when reusing them, and never take the assets.
