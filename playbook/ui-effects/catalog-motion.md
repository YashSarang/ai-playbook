# Built effects, part 2: arrivals, scroll, page changes, controls, demos

Part 1 is [catalog.md](catalog.md): it defines the site names (**Portfolio**, **Insurer**, **Startup**, **Studio**, **Exchange**) and how sure these notes are. The same limits apply here: read from source on 2026-12-25, not watched in a browser.

Contents: [Shared rules](#shared-rules) · [Arrivals and text](#arrivals-and-text) · [Scroll](#scroll) · [Page and theme changes](#page-and-theme-changes) · [Navigation and controls](#navigation-and-controls) · [Demos and data](#demos-and-data) · [Illustration](#illustration) · [Retired](#retired)

## Shared rules

### Motion tokens
- **Where:** Insurer. Portfolio follows similar numbers without naming them.
- **Sees:** movement that feels like one system.
- **Built:** CSS variables. Every effect uses one of these:

| Token | Value | Use |
|---|---|---|
| tap | 120 ms | Press |
| hover | 200 ms | Hover, small swaps |
| reveal | 450 ms | Text settling, button flood |
| show | 700 ms | Headings, folds, underlines |
| voyage | 1100 ms | Rolling figures |
| gap | 70 ms | Stagger between neighbours, 5 or 6 steps at most |
| ease | `cubic-bezier(.22,1,.36,1)` | Arriving |
| swell | `cubic-bezier(.5,.05,.25,1)` | Sheets of colour crossing |
| ebb | `cubic-bezier(.5,0,.9,.4)` | Leaving |
| spring | `linear(...)`, 4.6% overshoot; fallback `cubic-bezier(.3,1.4,.5,1)` | Answering a hand |

- **Portfolio's ranges:** 70 to 90 ms to react, 220 to 500 ms to follow, about 1 s to morph. CSS: 100 to 200 ms feedback, 300 to 450 ms state, 1 to 1.6 s reveal, 2 to 4 s idle loops.
- **Startup's springs:** pills 380 to 400 / 30 to 32, panels 120 to 260 / 18 to 30. Stagger .05 to .06 s for words, .08 to .1 s for cards.
- **Cost, fallbacks:** none.
- **Pitfalls:** animate `transform`, `opacity` and `clip-path` only. For per-frame easing use `1 - Math.exp(-dt/tau)` with a capped `dt`, or speed changes with the refresh rate.
- **Reuse:** copy the table into a new site's CSS before the first effect.

### Pause, calm and reduced motion
- **Where:** Insurer has all three. Studio and Exchange have pause and reduced motion. Portfolio and Startup have reduced motion only.
- **Sees:** a pause button on pages with constant movement. Weak devices get a quieter site without asking.
- **Built:** `motion-toggle.tsx` sets `html[data-motion-paused]` and `aria-pressed`. `html[data-motion-calm]` is set when `navigator.deviceMemory <= 3` or `connection.saveData`. Movement sits inside `@media (prefers-reduced-motion: no-preference)`.
- **Cost:** two attributes and a few selectors.
- **Fallbacks:** what each state does on Insurer:

| State | Arrivals | Loops | WebGL sea | Pointer ribbon | Page wave | Scroll-linked |
|---|---|---|---|---|---|---|
| No JavaScript | Visible, static | CSS loops run | SVG waves | None | None (inferred) | CSS ones run |
| Reduced motion | None | Off | One frame | Off | Instant | Off |
| Paused | Released | Paused | Stops | Cleared | Still plays | Off or still |
| Calm | Still play | Off | Still | Off | 240 ms fade | Off or still |

- **Studio:** pause stops the drawing loop itself, not only the movement, and the CSS hovers still work. Touching the toy starts it again. Under reduced motion there is no loop, so the pause button is not shown. A change of the system setting is followed live.
- **Exchange:** one button stops the clock, the tour, the other members' orders, the points of light and every loop. Trades in progress still finish, and a change of screen still plays. Under reduced motion the tour becomes six still stops, the light moves in half-hour steps and nothing takes longer than a 150 ms fade. The setting is followed live.
- **Pitfalls:** pausing must release blocks that are still waiting to appear. Portfolio reads the reduced-motion setting once, so a change needs a reload. On Startup, `<MotionConfig reducedMotion="user">` stops transform and layout animation only: opacity, size, `pathLength` and scroll-bound values still move.
- **Reuse:** all of it, on every site.

## Arrivals and text

### Arrival system
- **Where:** Insurer, whole site.
- **Sees:** blocks rise into place the first time they are scrolled to, and neighbours follow each other.
- **Built:** `motion-root.tsx`, once in the layout. One IntersectionObserver for the page, data attributes, and CSS `animation ... backwards`. The base CSS is the finished state; only the script hides anything.
- **Cost:** one observer, one more as a safety net, and two MutationObservers (added blocks, the pause button). No library.
- **Fallbacks:** no JavaScript, reduced motion or paused: everything is visible. Print forces opacity 1.
- **Pitfalls:**
  - Jumping to the page end skipped blocks. Fix: a huge top margin.
  - A block near the page end never reached its line. Fix: a 600 ms safety timeout.
  - Hide with opacity, never `clip-path`: a clipped photo counts as off screen and may not load.
  - Never hide off-screen items in swipe rows. `:focus-within` must show a waiting block.
- **Reuse:** the first thing to port to any content site. The CSS and the script's rules: [rebuild recipe](recipes.md#arrival-system).

```js
const io = new IntersectionObserver(es => es.filter(e => e.isIntersecting)
  .sort(byTopThenLeft).forEach((e, i) => play(e.target, i)),
  { rootMargin: '100000px 0px -10% 0px' });
for (const el of targets)
  if (el.getBoundingClientRect().top >= innerHeight * 0.9) {
    el.dataset.tide = 'wait'; io.observe(el);
  }
const play = (el, i) => { io.unobserve(el);
  el.style.setProperty('--n', Math.min(i, 5)); el.dataset.tide = 'in'; };
```

### Arrivals chosen by content
- **Where:** Insurer.
- **Sees:** plain text settles (1.25rem and a fade, 450 ms). Big headings drain in behind a wave edge (560 ms). List rows get a wash of colour (900 ms). Large photos are unveiled while they scale from 1.14 to 1. Small photos unfold behind a slanted edge (700 ms). Ticks and underlines draw left to right.
- **Built:** CSS `:has()` picks the movement from what the block holds.
- **Cost:** CSS only.
- **Fallbacks:** as the arrival system.
- **Pitfalls:** the heading arrived after its paragraph. Fix: its siblings wait an extra 120 ms.
- **Reuse:** neighbouring sections stop moving the same way, with no per-page code.

```css
[data-tide='in']:has(> :is(.x-h1, .x-h2)) { animation: none; }
[data-tide='in'] > :is(.x-h1, .x-h2) { animation: surface 560ms var(--ease) var(--at) backwards; }
[data-tide='in'] > :is(.x-h1, .x-h2) ~ * { animation-delay: calc(var(--at) + 120ms); }
```

### Word-by-word headline
- **Where:** Insurer hero (CSS only) and Startup (`motion`).
- **Sees:** words rise from behind a clipped baseline, one after another.
- **Built:** Insurer: `rise.tsx`, a server component that wraps each word; 700 ms, delay `60ms + i*50ms`. Startup: `WordReveal` in `reveal.tsx`; .7 s, delay .06 s per word, once, with an `sr-only` copy.
- **Cost:** the CSS version ships no JavaScript.
- **Fallbacks:** the CSS version is static under reduced motion. Its text is never transparent, which is good for the largest-paint time. The Startup version leaves the headline invisible without JavaScript (inferred).
- **Pitfalls:** with `motion`, put the in-view trigger on the wrapper, because clipped words never report as visible. Words become `inline-block`, so hyphenated titles may wrap differently (not verified).
- **Reuse:** take the CSS version.

```tsx
String(node).split(/(\s+)/).map(p => /^\s+$/.test(p) ? p
  : <span className="x-word" style={{ '--i': i++ }}>{p}</span>)
```
```css
.x-hero .x-word { display: inline-block;
  animation: rise 700ms var(--ease) calc(60ms + var(--i) * 50ms) backwards; }
@keyframes rise { from { transform: translateY(.9em); clip-path: inset(-20% -10% 100% -10%); }
  to { clip-path: inset(-20% -10% -45% -10%); } }   /* needed: inset() cannot blend to none */
```

### Hero entrance that protects the first paint
- **Where:** Insurer.
- **Sees:** the intro and buttons slide up without fading. The photo starts about half shown behind a wave edge and eases back from 1.14 scale (600 ms).
- **Built:** CSS only. The largest picture is on screen in the first frame.
- **Cost:** CSS only. The gain in paint time is not verified.
- **Fallbacks:** static under reduced motion.
- **Pitfalls:** never fade the largest element in from zero.
- **Reuse:** the rule applies to every hero.

### Rolling digits
- **Where:** Insurer.
- **Sees:** a figure's digits roll into place the first time it is scrolled to.
- **Built:** `count-up.tsx`. The real text stays. `Range.getBoundingClientRect()` gives each digit's box, digit columns sit on top, and `element.animate()` moves them for `1100 + i*90` ms. The overlay is then removed.
- **Cost:** short, no library.
- **Fallbacks:** figures on screen at load stay still. No roll under reduced motion or pause.
- **Pitfalls:** wait for the parent's arrival, or it rolls while invisible. Clip only digit cells, because commas hang lower. Do not roll years, "24/7" or phone numbers. Never roll an invented figure.
- **Exchange's version:** `ui/Figure.tsx`, for figures that change while you watch. Each digit is a column of 0 to 9 moved by `translateY(-n * 10%)` in 1100 ms, with the real number as hidden text. Key the digits from the right, so 99 to 100 adds one in front. Its figures are demo data and labelled so.
- **Reuse:** drop-in for real numbers.

```js
range.setStart(text, i); range.setEnd(text, i + 1);
const r = range.getBoundingClientRect();           // exact glyph box
const stop = 10 + Number(value[i]);                // one full turn, then land
strip.animate([{ transform: 'none' },
  { transform: `translateY(${-stop * r.height}px)` }],
  { duration: 1100 + i * 90, easing: EASE, fill: 'forwards' });
```

### Mount-only movement
- **Where:** Insurer menus, chat, forms, quiz and dialogs.
- **Sees:** panels rise (55 ms stagger), slide in or open behind a slanted edge. A wrong answer shakes for 320 ms.
- **Built:** CSS classes that play when the element mounts. No observer. Menus are cut to 320 ms and are all in within 500 ms.
- **Cost:** CSS only.
- **Fallbacks:** instant under reduced motion.
- **Pitfalls:** never remount an input to replay an animation. Keep `aria-live` elements mounted. A total blinked on every keystroke because it was keyed by its value (from code and plan; the blink itself not verified). Fix: key by the number of items.
- **Reuse:** drop-in.

### Fade-up reveal
- **Where:** Startup.
- **Sees:** blocks fade up 24 px, once.
- **Built:** `Reveal` in `reveal.tsx`, `motion`, .6 s, margin -10%.
- **Cost:** part of `motion`.
- **Fallbacks:** weak: hidden without JavaScript (inferred), and the fade stays under reduced motion.
- **Pitfalls:** the same movement everywhere looks like a template. Prefer the arrival system above.
- **Reuse:** only where `motion` is already loaded.

### Text halo over a moving scene
- **Where:** Studio, all text that stands on the live scene.
- **Sees:** nothing at rest, or a faint soft edge. When the bowl passes behind the words between two sections, they stay readable.
- **Built:** `Section.module.css`. Stacked `text-shadow`s in the ground colour of the section, tighter on big headings, doubled by day and on phones where the object crosses the text. Phones also get a tinted ground with a soft top edge.
- **Cost:** CSS only. Its effect on frame rate was not measured.
- **Fallbacks:** none needed.
- **Pitfalls:** before it, contrast fell to about 1.2. Judging by eye missed failures: [measure it on real pixels](techniques.md#70-contrast-measured-on-real-pixels). After the fixes no measured line fails, on home and the work page. The privacy and 404 pages were not measured. By day on a phone one heading still dips to about 2.0 for a moment while the room changes colour (open).
- **Reuse:** drop-in, with one `--ground` variable per section.

```css
--thin: 0 0 .1em var(--ground), 0 0 .2em var(--ground), 0 0 .35em var(--ground);
--wide: 0 0 .5em var(--ground), 0 0 .5em var(--ground), 0 0 .7em var(--ground);
text-shadow: var(--thin), var(--wide);
```

## Scroll

### Boat strip: scroll progress in the header
- **Where:** Insurer header.
- **Sees:** a tiny boat rocks along the header's bottom edge as the page scrolls, drawing a wake. It fades at 95%, where the footer boat takes over.
- **Built:** `voyage-line.tsx`. Pure CSS, `animation-timeline: scroll(root block)`.
- **Cost:** no script.
- **Fallbacks:** not shown without scroll timelines, or under reduced motion, pause or calm.
- **Pitfalls:** the line crossed page text. Fix: an empty 1rem strip of its own, which stays when the header hides. A page too short to scroll has no timeline, so the base state must be clipped away.
- **Reuse:** drop-in; swap the boat for something the brand owns.

```css
@supports (animation-timeline: scroll()) {
  .voyage { position:absolute; inset:auto 0 0; height:1rem; overflow-x:clip; pointer-events:none; z-index:-1; }
  .voyage-run { position:absolute; inset:0; animation: run linear both; animation-timeline: scroll(root block); }
  .header-away { transform: translateY(calc(-100% + 1rem)); }
}
@keyframes run { to { transform: translateX(calc(100% - 1rem)); } }
```

### Boat docks on the footer
- **Where:** Insurer footer.
- **Sees:** the boat slides in and settles on the footer wave; link columns settle one after another.
- **Built:** CSS `view()` timeline from `translateX(-22vw) rotate(-5deg)`, range `entry 0% entry 14rem`.
- **Cost:** no script.
- **Fallbacks:** the base style is the docked boat.
- **Pitfalls:** none recorded.
- **Reuse:** an ending for any object that travels down the page.

### Two-layer section waves
- **Where:** Insurer section edges.
- **Sees:** each wavy edge is two layers that slide apart as you scroll.
- **Built:** `wave.tsx`, CSS `view-timeline` on the `svg` (a path has no box). `scaleX(1.25)`, travel -9% to 0, back layer reversed at opacity .4.
- **Cost:** no script.
- **Fallbacks:** still when unsupported, paused or calm.
- **Pitfalls:** travel 20% at most, or an edge shows.
- **Reuse:** drop-in with any wide divider shape.

### Course ribbon
- **Where:** Insurer, two-column lists.
- **Sees:** a twisting ribbon with a red tip runs down the gutter as you read, and undraws going back.
- **Built:** `course-ribbon.tsx`. A tiled SVG revealed by `clip-path` on a `view-timeline`. Range `entry 35% exit 35%` keeps the tip about two thirds down.
- **Cost:** CSS only.
- **Fallbacks:** hidden under 1024 px. Whole and still when unsupported, paused or calm.
- **Pitfalls:** tile with `background-repeat: no-repeat round`, so the twists keep one length.
- **Reuse:** any two-column list with four or more rows.

```css
.course { position:absolute; inset:0 auto 0 50%; view-timeline: --course block; }
.course > * { animation: draw linear both; animation-timeline: --course; animation-range: entry 35% exit 35%; }
@keyframes draw { from { clip-path: inset(0 0 100% 0); } to { clip-path: inset(0); } }
```

### Step ribbon and flow arrows
- **Where:** Insurer, numbered steps and a flow diagram.
- **Sees:** steps arrive 1, 2, 3, and a slanted ribbon reaches from each number to the next. In the diagram each party arrives, then the arrow to the next is drawn.
- **Built:** an absolute span as wide as the grid gap, `skewX(-24deg)`, revealed by `clip-path`, 130 ms per step (240 ms in the diagram).
- **Cost:** CSS only.
- **Fallbacks:** visible and still. Under 1024 px it stops at its own column.
- **Pitfalls:** the line assumes the grid gap. Use it only for real sequences.
- **Reuse:** drop-in for "how it works".

### Phrase strip that answers the scroll
- **Where:** Insurer (CSS loop plus script) and Startup (`motion`).
- **Sees:** big phrases drift. While you scroll they run faster and lean. On Startup, scrolling up reverses them.
- **Built:** Insurer: `marquee.tsx`, a 48 s CSS loop over four copies; the script changes the playback rate (up to 4x) and skew (up to 5 degrees). Startup: `velocity-marquee.tsx`, spring 400/50, skew 8 degrees, two copies.
- **Cost:** Insurer: frames only while on screen and moving. Startup: every frame, even off screen.
- **Fallbacks:** Insurer pauses on hover and with the pause button; screen readers get one list. Startup has no pause control (open gap). Under reduced motion it stops drifting but still leans with the scroll.
- **Pitfalls:** never set a negative playback rate, because the animation ends. Two copies may leave a gap on very wide screens (not verified).
- **Reuse:** take the Insurer version.

```js
speed += (v - speed) * (1 - Math.exp(-dt * 8));
track.getAnimations()[0]?.updatePlaybackRate(1 + Math.min(3, Math.abs(speed) / 700));
wrap.style.transform = `skewX(${clamp(speed / 400, 5)}deg)`;
```

### Stacking cards
- **Where:** Portfolio project cards.
- **Sees:** three coloured cards stick and pile up, each 1.25rem lower.
- **Built:** CSS `position: sticky`, only from 1024x760 up.
- **Cost:** CSS only.
- **Fallbacks:** none needed.
- **Pitfalls:** gate it by height too, or a tall card never shows its end.
- **Reuse:** drop-in.

```css
.deck { position: sticky; top: calc(5.5rem + var(--i) * 1.25rem); min-height: min(76svh, 46rem); }
```

### Pinned walkthrough
- **Where:** Startup.
- **Sees:** the section holds still while scrolling steps through a workflow; the panel swaps and a log grows. Stage buttons jump.
- **Built:** `workflow-scroll.tsx`. A 420vh wrapper with a sticky child; progress is floored to a stage. Panels swap in .3 s.
- **Cost:** `motion`.
- **Fallbacks:** no pin on small screens. Pin and fades stay under reduced motion.
- **Pitfalls:** keep the stage buttons, or keyboard users must scroll through everything.
- **Reuse:** one per site, for a real process.

```js
useMotionValueEvent(scrollYProgress,'change', p => setActive(Math.min(n-1, Math.floor(p*n))));
const jump = i => scrollTo({ top: top + (height - innerHeight) * (i+.5)/n });
```

### Strike-through list
- **Where:** Startup.
- **Sees:** scrolling strikes out a list of chores line by line, then the closing line lights up.
- **Built:** `chore-strike.tsx`. `background-size` from 0 to 100% by .11em, with `box-decoration-clone`, so it follows wrapped lines.
- **Cost:** tiny.
- **Fallbacks:** the list stays readable. Scroll-bound values still move under reduced motion.
- **Pitfalls:** none recorded.
- **Reuse:** drop-in, and the reader sets the pace.

```js
const size = useTransform(progress, [i/(n+1), (i+1)/(n+1)], ['0% .11em','100% .11em']);
// span: linear-gradient(currentColor,currentColor), no-repeat, 0 58%, box-decoration-clone
```

### Reading focus
- **Where:** Startup, a long letter.
- **Sees:** each paragraph brightens from .3 to 1 as it nears the middle of the screen.
- **Built:** scroll-bound opacity between `start 85%` and `start 45%`.
- **Cost:** `motion`.
- **Fallbacks:** dim but readable without JavaScript.
- **Pitfalls:** contrast at .3 is a risk. Start higher.
- **Reuse:** one passage per site.

### Drawn timeline
- **Where:** Startup.
- **Sees:** a spine grows with the scroll and items slide in 16 px.
- **Built:** `draw-timeline.tsx`, `scaleY` on spring 120/30.
- **Cost:** `motion`.
- **Fallbacks:** weak: items are invisible without JavaScript.
- **Pitfalls:** as above; make the finished state the base.
- **Reuse:** the course ribbon does this in CSS.

### Parallax arches
- **Where:** Startup.
- **Sees:** nested arches rotate and drift with the scroll while an outline draws.
- **Built:** `gate-arches.tsx`, SVG with `pathLength` 0 to 1 over .1 to .6 of the scroll.
- **Cost:** `motion`.
- **Fallbacks:** reduced motion is not handled (open gap).
- **Pitfalls:** the shapes are a brand motif. Redraw them for another site.
- **Reuse:** the technique only.

### Footer wordmark fill
- **Where:** Startup footer.
- **Sees:** the huge wordmark fills with colour from left to right as you reach the end.
- **Built:** `footer-wordmark.tsx`. Two masked layers of one SVG; the top one's `clip-path` is bound to the scroll.
- **Cost:** `motion`, or a CSS `view()` timeline.
- **Fallbacks:** reduced motion is not handled (open gap).
- **Pitfalls:** none recorded.
- **Reuse:** drop-in with any logo.

```js
const clip = useTransform(scrollYProgress, [0,1], ['inset(0 100% 0 0)','inset(0 0% 0 0)']);
// <div style={{maskImage:url}}/> + <motion.div style={{maskImage:url, clipPath: clip}}/>
```

### Career chart linked to the list
- **Where:** Portfolio.
- **Sees:** a small sticky chart of every role. The active role's bar thickens and other list items dim. Click a bar to scroll to that role.
- **Built:** `components/Career.tsx`. An IntersectionObserver on the middle line of the screen; months parsed from the period text.
- **Cost:** no library.
- **Fallbacks:** static without JavaScript. Sticky and dimming on large screens only.
- **Pitfalls:** none recorded.
- **Reuse:** any dated timeline or process.

```js
new IntersectionObserver(cb, { rootMargin: "-45% 0px -45% 0px" })   // the middle line of the screen
```

### Reading progress and contents marker
- **Where:** Portfolio posts and Insurer articles.
- **Sees:** Portfolio: a 4 px gradient progress bar, a contents list that highlights the current heading, sections that collapse. Insurer: a small flag slides beside the current heading.
- **Built:** `blog/[id]/Post.tsx` and `toc-ribbon.tsx`. One IntersectionObserver each; the flag moves by transform only.
- **Cost:** small.
- **Fallbacks:** the contents list still links. Hidden on narrow screens on Portfolio.
- **Pitfalls:** progress kept in React state re-parsed the whole article on each scroll tick. Fix: write straight to the bar's style. A clicked last heading must keep the mark.
- **Reuse:** drop-in. Body text itself never moves.

## Page and theme changes

### Page-change wave
- **Where:** Insurer, every navigation.
- **Sees:** a two-colour wave rises up the screen in 640 ms with the new page behind it. The header stays put, and a card's icon grows into the next page's photo.
- **Built:** `page-fade.tsx`, `morph.tsx`. React `<ViewTransition>` keyed by path. Wave edges are `clip-path: polygon()` with about 30 points from a sine. The coloured front runs 520 ms, ahead of the page.
- **Cost:** CSS and the browser's snapshots, no library.
- **Fallbacks:** calm: a 240 ms fade. Reduced motion or unsupported: instant.
- **Pitfalls:**
  - Several waves per navigation, from late-loading sections. Fix: key by path and wrap children in one `div`.
  - The snapshot is as tall as the page. Fix: size the wave in `vh` and offset it by `scrollY`, set in `useLayoutEffect`.
  - A white hole at the footer. Fix: different `view-transition-name`s for the old and new footer.
  - The overlay took clicks. Fix: `pointer-events: none`.
  - The wave covered the fixed header. Fix: give the header its own name and z-index. Give the new page a background colour.
- **Reuse:** the structure ports; draw a new edge shape. Full CSS and the wave generator: [rebuild recipe](recipes.md#page-change-wave).

```css
::view-transition-new(.page-in) { background:#fff; animation: turn 640ms var(--swell) both; }
::view-transition-image-pair(.page-in) { background: linear-gradient(...) 0 var(--tide-y) / 100% 130vh no-repeat;
  animation: front 520ms var(--swell) both; }
::view-transition-old(.page-out) { animation: sink 640ms var(--swell) both; }
/* front and turn go from one wave polygon to another with the same number of points; sink is translateY(-4vh) */
::view-transition { pointer-events: none; }
```

### Theme that recolours every scene
- **Where:** Portfolio, dark by default.
- **Sees:** the switch is instant and every canvas recolours live. There is no wipe.
- **Built:** `context/ThemeContext.tsx`, a `.dark` class and seven colour variables. Canvases read the variables and watch the class.
- **Cost:** none to speak of.
- **Fallbacks:** without JavaScript the site is light.
- **Pitfalls:** set the class in an inline script before first paint, or the wrong theme flashes. Blocked storage crashed the site (fix: `try` around every access).
- **Reuse:** drop-in.

```js
const recolor = () => { const css = getComputedStyle(document.documentElement);
  uniform.value.set(css.getPropertyValue("--long").trim()); };
new MutationObserver(recolor).observe(document.documentElement, { attributeFilter: ["class"] });
```

### Day and night switch
- **Where:** Studio, a button in the bottom bar ("Switch to day" or "Switch to night"; "Day" or "Night" on phones) and a menu command. Night by default; the choice is remembered. It does not follow the visitor's clock.
- **Sees:** the whole scene changes light, sky and sand, and the page's colours follow. The change is instant.
- **Built:** `html[data-hour]`, with colours per time and per room in `globals.css`. `stage.ts` has two sets of sun, fill, reflections and bloom.
- **Cost:** none to speak of.
- **Fallbacks:** an inline script in the head sets it before the first paint. Each time has its own still picture for browsers without WebGL.
- **Pitfalls:** by day a dark room can come up behind dark words, so the [text halo](#text-halo-over-a-moving-scene) is denser. Measure contrast in both.
- **Reuse:** the pattern, with the [theme that recolours every scene](#theme-that-recolours-every-scene).

### Two palettes with fixed meanings
- **Where:** Exchange. Dark ("After rain") and light ("Washed morning").
- **Sees:** deep wet teal or pale washed blue. In both, ochre is selling, blue is buying and pink is "written to the record". No other meaning in the data has a colour.
- **Built:** nine variables in `globals.css` under `html[data-theme]`; the scene has its own key frames per theme. Failure, warning and held money use an icon, words and a hatch, not a new hue.

| | Ground | Text | Sell | Buy | Sealed | Main button |
|---|---|---|---|---|---|---|
| Dark | `#14303d` | `#f3f1e4` | `#cc8a14` | `#4c93dc` | `#db5c93` | `#f6b73c` |
| Light | `#cfe3e8` | `#12303b` | `#b56c00` | `#1f6fc4` | `#b23268` | `#12303b` |

- **Cost:** none to speak of.
- **Fallbacks:** a script in the head sets the theme before the first paint: the saved choice, else the system setting. Storage is wrapped in `try`. In forced colours the lost marks were put back, but a light forced palette was not looked at.
- **Pitfalls:** a wrong character in the seal check was boxed in the "sealed" pink. Fix: use the text colour. Text over the scene needs a solid panel behind it.
- **Reuse:** give each data colour one meaning and write it down. Blue and ochre also avoid relying on red against green.

### No preloader
- **Where:** Portfolio.
- **Sees:** no spinner, skeleton or route transition. The backdrop fades in over 1 s, and the hero shows a plain image until its scene is ready.
- **Built:** dynamic `import()` for three.js; a failed import keeps the static picture.
- **Cost, fallbacks:** this is the fallback.
- **Pitfalls:** hide the image only after the scene has decoded it.
- **Reuse:** the default for every site.

## Navigation and controls

### Sliding nav marker
- **Where:** Insurer (plain script) and Startup (`layoutId`, also in two toggles).
- **Sees:** one highlight glides between items instead of each having its own.
- **Built:** Insurer: a 1 px bar moved by `translateX() skewX(-24deg) scaleX(width)`, spring 450 ms, re-placed by a ResizeObserver. Startup: `motion`'s `layoutId`, spring 380 to 400 / 30 to 32.
- **Cost:** one element. `layoutId` needs `motion`.
- **Fallbacks:** Insurer: the active label has a static underline before the script runs.
- **Pitfalls:** coming from nothing, let it grow in place. Exit on a plain ease, because the spring overshoots past zero.
- **Reuse:** very high value per line.

```jsx
{on === id && <motion.span layoutId="pill" transition={{type:'spring',stiffness:400,damping:32}}
  className="absolute inset-0 -z-10 rounded-full bg-white/10" />}
```

### Buttons, links and rows that flood
- **Where:** Insurer (buttons, links, rows) and Portfolio (project rows).
- **Sees:** colour sweeps across on hover or keyboard focus and the text inverts. Underlines leave right and return from the left. Arrows nudge 5 px.
- **Built:** a skewed `::before` on `translateX` (450 ms) for buttons, a `clip-path` for Insurer's rows (450 ms), or an animated `background-size` for Portfolio's. Press is `scale(.97)` on both sites.
- **Cost:** CSS only.
- **Fallbacks:** instant under reduced motion. Insurer's button and link hovers sit inside `(hover: hover)`; its list rows do not.
- **Pitfalls:** white text on white for a moment. Fix: delay the text colour until the colour is under it (100 ms after 130 ms). Disabled buttons must not flood.
- **Reuse:** drop-in.

```css
.wipe { background: linear-gradient(var(--short),var(--short)) no-repeat left / 0 100%;
  transition: background-size .45s cubic-bezier(.2,.8,.2,1), color .2s; }
.wipe:hover, .wipe:focus-visible { background-size: 100% 100%; color: var(--ground); }
```

### Menu made of two shards
- **Where:** Studio, Cmd/Ctrl+K or a "Commands" button.
- **Sees:** two pieces of clay slide together, slightly turned, and gold runs along the crack between them. The chosen row is a cut chip in the opposite colour. It goes to pages and projects, copies the email, mends or breaks the bowl, and switches day, sound and pause. One phrase, typed in full, gets an answer.
- **Built:** `CommandMenu.tsx`. A native `<dialog>` with `showModal()`, ARIA combobox and listbox. Two `clip-path` polygons share one jagged edge, and an SVG path of the same points is the seam. 380 ms for the pieces; the seam starts at 200 ms and takes 500 ms.
- **Cost:** no library.
- **Fallbacks:** reduced motion: it opens at once. Without WebGL the commands for the scene are left out.
- **Pitfalls:** cut the background on a layer behind (`::before`), or the shape clips the focus ring. On portrait screens under 40rem the button is hidden, so phones have no way in; the bar and page links cover what matters.
- **Reuse:** the logic matches the [Portfolio menu](catalog.md#command-menu-with-hidden-commands). Take the split-panel look for any brand with a cut shape.

### Button you hold or press
- **Where:** Studio, bottom bar: "Hold to mend", then "Drop it".
- **Sees:** hold it and the bowl closes while a gold seam fills along the button's foot. Let go early and it drifts apart again. One short press does the whole thing.
- **Built:** `Toy.tsx`, pointer capture. Under 450 ms counts as a click. Both labels share one grid cell, so the button never changes size.
- **Cost:** a few lines.
- **Fallbacks:** Enter, Space and screen readers get the one-press version. Reduced motion: no hold, one press finishes.
- **Pitfalls:** a double click undid itself (fix: ignore presses for 400 ms after the label changes). A held Enter key repeated (fix: ignore `repeat`). Use the event's `timeStamp`, or a busy moment turns a click into a hold.
- **Reuse:** any hold-to-confirm. Never make holding the only way.

### Torn gold stroke and filling cracks
- **Where:** Studio: project rows, service rows, and a project reached by a link.
- **Sees:** a rough brush of gold sweeps behind a huge project name and the text darkens. In services the hairline crack above the row fills with gold, the row moves 12 px, and its shards in the 3D bowl close up and glow.
- **Built:** CSS `scale` from 0 to 1 on a `clip-path` polygon, 420 ms. `rows.ts` keeps one current row: under the mouse, with keyboard focus, or crossing the middle of a touch screen.
- **Cost:** CSS, one observer on touch.
- **Fallbacks:** instant under reduced motion. The rows are normal links and text.
- **Pitfalls:** `:target` does not match after a client-side route change. Fix: set an attribute from `location.hash`.
- **Reuse:** the hook gives phones a hover state for free.

```js
new IntersectionObserver(mark, { rootMargin: "-50% 0px" });   // the row that crosses the middle line
```

### Nudge
- **Where:** Portfolio: the one button worth pressing now, and the music icon while it plays.
- **Sees:** the button breathes.
- **Built:** scale 1.04, 1.3 s, looping.
- **Cost:** CSS only.
- **Fallbacks:** off under reduced motion.
- **Pitfalls:** one at a time, and only at a moment that matters.
- **Reuse:** drop-in.

```css
.nudge { animation: nudge 1.3s ease-in-out infinite; } @keyframes nudge { 50% { transform: scale(1.04); } }
```

### Before-and-after wipe
- **Where:** Startup.
- **Sees:** drag across a quote to uncover the second version.
- **Built:** `clip-path: inset(0 0 0 pos%)` driven by an invisible full-size range input.
- **Cost:** a few lines.
- **Fallbacks:** the keyboard works, because it is a real input.
- **Pitfalls:** none recorded.
- **Reuse:** drop-in before/after slider.

### Header and help button that step aside
- **Where:** Insurer, every page.
- **Sees:** the header hides on the way down and returns on the way up. The floating help button slips away while the page scrolls and comes back at rest.
- **Built:** `header/header.tsx`, `floating-help.tsx`. The header needs 4 px of movement to react, always shows within 8 px of the top, and turns solid after 16 px. The help button moves down 1.5rem and fades in .25 to .35 s, then returns 700 ms after the last scroll.
- **Cost:** one scroll listener each.
- **Fallbacks:** without JavaScript both stay visible (inferred).
- **Pitfalls:** never hide a control that has keyboard focus.
- **Reuse:** drop-in, on any long page.

### Instant list filter
- **Where:** Portfolio blog.
- **Sees:** typing or picking a category filters the articles at once. No match shows "No articles match" and a reset button.
- **Built:** `blog/BlogList.tsx`, React state only, no animation.
- **Cost:** no library.
- **Fallbacks:** the full list is in the page without JavaScript (inferred).
- **Pitfalls:** none recorded.
- **Reuse:** any list short enough to load whole.

### Small control details
- **Where:** Startup and others, as marked. The rest of this entry is Startup, checked by a search of key lines only.
- **Sees:** a stage scrubber that swaps the title sideways (16 px, .25 s); an FAQ that opens on spring 260/30 with a plus turning 45 degrees; a toggle knob that glides; a halo ring on buttons; a nav that turns solid after 24 px; a selected column that lifts 6 px while the others dim to .45.
- **Built:** `motion` layout and springs, and CSS.
- **Cost:** part of `motion`.
- **Fallbacks:** height and opacity changes stay under reduced motion.
- **Pitfalls:** none recorded.
- **Reuse:** as needed.

| More small parts | Site | Values |
|---|---|---|
| Tick a module and its tank fills with liquid | Startup | 0, 50 or 100%, spring 200/24 |
| Menu icon turns into a cross; the phone menu drops in | Startup | .2 s, from 12 px above |
| A feature's icon lifts while the ribbon under it stretches | Insurer | 5 px, 1.35x, spring 450 ms |
| Swipe carousel on native scroll-snap, with slanted bars for dots, and buttons | Insurer | CSS plus a short script |
| A new testimonial washes in behind a wave edge | Insurer | 560 ms, colour fades over 1000 ms |
| Three slanted flags as the chat's typing mark | Insurer | 210 ms between flags |
| Labels on the hero photo bob | Insurer | 6 s loop |
| Loading skeletons pulse | Insurer | CSS |
| Glass nav pill that floats over the page | Portfolio | Items invert on hover |
| My local time in the footer | Portfolio | `toLocaleTimeString` with a time zone, every 10 s |

### Day curve that moves the hour
- **Where:** Exchange, Overview.
- **Sees:** two lines, made and used, drawn up to now. Drag along them, or use the arrow keys, and the hour, the light on the row and the figures follow.
- **Built:** `overview/DayCurve.tsx`. An SVG clipped at the present minute, with a full-size range input on top, in steps of 15 minutes. `aria-valuetext` reads the time and both rates.
- **Cost:** one component, no chart library.
- **Fallbacks:** it is a real input, so the keyboard works. It is disabled during the tour, which owns the clock, and says so.
- **Pitfalls:** starting a vertical scroll on the curve changed the hour. Fix: `touch-action: pan-y`, and hold a touch's value back until the finger moves 8 px sideways or lifts; a cancelled touch changes nothing. Tried with emulated touch only.
- **Reuse:** the range input over a drawing, for any scrubber.

## Demos and data

### Self-running demos
- **Where:** Portfolio project cards.
- **Sees:** an image filter scans the portrait row by row; five models vote Buy, Sell or Wait; a form fills itself and copes when you scramble its fields. Each says what is made up.
- **Built:** `components/ProjectDemos.tsx`. One shared hook runs a timer only while the demo is on screen.
- **Cost:** 10 KB source, no library.
- **Fallbacks:** open gap: the timers ignore reduced motion. Empty without JavaScript.
- **Pitfalls:** the portrait was downloaded twice. Fix: read the hero image after `decode()`.
- **Reuse:** the hook is drop-in. The form filler suits any automation product.

```js
new IntersectionObserver(([e]) => { clearInterval(t); if (e.isIntersecting) t = setInterval(step, ms); })
```

### Workflow demo with approval gates
- **Where:** Startup.
- **Sees:** a sample case advances every 1.5 s and stops at each gate until the visitor clicks Approve. It is labelled "Illustrative".
- **Built:** `case-rail.tsx`: one index and one timeout.
- **Cost:** `motion`.
- **Fallbacks:** open gaps: no pause control, and it still advances under reduced motion.
- **Pitfalls:** use a fixed fake clock to avoid a hydration mismatch.
- **Reuse:** best way to show a product where people stay in control.

```js
useEffect(() => { if (stages[at].gate) return;
  const t = setTimeout(() => setAt(done ? 0 : at+1), done ? step*3 : step);
  return () => clearTimeout(t); }, [at]);
```

### Scripted chat
- **Where:** Insurer (three bubbles) and Startup (typing assistant).
- **Sees:** a short conversation plays once. On Startup the request types itself (22 ms per character) and a result card eases in (.35 s, up 16 px, from .98 scale).
- **Built:** Insurer: CSS delays of 0.2, 1.3 and 2.6 s, started when 60% is visible. Startup: `talk-to-it.tsx`.
- **Cost:** small.
- **Fallbacks:** Insurer: all bubbles shown under reduced motion, and the height never changes. Startup: the text is there for screen readers, but the typing and the fade ignore reduced motion.
- **Pitfalls:** the Startup one starts on mount, so it probably finishes before anyone sees it (inferred). Start it on view.
- **Reuse:** the Insurer timing.

### Counting slider and shrinking bars
- **Where:** Startup.
- **Sees:** move a slider and the figures count to their new value while bars shrink to a cap.
- **Built:** `animate(motionValue, target, .5s)`; bars 1.1 s, .15 s apart.
- **Cost:** `motion`. It animates width, which costs layout.
- **Fallbacks:** not suppressed under reduced motion.
- **Pitfalls:** use `scaleX` for the bars when reusing.
- **Reuse:** any calculator with real inputs.

```js
const mv = useMotionValue(v); const text = useTransform(mv, format);
useEffect(() => animate(mv, v, { duration: .5 }).stop, [v]);
```

### Range bars
- **Where:** Startup.
- **Sees:** bars grow along an axis when seen; hovering a row dims the others.
- **Built:** `spend-ranges.tsx`; width over .9 s, .15 s apart. The dimming is `group-hover:opacity-40 hover:!opacity-100`.
- **Cost:** small.
- **Fallbacks:** weak: the bars ignore reduced motion, and stay empty without JavaScript, though the labels still give the figures.
- **Pitfalls:** animating width costs layout. Use `scaleX` or `clip-path` when reusing.
- **Reuse:** the dimming works on any list.

### Network graph
- **Where:** Startup.
- **Sees:** links draw themselves; hovering or focusing a node lights its links and dims the rest.
- **Built:** SVG with `pathLength`, .9 s, .05 s apart.
- **Cost:** `motion`.
- **Fallbacks:** chips replace the graph on phones.
- **Pitfalls:** it redraws each time it returns to view.
- **Reuse:** for real relationships only.

### Guided tour: run one day
- **Where:** Exchange, one button on the first screen.
- **Sees:** a whole day in six stops: start, the day passes, readings and issue, a trade, retire, seal. A panel at the foot has one caption, a six-part progress track, and Pause, Back, Next and Skip. It ends with three choices: check the seal, trade another day, look around.
- **Built:** `engine/tour.ts` is a plain list: per stop a length (4, 12, 8, waits, 8 and 6 s), clock times and timed steps. It drives the same engine as the real screens, so nothing is a recording. Going back restores the state saved on arrival. The tour changes the route itself; the scene stays.
- **The visitor acts once:** the trade stop waits. After 20 s it also offers "Do it for me". It never places an order unasked, and "Next" goes on without one.
- **Cost:** about 180 lines for the engine part, no tour library.
- **Fallbacks:** reduced motion: six still stops, moved by "Next". Without JavaScript the demo does not work (left out on purpose).
- **Pitfalls:**
  - The panel covered the row at the stops where the row was the point. Fix: a largest height for the panel (`--tour-h`), and the scene gets the room that is left. On a phone on its side the panel stands beside the scene.
  - Tab scrolled the scene off the screen, because of scroll padding under a sticky panel. Fix: no padding while the tour runs, and a scroll margin on the page's own controls.
  - A button that became disabled dropped the keyboard focus. Fix: move the focus to the panel.
  - The page widened for half a second when the stamp animated from 1.15 scale. Fix: `overflow-x: clip` on the panel.
  - The bill grew again while the clock ran on. Fix: count the whole day once the readings are in.
  - Open: the layout depends on `:has()`, and Safari and Firefox were not tried. The whole tour was not run again after the fixes.
- **Reuse:** the best way I have to explain a product in about a minute. Keep the one action that belongs to the visitor.

### One demo, many data packs
- **Where:** Exchange, a switch in the header with five domains.
- **Sees:** the same demo becomes another market: houses with solar panels, factories with a chimney, sites with cooling units, water tanks, or houses with a charger. Words, units, prices, members and captions change with it.
- **Built:** `packs/types.ts`. A pack is one file of plain data without functions: unit, money, words, members, a day of readings, orders, tour captions and sources. Three kinds of figure and one optional small feature are enough for the drawing. The rule: no component contains a domain word.
- **Cost:** one file and one line in a list per domain.
- **Fallbacks:** the switch is a native `<select>`.
- **Pitfalls:**
  - Two packs shared one drawing and a third had nothing of its own. Fix: the small feature.
  - The flag floated above a saw-tooth roof. Fix: each roof says where a flag stands.
  - Set the units per storey and per point of light in each pack, or one of them looks empty.
  - Open: on a Mac, typing a letter on the closed switch changes the domain at once and starts a fresh day. Long names are cut on phones.
- **Reuse:** any product sold to several industries. Each price in a pack names its source or says "illustrative".

### A trade in three honest states
- **Where:** Exchange, Market and the tour.
- **Sees:** a dashed link creeps between buyer and seller (held), turns pink and breathes (recorded), then goes quiet as the points of light cross (settled). A failed trade falls slack and fades, and the words say the money is free again.
- **Built:** `TradeTrack.tsx`, `StateMark.tsx` and the thread styles. Held 1.4 s, recorded 1.6 s. The screen prints that these delays are simulated. Held money is hatched in the account. A button shows the failure on purpose.
- **Cost:** two SVG paths per trade.
- **Fallbacks:** each state is a mark plus a word, and one live region reads it out. Pause does not stop a trade, so nothing hangs.
- **Pitfalls:** celebrate at settled, not at matched. A double click placed two orders (fixed). An order that returned after a failure left buy and sell crossed. Fix: match it again.
- **Reuse:** any action that is asked for, confirmed and then done, such as a payment or a booking.

### The day folds into one sealed line
- **Where:** Exchange, last stop of the tour.
- **Sees:** the houses flatten one after another from both ends to the middle. A pink line rules itself along the ground, "Sealed" is stamped, and the day's seal unrolls beside it.
- **Built:** `scene.module.css`. `scaleY(.012)` in 520 ms, 70 ms apart. The line is `stroke-dashoffset` over 900 ms with `pathLength="1"`. The stamp takes 380 ms after 700 ms, from 1.9 scale. The text opens with `clip-path`.
- **Cost:** CSS only.
- **Fallbacks:** reduced motion: the finished line and stamp appear at once.
- **Pitfalls:** flattened houses stayed as grey dashes on the line. Fix: fade each one out as it arrives. The seal was printed twice, once over two lines. Fix: one line, cut with an ellipsis, and the full text on the Audit screen.
- **Reuse:** closing a period, a batch or a document.

### Check this yourself: a seal the browser recomputes
- **Where:** Exchange, Audit.
- **Sees:** a record and its 64-character seal. "Check this yourself" computes the seal again, and the characters arrive left to right under the stored ones. "Change one number" edits a copy: the seal changes and each different character is boxed.
- **Built:** `lib/seal.ts`, `audit/Check.tsx`, `Compare.tsx`. Real SHA-256. The engine makes seals with its own small version, because it needs them inside one state change; the check uses `crypto.subtle`, a second calculation. A day's record holds the previous day's seal. Characters arrive 10 ms apart, 200 ms each.
- **Cost:** about 65 lines for the hash, no library.
- **Fallbacks:** the verdict is in words with an icon, in a live region. Reduced motion shows it at once. `crypto.subtle` needs `https` or `localhost`; elsewhere the check falls back to the engine's own code, so it is no longer independent.
- **Pitfalls:**
  - Typing starts a second calculation before the first ends. Fix: ignore an answer that is not for the latest text.
  - Seals wrapped with two characters alone on the last line. Fix: a `<wbr>` after every 8 characters, and `text-wrap: balance`.
  - The record's title carried a version number that read as a day number. Fix: write "format 1".
  - Limit: record and seal both live in this browser's memory. It shows how a seal works, not that an operator is honest. A real one must be kept where the operator cannot edit it.
- **Reuse:** receipts, contracts, audit trails. Method: [technique 78](techniques.md#78-hash-in-the-browser).

## Illustration

### Seeded chart art
- **Where:** Portfolio blog covers.
- **Sees:** every post has its own two-line chart. It draws left to right in 1.6 s and replays on hover.
- **Built:** `components/SpreadArt.tsx`, SVG made on the server from the post's id. `clip-path` animation.
- **Cost:** no image files.
- **Fallbacks:** works without JavaScript.
- **Pitfalls:** two identical keyframes with different names are needed to replay on hover. It also replays when the hover ends.
- **Reuse:** drop-in cover art for any list.

```css
.draw { animation: draw-path 1.6s ease-out } .group:hover .draw { animation-name: draw-path-again }
@keyframes draw-path { from { clip-path: inset(0 100% 0 0) } to { clip-path: inset(0) } }  /* twice, two names */
```

### Tilted papers
- **Where:** Portfolio publications.
- **Sees:** two overlapping paper sheets at -3 and 2.5 degrees; hover straightens and lifts one.
- **Built:** CSS, with text lines from `repeating-linear-gradient`, 0.35 s.
- **Cost:** CSS only.
- **Fallbacks:** instant under reduced motion.
- **Pitfalls:** none recorded.
- **Reuse:** drop-in.

### Small looping scenes
- **Where:** Insurer tool pages (partly read). A news ticker (26 s) runs on the same rules.
- **Sees:** one flat scene per tool: a lens reading, a needle, rain, lines drawing.
- **Built:** `tool-scenes.tsx`, SVG and CSS loops.
- **Cost:** CSS only.
- **Fallbacks:** each is complete as a still picture. Loops stop with the pause button.
- **Pitfalls:** draw the still first.
- **Reuse:** the approach, with new drawings.

### Torn paper sheets
- **Where:** Studio, client quotes.
- **Sees:** four loose sheets with cut edges, each turned about a degree and set off the grid. The bowl shows behind them. Tablets show them two by two, and on phones they become a swipe row.
- **Built:** `Proof.module.css`. A different `clip-path` polygon per sheet on a layer behind the text, a light gradient, and `drop-shadow`.
- **Cost:** CSS only.
- **Fallbacks:** static, so nothing to reduce. Print shows all four. The phone row takes focus and moves with the arrow keys.
- **Pitfalls:** use `filter: drop-shadow`, because `box-shadow` is cut off by the clip. Paper is also the simplest way to keep long text readable over a moving scene.
- **Reuse:** drop-in; draw new edges.

## Retired

- **Floating blurred shapes** (Portfolio): 12 shapes that shied from the cursor. They re-rendered React on every mouse move. The living backdrop replaced them.
- **Growing nav underline** (Portfolio): width 0 to full in 300 ms. Still fine to reuse.
