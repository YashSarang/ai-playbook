# Technique reference

How each technique works, where to learn it, what it needs and what to show when it cannot run. 82 techniques, looked up on 2026-12-25. Ideas that use them are in [ideas.md](ideas.md); the ones already on my sites are in [catalog.md](catalog.md) and [catalog-motion.md](catalog-motion.md).

**How sure this is**
- **Link:** "opened" means the page loaded and its title matched, not that it was read in full. "read" means it was read as text. "listed there, not read" means the page that lists the post was opened, but not the post. No demo was watched or run.
- **Support:** first versions from the [web platform status feed](https://webstatus.dev), linked as "feed". Recheck before relying on a new one.
- **Library:** versions and licences from the npm registry. Sizes are gzip of the whole file, not tree-shaken and without dependencies, so they are not what your bundle will weigh.
- "How", risks and fallbacks are an engineering summary, not quotes. "(judgement)" marks an opinion.
- Some links go to a day archive or a site's front page with the post's name beside them. The full address has a slug that this repo's secret scan mistakes for a key.

## Browser support

| Feature | First versions | Source |
|---|---|---|
| WebGL 2 | Chrome 56, Edge 79, Firefox 51, Safari 15 | [feed](https://api.webstatus.dev/v1/features/webgl2) |
| WebGPU | Chrome and Edge 144, Chrome Android 121, Safari 26, Firefox not listed | [feed](https://api.webstatus.dev/v1/features/webgpu) |
| `prefers-reduced-motion` | Chrome 74, Firefox 63, Safari 10.1 | [feed](https://api.webstatus.dev/v1/features/prefers-reduced-motion) |

## Libraries

- **First choice: none.** Most of what my sites do is CSS, Canvas 2D, the Web Animations API or one raw shader.
- **GSAP** and all its plugins here use its own "no charge" licence, which is not an open-source licence and bans use in no-code animation builders. Commercial use is free. It bans visual animation builders that compete with Webflow, and removing the notices: https://gsap.com/standard-license (read; terms dated 30 Apr 2025).
- **0.x packages:** pin the version.

## 3D and GPU

### 1. Instancing
Thousands of copies of one mesh (stones, petals, cards). One InstancedMesh, one draw call; set a matrix per instance, or move them in the vertex shader from an instance attribute.
- **Link:** https://threejs.org/examples/webgl_instancing_dynamic.html (opened)
- **Library:** three 0.188 MIT, ~190 KB
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Updating every matrix on the CPU each frame is the bottleneck. Docs: https://threejs.org/docs/pages/InstancedMesh.html
- **Fallback:** fewer instances on phones; poster image
- **I built one:** [molten gold seams](catalog.md#molten-gold-seams)

### 2. R3F performance patterns
Keeps a React 3D scene cheap. Mutate refs inside useFrame instead of setState; use frameloop="demand" for still scenes and drop pixel ratio when slow.
- **Link:** https://r3f.docs.pmnd.rs/advanced/scaling-performance (opened)
- **Library:** @react-three/fiber 9.8 MIT, ~53 KB + three. v9 needs React 19; v8 for React 18
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Re-rendering React per frame; new objects in the loop. Also https://r3f.docs.pmnd.rs/advanced/pitfalls
- **Fallback:** frameloop="never" plus poster

### 3. GPGPU simulation (flocks, particle fields)
Tens of thousands of particles that react to the pointer. Positions and velocities live in textures; a fragment pass updates them into a second target each frame (ping-pong), then the draw pass reads them.
- **Link:** https://threejs.org/examples/webgl_gpgpu_birds.html (opened)
- **Library:** three 0.188 MIT, ~190 KB
- **Support:** [WebGL 2](#browser-support); needs float render targets
- **Risk:** Battery and heat; hard to debug. Older walkthrough: https://tympanus.net/codrops/2024/12/19/ (post: "Crafting a Dreamy Particle Effect with Three.js and GPGPU", not read)
- **Fallback:** pre-recorded loop video, or far fewer CPU particles

### 4. TSL node materials
Shader code written in JS that compiles to WGSL or GLSL. Build node graphs with functions from three/tsl and use WebGPURenderer, which has a WebGL 2 backend.
- **Link:** https://github.com/mrdoob/three.js/wiki/Three.js-Shading-Language (opened)
- **Library:** three 0.188 MIT, ~190 KB
- **Support:** [WebGPU](#browser-support); TSL also runs on the WebGL 2 backend (second-hand source, not verified)
- **Risk:** API still changing between releases; GLSL ShaderMaterial does not carry over
- **Fallback:** plain WebGLRenderer + GLSL

### 5. WebGPU compute particles
Very large particle systems with real simulation. Compute shaders update storage buffers, the same buffers are drawn as instances; no texture ping-pong.
- **Link:** https://threejs.org/examples/webgpu_compute_particles.html (opened)
- **Library:** three 0.188 MIT, ~190 KB
- **Support:** [WebGPU](#browser-support)
- **Risk:** No Firefox per the feed; compute does not all translate to the WebGL 2 fallback (not verified which parts)
- **Fallback:** smaller GPGPU or static art. Composable system write-up: https://tympanus.net/codrops/2026/12/22/the-spark/ (22 Dec 2026)

### 6. Post-processing stack (bloom, grain, vignette, chromatic shift)
One finishing look over the whole 3D frame. Render the scene to a target, then run fullscreen passes; the library merges compatible effects into one pass.
- **Link:** https://github.com/pmndrs/postprocessing (opened)
- **Library:** postprocessing 6.39 Zlib ~110 KB; @react-three/postprocessing 3.2 MIT ~19 KB
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Full-screen cost grows with pixel count; bloom on text hurts legibility
- **Fallback:** skip the composer below a frame-rate threshold

### 7. drei transmission glass and helpers
Refractive glass object, floating, text in 3D, ready-made. Helper components wrap the extra render pass needed to sample what is behind the object.
- **Link:** https://github.com/pmndrs/drei (opened)
- **Library:** @react-three/drei 10.7 MIT, ~120 KB whole; import only what you use
- **Support:** [WebGL 2](#browser-support)
- **Risk:** MeshTransmissionMaterial renders the scene again: expensive on phones (judgement)
- **Fallback:** matcap or env-map material

### 8. OGL minimal WebGL
Particles, planes and fullscreen shaders without three.js size. Thin classes over raw WebGL: renderer, program, mesh; you write the shaders.
- **Link:** https://oframe.github.io/ogl/examples/?src=particles.html (opened)
- **Library:** ogl 1.0.11 Unlicense ~38 KB (last release Jan 2025)
- **Support:** [WebGL 2](#browser-support)
- **Risk:** No loaders or material system to speak of; small community
- **Fallback:** CSS gradient

### 9. Gaussian splats
Photo-real captured object or room that orbits in real time. A cloud of sorted translucent ellipsoids; Spark 2.0 adds a level-of-detail tree with a fixed splat budget and streaming.
- **Link:** https://sparkjs.dev/ (opened)
- **Library:** @sparkjsdev/spark 2.4 MIT, ~950 KB
- **Support:** [WebGL 2](#browser-support); LoD needs three r179+
- **Risk:** Large files, needs a real capture; library heavier than the rest of a page. Release notes: https://www.worldlabs.ai/blog/spark-2.0 (Apr 2026)
- **Fallback:** turntable video

### 10. 3D model viewer
Orbit and AR for one glTF model with one tag. Web component handles camera, lighting, poster and AR hand-off.
- **Link:** https://modelviewer.dev/ (opened)
- **Library:** @google/model-viewer 4.4 Apache-2.0 ~63 KB (entry only; three is a separate dependency)
- **Support:** [WebGL 2](#browser-support); AR varies by phone
- **Risk:** Model weight; auto-rotate needs a stop control
- **Fallback:** built-in poster attribute

### 11. Dotted globe
Small spinning globe with markers. One fragment shader draws dots sampled from a world map; you feed it rotation.
- **Link:** https://github.com/shuding/cobe (opened)
- **Library:** cobe 2.2 MIT ~7 KB
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Overused on startup sites (judgement); only real locations
- **Fallback:** static SVG map

## Fragment shaders

### 12. Noise and fBm backgrounds
Slow moving clouds, silk, marble. Sum several octaves of value or simplex noise; feed it back into the coordinates (domain warp) and map to brand colours.
- **Link:** https://thebookofshaders.com/13/ (opened)
- **Library:** none; snippets https://github.com/ashima/webgl-noise
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Per-pixel cost: render at half resolution
- **Fallback:** CSS gradient screenshot
- **I built one:** [living backdrop](catalog.md#living-backdrop)

### 13. Ready-made generative shaders
Mesh gradient, dithering, grain, liquid metal as drop-in canvases. Prebuilt fragment shaders with uniforms, vanilla or React.
- **Link:** https://github.com/paper-design/shaders (opened)
- **Library:** @paper-design/shaders 0.0.84 Apache-2.0 ~64 KB whole
- **Support:** [WebGL 2](#browser-support)
- **Risk:** 0.0.x: pin the version; stock look is recognisable
- **Fallback:** CSS background colour

### 14. Water ripples
Pointer makes ripples with reflections. Height field ping-pong: each cell averages neighbours, normals from height bend the lookup.
- **Link:** https://madebyevan.com/webgl-water/ (opened)
- **Library:** none needed
- **Support:** [WebGL 2](#browser-support); float textures
- **Risk:** Copying the pool demo looks like 2012; restyle
- **Fallback:** still image

### 15. Image displacement hover / RGB shift
Picture bends and splits colour where the pointer moves. A low-res grid texture stores pointer velocity and decays; the image shader offsets UVs by it, per channel.
- **Link:** https://tympanus.net/codrops/2024/08/27/ (post: "Grid Displacement Texture with RGB Shift using Three.js GPGPU and Shaders", listed there, not read)
- **Library:** ogl 1.0.11 Unlicense ~38 KB (last release Jan 2025)
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Images must be CORS-clean textures; no hover on phones
- **Fallback:** plain `<img>`
- **I built one:** [portrait x-ray](catalog.md#portrait-x-ray)

### 16. Shader reveal mask
Image or scene appears through a noisy, swirling or wave edge. Uniform progress 0..1; each pixel flips when progress passes a threshold read from noise or a texture.
- **Link:** https://tympanus.net/codrops/2024/12/02/ (post: "How to Code a Shader Based Reveal Effect with React Three Fiber & GLSL", listed there, not read)
- **Library:** @react-three/fiber 9.8 MIT, ~53 KB + three. v9 needs React 19; v8 for React 18
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Content must be readable if the context is lost
- **Fallback:** CSS clip-path wipe
- **I built one:** [portrait x-ray](catalog.md#portrait-x-ray)

### 17. Shader image transitions (GL Transitions)
Slideshow changes with cube, ripple, pixel, ink and more. Each transition is one GLSL function of two textures and progress; drop into your own fullscreen quad.
- **Link:** https://gl-transitions.com/ (opened)
- **Library:** gl-transitions 3.9 MIT (copy the single shader, not the 560 KB bundle)
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Each shader has its own licence header: check
- **Fallback:** opacity crossfade

### 18. DOM-synced WebGL planes
Real `<img>` elements gain shader effects while layout stays HTML. A canvas tracks each element rect and draws a textured plane over it.
- **Link:** https://github.com/martinlaxenaire/curtainsjs (opened)
- **Library:** curtainsjs 8.1 MIT ~23 KB (last release May 2024)
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Scroll lag between DOM and canvas with smooth/native momentum
- **Fallback:** the `<img>` itself (keep it in the DOM)

### 19. Ordered dithering / ASCII
Retro 1-bit or character look on images or 3D. Compare luminance with a Bayer matrix threshold per screen pixel; ASCII picks a glyph by cell luminance.
- **Link:** https://blog.maximeheckel.com/ (post: "The Art of Dithering and Retro Shading for the Web", 6 Aug 2024) (opened)
- **Library:** postprocessing 6.39 Zlib ~110 KB; @react-three/postprocessing 3.2 MIT ~19 KB
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Shimmer when moving; text over it loses contrast. ASCII write-up: https://tympanus.net/codrops/2026/01/04/ (post: "Efecto: Building Real-Time ASCII and Dithering Effects with WebGL Shaders", not read)
- **Fallback:** pre-dithered PNG
- **I built one:** [dithered noise sea](catalog.md#dithered-noise-sea)

### 20. Halftone
Print-dot treatment that can react to scroll. Rotate UV grid per ink channel, draw a dot sized by darkness.
- **Link:** https://blog.maximeheckel.com/posts/shades-of-halftone/ (opened)
- **Library:** none needed
- **Support:** [WebGL 2](#browser-support)
- **Risk:** Moire when scaled
- **Fallback:** static image
- **I built one:** [portrait x-ray](catalog.md#portrait-x-ray)

### 21. Film grain
Takes the flat digital edge off gradients. SVG feTurbulence noise as a tiled background, or hash noise in the shader.
- **Link:** https://css-tricks.com/grainy-gradients/ (2021-09-13) (opened)
- **Library:** none needed
- **Support:** SVG filters: all engines (not looked up in the feed)
- **Risk:** Live full-screen SVG filter repaints slowly: bake to a tile
- **Fallback:** no grain
- **I built one:** [living backdrop](catalog.md#living-backdrop)

### 22. Frosted glass
Blurred panel over moving content. backdrop-filter: blur() saturate() on a translucent box.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/backdrop-filter (MDN 2026-11-10) (opened)
- **Library:** none needed
- **Support:** Chrome 76, Edge 79, Firefox 103, Safari 18 ([feed](https://api.webstatus.dev/v1/features/backdrop-filter))
- **Risk:** Slow with large areas; contrast changes with what is behind
- **Fallback:** solid translucent colour

### 23. Refracting "liquid glass"
Lens-like bending of the page behind a button or bar. Displacement map encoded in red/green drives SVG feDisplacementMap, applied through backdrop-filter.
- **Link:** https://kube.io/blog/liquid-glass-css-svg/ (2025-09-04) (read)
- **Library:** none needed
- **Support:** SVG filter in backdrop-filter works in Chrome only (article)
- **Risk:** Map must match element size; rebuilding it is costly
- **Fallback:** plain frosted glass

## Scroll, page and state motion

### 24. CSS scroll-driven animation
Reveals, progress bar, parallax with no scroll listener. animation-timeline: view() or scroll() maps scroll position to keyframe time.
- **Link:** https://scroll-driven-animations.style/ (opened)
- **Library:** none needed
- **Support:** Chrome/Edge 115, Firefox 159, Safari 26 ([feed](https://api.webstatus.dev/v1/features/scroll-driven-animations)) | docs https://developer.chrome.com/docs/css-ui/scroll-driven-animations
- **Risk:** Put timeline after the animation shorthand
- **Fallback:** @supports guard; base style is the end state
- **I built one:** [boat strip](catalog-motion.md#boat-strip-scroll-progress-in-the-header)

### 25. CSS scroll-triggered animation
A timed animation starts when an element crosses a point. timeline-trigger starts a normal time-based animation instead of scrubbing it.
- **Link:** https://developer.chrome.com/blog/scroll-triggered-animations (opened)
- **Library:** none needed
- **Support:** Chrome/Edge 146 only ([feed](https://api.webstatus.dev/v1/features/scroll-triggered-animations))
- **Risk:** Not portable yet
- **Fallback:** IntersectionObserver adds a class

### 26. View Transitions, same document
Morph between two states or routes, shared-element moves. startViewTransition snapshots old and new, then animates pseudo-elements; give pairs the same view-transition-name.
- **Link:** https://developer.chrome.com/docs/web-platform/view-transitions/same-document (opened)
- **Library:** none; React 19.3 `<ViewTransition>`
- **Support:** Chrome/Edge 111, Firefox 144, Safari 18 ([feed](https://api.webstatus.dev/v1/features/view-transitions)); view-transition-class Chrome 125, Firefox 144, Safari 18.2
- **Risk:** Duplicate names abort it; page not clickable while running unless pointer-events:none
- **Fallback:** instant swap: if(!document.startViewTransition) update()
- **I built one:** [page-change wave](catalog-motion.md#page-change-wave)

### 27. View Transitions, cross-document
Same effect between real page loads on a static site. Both pages opt in with @view-transition { navigation: auto }; no JS needed.
- **Link:** https://developer.chrome.com/docs/web-platform/view-transitions/cross-document (opened)
- **Library:** none needed
- **Support:** Chrome/Edge 126, Safari 18.2, Firefox 162 ([feed](https://api.webstatus.dev/v1/features/cross-document-view-transitions))
- **Risk:** Same origin only; slow pages skip it
- **Fallback:** normal navigation

### 28. Theme change wipe
New colour theme spreads from the toggle button. Flip the theme inside startViewTransition and animate clip-path on ::view-transition-new(root).
- **Link:** https://akashhamirwasia.com/blog/ (post: "Full-page theme toggle animation with View Transitions API") (opened)
- **Library:** none; next-themes 0.4 MIT ~1 KB for persistence
- **Support:** Chrome/Edge 111, Firefox 144, Safari 18 ([feed](https://api.webstatus.dev/v1/features/view-transitions)); light-dark(): Chrome 123, Firefox 120, Safari 17.5; also https://web.dev/articles/prefers-color-scheme
- **Risk:** Flash of wrong theme without an inline head script; a circle wipe breaks a "no circles" brand rule
- **Fallback:** instant switch

### 29. GSAP ScrollTrigger pin and scrub
Pinned chapters, horizontal sections, sequenced timelines. A timeline is tied to a scroll range; the trigger pins the section and scrubs progress.
- **Link:** https://gsap.com/docs/v3/Plugins/ScrollTrigger/ (opened)
- **Library:** gsap + ScrollTrigger ~18 KB
- **Support:** works in all modern browsers (vendor claim; not checked)
- **Risk:** Layout shift breaks start/end; clean up in React (https://gsap.com/resources/React/); licence bans use in no-code animation builders
- **Fallback:** stacked sections via gsap.matchMedia on reduced motion

### 30. GSAP Flip
Items glide to new places after filter or layout change. Record positions, change the DOM, animate from the old rect with transforms.
- **Link:** https://gsap.com/docs/v3/Plugins/Flip/ (opened)
- **Library:** gsap + Flip ~10 KB
- **Support:** as GSAP
- **Risk:** Text can distort while scaling
- **Fallback:** set duration 0

### 31. Motion layout and springs
Declarative enter, exit, shared layout and scroll values in React. layout/layoutId props do FLIP; useScroll gives motion values; springs are interruptible.
- **Link:** https://motion.dev/docs/react-layout-animations (opened)
- **Library:** motion 15.0 MIT, ~70 KB full UMD build; tree-shaken much smaller (see its bundle-size page)
- **Support:** uses WAAPI and JS; modern browsers (not looked up)
- **Risk:** Bundle weight; use LazyMotion (https://motion.dev/docs/react-reduce-bundle-size)
- **Fallback:** `<MotionConfig reducedMotion="user">`. The default is "never". It stops transform and layout only (https://motion.dev/docs/react-motion-config)
- **I built one:** [sliding nav marker](catalog-motion.md#sliding-nav-marker)

### 32. Smooth scroll (Lenis)
Eased wheel scrolling that keeps native scroll position. Intercepts wheel input and interpolates scrollTop each frame; feed the same value to GSAP or shaders.
- **Link:** https://github.com/darkroomengineering/lenis (opened)
- **Library:** lenis 1.3 MIT ~7 KB
- **Support:** modern browsers (not looked up); touch stays native by default (`syncTouch: false`)
- **Risk:** Fights nested scrollers; some people dislike it
- **Fallback:** do not start it under reduced motion

### 33. @starting-style entry and exit
Dialogs, popovers, toasts animate in and out with CSS. Give the first-frame style in @starting-style; transition display with allow-discrete.
- **Link:** https://developer.chrome.com/blog/entry-exit-animations (opened)
- **Library:** none needed
- **Support:** Chrome 117, Firefox 129, Safari 17.5 (allow-discrete Safari 17.4) ([feed](https://api.webstatus.dev/v1/features/starting-style))
- **Risk:** Exit behaviour differs: test it
- **Fallback:** appears instantly

### 34. Anchor positioning
A highlight or tooltip slides to whatever is hovered. Name an anchor on the hovered item; one absolutely placed element uses anchor() and transitions.
- **Link:** https://developer.chrome.com/blog/anchor-positioning-api (opened)
- **Library:** none needed
- **Support:** Chrome/Edge 157, Firefox 162, Safari 27 (Baseline 8 Dec 2026, [feed](https://api.webstatus.dev/v1/features/anchor-positioning); basics may be older in Chrome, not verified)
- **Risk:** Very new as Baseline
- **Fallback:** underline per item

### 35. linear() spring easing
Bounce and spring in pure CSS. linear() takes many stops sampled from a spring curve.
- **Link:** https://linear-easing-generator.netlify.app/ (opened)
- **Library:** none needed
- **Support:** Chrome 113, Firefox 112, Safari 17.2 ([feed](https://api.webstatus.dev/v1/features/linear-easing)); how-to https://www.joshwcomeau.com/animation/linear-timing-function/
- **Risk:** Not interruptible like a real spring
- **Fallback:** cubic-bezier first, linear() after it
- **I built one:** [motion tokens](catalog-motion.md#motion-tokens)

### 36. CSS carousel (scroll-snap, markers, buttons)
Swipeable rail with dots and arrows, little or no JS. Scroll container with snap points; ::scroll-marker and ::scroll-button generate controls.
- **Link:** https://developer.chrome.com/blog/carousels-with-css (opened)
- **Library:** none, or embla-carousel 8.6 MIT ~7 KB
- **Support:** scroll-snap all engines; markers/buttons Chrome/Edge 135 only ([feed](https://api.webstatus.dev/v1/features/scroll-markers))
- **Risk:** Autoplay needs pause
- **Fallback:** plain snap rail with visible scrollbar; Embla https://www.embla-carousel.com/

### 37. Clip-path and mask transitions
Wipes, shape reveals, tab highlight colour swap. Animate inset()/polygon() between shapes with equal point counts, or slide a mask-image.
- **Link:** https://emilkowal.ski/ui/the-magic-of-clip-path (opened)
- **Library:** none needed
- **Support:** clip-path Chrome 88/FF 71/Safari 13.1; masks Chrome 120/FF 53/Safari 15.4; shape() Chrome 135/FF 148/Safari 18.4. Docs https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Masking
- **Risk:** Large animated masks can repaint every frame
- **Fallback:** fade
- **I built one:** [arrivals chosen by content](catalog-motion.md#arrivals-chosen-by-content)

### 38. SVG mask scroll reveals
Full-screen images revealed through blinds or grids. Rects inside an SVG mask are scaled by a ScrollTrigger timeline.
- **Link:** https://tympanus.net/codrops/2026/03/11/ (post: "SVG Mask Transitions on Scroll with GSAP and ScrollTrigger", listed there, not read)
- **Library:** gsap 3.15 core ~28 KB ([licence](#libraries))
- **Support:** SVG masks: all engines (not looked up)
- **Risk:** Seams between rects
- **Fallback:** image shown whole

## Type and SVG

### 39. Split-text reveal
Lines, words or letters rise, fade or unmask. Wrap units in spans, stagger transforms; SplitText also handles masks, re-split and aria.
- **Link:** https://gsap.com/docs/v3/Plugins/SplitText/ (opened)
- **Library:** gsap + SplitText ~4 KB; or splitting 1.1 MIT ~2 KB; split-type 0.3 ISC ~4 KB (2023)
- **Support:** all modern browsers (not looked up)
- **Risk:** Re-split on resize and font load; letter splits read badly without aria-label
- **Fallback:** unsplit text
- **I built one:** [word by word headline](catalog-motion.md#word-by-word-headline)

### 40. Scramble / decode text
Characters cycle then settle. Timer swaps random glyphs, revealing the real string left to right.
- **Link:** https://gsap.com/docs/v3/Plugins/ScrambleTextPlugin/ (opened)
- **Library:** gsap 3.15 core ~28 KB ([licence](#libraries))
- **Support:** as GSAP
- **Risk:** Width jumps (use monospace); screen readers: keep real string hidden in DOM
- **Fallback:** final text

### 41. Variable-font axis animation
Weight, width or optical size react to scroll or pointer distance. Transition font-variation-settings, per letter for a proximity wave.
- **Link:** https://web.dev/articles/variable-fonts (MDN 2026-02-27) (opened)
- **Library:** none; need a variable font
- **Support:** Chrome 62, Edge 17, Firefox 62, Safari 11 ([feed](https://api.webstatus.dev/v1/features/font-variation-settings)); docs https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Fonts/Variable_fonts
- **Risk:** Reflows each frame; reserve width
- **Fallback:** fixed weight

### 42. SVG line drawing
Diagrams or signatures draw themselves. stroke-dasharray equals path length, animate dashoffset to 0.
- **Link:** https://jakearchibald.com/2013/animated-line-drawing-svg/ (2013-07-29) (opened)
- **Library:** none; DrawSVG ~2 KB https://gsap.com/docs/v3/Plugins/DrawSVGPlugin/
- **Support:** all modern browsers (not looked up)
- **Risk:** Not compositor-only; keep path counts low. Irregular strokes: https://css-tricks.com/ (article: "How to get handwriting animation with irregular SVG strokes")
- **Fallback:** fully drawn path
- **I built one:** [network graph](catalog-motion.md#network-graph)

### 43. SVG shape morphing
One icon or blob turns into another. Resample both paths to matching points and interpolate.
- **Link:** https://gsap.com/docs/v3/Plugins/MorphSVGPlugin/ (opened)
- **Library:** MorphSVG ~9 KB; or flubber 0.4 MIT ~3 KB (2018) https://github.com/veltman/flubber
- **Support:** all modern browsers (not looked up)
- **Risk:** Unrelated shapes twist mid-way
- **Fallback:** crossfade

### 44. Motion along a path
An object follows a drawn route on scroll. CSS offset-path/offset-distance, or MotionPathPlugin.
- **Link:** https://gsap.com/docs/v3/Plugins/MotionPathPlugin/ (opened)
- **Library:** none or gsap
- **Support:** CSS motion path: Chrome 55, Firefox 72, Safari 16 ([feed](https://api.webstatus.dev/v1/features/motion-path))
- **Risk:** Responsive scaling of the path
- **Fallback:** object parked at the end

### 45. Hand-drawn annotations
Sketchy underline, circle, highlight draws around words. Generates rough SVG strokes around an element and animates them.
- **Link:** https://roughnotation.com/ (opened)
- **Library:** rough-notation 0.5 MIT ~4 KB (last release 2020)
- **Support:** all modern browsers (not looked up)
- **Risk:** Re-position on reflow; stale library
- **Fallback:** CSS underline

## Pointer, cards and small toys

### 46. Canvas 2D pointer trail
Ribbon, sparks or ink follows the cursor. Keep a short point list, ease toward the pointer in requestAnimationFrame, redraw with fading alpha.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Canvas_API/Tutorial/Optimizing_canvas (MDN 2026-12-13) (opened)
- **Library:** none needed
- **Support:** canvas 2D: all
- **Risk:** Loop must stop when idle/hidden; pointer:fine only
- **Fallback:** nothing
- **I built one:** [cursor ribbon and click sparks](catalog.md#cursor-ribbon-and-click-sparks)

### 47. Magnetic button / boop
Button leans to the pointer or wiggles once on hover. Translate by a fraction of pointer offset and spring back; boop = brief transform then reset.
- **Link:** https://www.joshwcomeau.com/react/boop/ (opened)
- **Library:** none or motion
- **Support:** all
- **Risk:** Moving targets hurt precision: keep under ~6 px (judgement)
- **Fallback:** colour change

### 48. Tilt and glare card
Card tilts in 3D with a moving highlight. rotateX/rotateY from pointer position under perspective; glare is a moving gradient.
- **Link:** https://github.com/micku7zu/vanilla-tilt.js (opened)
- **Library:** vanilla-tilt 1.8 MIT ~2 KB (2023), or 20 lines
- **Support:** all
- **Risk:** Text blur on some screens; device-tilt version needs permission on iOS (not verified)
- **Fallback:** flat card
- **I built one:** [tilt card](catalog.md#tilt-card)

### 49. Cursor replacement
Custom pointer or a label following the cursor. CSS cursor: url() with keyword fallback; or a follower element with pointer-events:none.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/cursor (MDN 2026-11-10) (opened)
- **Library:** none needed
- **Support:** all desktop; nothing on touch
- **Risk:** Hiding the system cursor harms accessibility, forms and text selection
- **Fallback:** system cursor

### 50. Marquee / ticker
Endless row of logos or facts. Duplicate the track, translate -50% linearly; aria-hidden on the copy.
- **Link:** https://ryanmulligan.dev/blog/css-marquee/ (opened)
- **Library:** none needed
- **Support:** all
- **Risk:** WCAG 2.2.2 needs a pause control; only real items
- **Fallback:** wrapped static list
- **I built one:** [phrase strip that answers the scroll](catalog-motion.md#phrase-strip-that-answers-the-scroll)

### 51. Number roll
Digits roll to a new value. Each digit is a clipped column translated to the target; component handles formatting.
- **Link:** https://number-flow.barvian.me/ (opened)
- **Library:** @number-flow/react 0.6 MIT (small wrapper; real engine is a dependency, size not verified)
- **Support:** all modern (not looked up)
- **Risk:** Never roll invented figures
- **Fallback:** final number in server HTML
- **I built one:** [rolling digits](catalog-motion.md#rolling-digits)

### 52. 2D physics toy
Falling, draggable, throwable tags or icons. Matter.js simulates bodies; draw on canvas or sync DOM transforms to body positions.
- **Link:** https://brm.io/matter-js/demo/ (opened)
- **Library:** matter-js 0.20 MIT ~26 KB (2024)
- **Support:** all
- **Risk:** Touch drag traps page scroll; sleep the engine offscreen
- **Fallback:** static arranged list

### 53. 3D physics (Rapier)
Objects in a 3D scene collide and can be flung. WASM solver; react-three-rapier wraps meshes in rigid bodies.
- **Link:** https://github.com/pmndrs/react-three-rapier (opened)
- **Library:** @react-three/rapier 2.2 MIT (repo); @dimforge/rapier3d-compat 0.21 Apache-2.0 ~1.6 MB
- **Support:** WASM + WebGL 2
- **Risk:** Very heavy: lazy-load after interaction
- **Fallback:** Matter.js or still render; docs https://rapier.rs/docs/

### 54. Draggable with throw
Flick cards or a dial with momentum. Pointer events move the element; velocity carries on release with snapping.
- **Link:** https://gsap.com/docs/v3/Plugins/Draggable/ (opened)
- **Library:** gsap + Draggable/Inertia (size not measured)
- **Support:** pointer events: all
- **Risk:** Provide buttons for keyboard users
- **Fallback:** buttons only

## Vector runtimes, sound, haptics

### 55. Rive
Designer-made interactive characters and buttons with state machines. A .riv file plays in a WASM canvas runtime; code sets state-machine inputs.
- **Link:** https://rive.app/docs/runtimes/web/web-js (opened)
- **Library:** @rive-app/canvas-lite 2.61 MIT ~59 KB JS; full canvas ~93 KB JS plus ~990 KB wasm
- **Support:** WASM + canvas
- **Risk:** Needs a Rive file and editor; wasm weight
- **Fallback:** static SVG

### 56. Lottie / dotLottie
After Effects style vector animation playback. Player renders JSON or compressed .lottie; control play, segments, markers.
- **Link:** https://developers.lottiefiles.com/docs/dotlottie-player/dotlottie-web/ (opened)
- **Library:** @lottiefiles/dotlottie-web 0.85 MIT ~32 KB JS + ~480 KB wasm; lottie-web 5.13 MIT ~76 KB
- **Support:** WASM + canvas
- **Risk:** Stock animations look stock; check asset licences
- **Fallback:** first frame as SVG

### 57. Interface sounds
Tiny click, pop, success sounds. Synthesize (ZzFX) or play a sprite; create/resume AudioContext on a user gesture.
- **Link:** https://github.com/KilledByAPixel/ZzFX (opened)
- **Library:** zzfx 1.4 MIT ~1 KB; howler 2.2 MIT ~9 KB; use-sound 5.0 MIT
- **Support:** Web Audio: Chrome 35, Firefox 25, Safari 14.1 ([feed](https://api.webstatus.dev/v1/features/web-audio))
- **Risk:** Unwanted sound annoys: off by default, visible mute, remember choice. Hook: https://www.joshwcomeau.com/react/announcing-use-sound-react-hook/
- **Fallback:** silent
- **I built one:** [struck clay and plucked notes](catalog.md#struck-clay-and-plucked-notes)

### 58. Ambient sound bed
Optional room tone or generated drone. Looped buffer or oscillators through a gain node that fades in.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API/Best_practices (MDN 2026-08-27) (opened)
- **Library:** none, or tone 15.1 MIT ~49 KB
- **Support:** as above
- **Risk:** Autoplay blocked without gesture; pause on tab hidden
- **Fallback:** silent
- **I built one:** [ambient jazz synthesised](catalog.md#ambient-jazz-synthesised)

### 59. Phone haptics
Small tap feedback on press or success. Android: navigator.vibrate(ms). iOS has no Vibration API; a real tap on a WebKit switch input gives a tick.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Vibration_API (MDN 2026-12-05) (opened)
- **Library:** web-haptics 0.0.6 MIT ~2 KB; ios-haptics 3.4 MIT ~1 KB (behaviour on current iOS not verified)
- **Support:** vibrate: Chrome/Edge/Android only; no Safari, no Firefox ([feed](https://api.webstatus.dev/v1/features/vibration))
- **Risk:** iOS 26.5 stopped script-triggered switch haptics (GitHub issue https://github.com/flarum/framework/issues/4694, opened 7 Jun 2026; not an Apple statement)
- **Fallback:** visual press state

## Themes of fun and sharing

### 60. Confetti burst
Celebrates a finished action. One canvas overlay of particles fired on demand.
- **Link:** https://github.com/catdad/canvas-confetti (opened)
- **Library:** canvas-confetti 1.9 ISC ~4 KB
- **Support:** all
- **Risk:** Set `disableForReducedMotion: true`; it is false by default
- **Fallback:** a tick and text

### 61. Command menu (Cmd/Ctrl+K)
Jump to pages, run actions, find eggs. Dialog with a filtered listbox; arrow keys and Enter.
- **Link:** https://github.com/dip/cmdk (opened)
- **Library:** cmdk 1.1 MIT ~4 KB + Radix dialog deps; kbar 1.1 MIT ~11 KB
- **Support:** all
- **Risk:** Focus trap and return, labels; needs a visible button for phones. Pattern https://www.w3.org/WAI/ARIA/apg/patterns/combobox/
- **Fallback:** plain nav links
- **I built one:** [command menu with hidden commands](catalog.md#command-menu-with-hidden-commands)

### 62. Easter eggs
Hidden console note, key sequence, long-press, 404 game. keydown listener matching a sequence; console.log with %c styles.
- **Link:** https://www.bryanbraun.com/blog/ (post: "Several Ways to Hide Easter Eggs on your Website", 1 Apr 2018, listed there, not read)
- **Library:** none needed
- **Support:** all
- **Risk:** Never steal keys while typing; no flashing; nothing important hidden; WCAG 2.1.4 applies to single-character shortcuts
- **Fallback:** not needed
- **I built one:** [command menu with hidden commands](catalog.md#command-menu-with-hidden-commands)

### 63. Open Graph image generation
Each page gets its own share card. Next opengraph-image file or Satori turns JSX/CSS into SVG then PNG at build time.
- **Link:** https://nextjs.org/docs/app/api-reference/file-conventions/metadata/opengraph-image (opened)
- **Library:** satori 0.67 MPL-2.0; next/og built in
- **Support:** server side; no browser issue. Spec https://ogp.me/
- **Risk:** Satori supports a subset of CSS (flexbox) https://github.com/vercel/satori; fonts must be bundled
- **Fallback:** one static 1200x630 PNG

### 64. Shareable card / native share
Visitor saves or sends their result or artwork. canvas.toBlob then navigator.share({files}); copy link otherwise.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Navigator/share (MDN 2026-07-16) (opened)
- **Library:** none needed
- **Support:** Chrome 128 desktop, Edge 93, Safari 12.1, Android 61; no Firefox ([feed](https://api.webstatus.dev/v1/features/share))
- **Risk:** Needs a user gesture and HTTPS; cross-origin images taint the canvas
- **Fallback:** download link and copy button
- **I built one:** [shareable scorecard](catalog.md#shareable-scorecard)

### 65. Text highlight without DOM edits
Search hits or a moving reading highlight. Register Range objects and style them with ::highlight().
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/CSS_Custom_Highlight_API (MDN 2026-12-18) (opened)
- **Library:** none needed
- **Support:** Chrome 105, Firefox 149, Safari 17.2 ([feed](https://api.webstatus.dev/v1/features/highlight))
- **Risk:** Only colour-type styles apply
- **Fallback:** no highlight

## Keeping a 3D page fast and readable

Links here were opened on 2026-12-25. The numbers come from the Studio site's code and build notes, measured on one Mac.

### 66. Compile shaders before showing the scene
No freeze on the first frame. `renderer.compileAsync(scene, camera)` compiles in parallel and resolves when the scene can draw; keep a still picture up until then.
- **Link:** https://threejs.org/docs/pages/WebGLRenderer.html (read)
- **Library:** three 0.188 MIT, ~190 KB
- **Support:** uses [KHR_parallel_shader_compile](https://developer.mozilla.org/en-US/docs/Web/API/KHR_parallel_shader_compile) (support not looked up)
- **Risk:** Lights and environment must be set first. With post-processing, set the composer's render target before the call, as Studio does. A new material later compiles again, so keep and reuse materials
- **Fallback:** the still picture stays
- **I built one:** [one scene behind every page](catalog.md#one-scene-behind-every-page)

### 67. Noise baked into a small 3D texture
Cheaper noise in heavy shaders. Fill a 32x32x32 RGBA texture with random numbers once, repeat it, and let the GPU blend between them instead of hashing on every pixel.
- **Link:** https://threejs.org/docs/pages/Data3DTexture.html (opened)
- **Library:** three 0.188 MIT, ~190 KB; about 25 lines of your own
- **Support:** [WebGL 2](#browser-support)
- **Risk:** The pattern repeats every 32 cells. Smooth the coordinate yourself, or the grid shows. Dispose of the texture once, where it is shared
- **Fallback:** hash noise at a lower render scale
- **I built one:** [rooms of sky and raked sand](catalog.md#rooms-of-sky-and-raked-sand)

### 68. Render scale that follows the frame time
Stays smooth on slow machines without a settings menu. Average the frame time; above 21 ms step the pixel ratio down (1, .85, .7, .6), after 4 s of good frames try one step up.
- **Link:** https://drei.docs.pmnd.rs/performances/performance-monitor (read; the same idea as a component)
- **Library:** none, about 30 lines; or @react-three/drei 10.7 MIT
- **Support:** all
- **Risk:** It can swing up and down: double the wait each time a step up fails. If fewer pixels change nothing, the browser is holding the rate down (battery saver), so go back to full. Ignore gaps over 250 ms. Studio's was unit-tested and seen dropping, not seen recovering
- **Also:** choose edge-smoothing samples by pixel ratio: 2 at a ratio of 2 or more, otherwise 4. Draw bloom at half size
- **Fallback:** a fixed pixel ratio
- **I built one:** [one scene behind every page](catalog.md#one-scene-behind-every-page)

### 69. Geometry built in a Web Worker
Heavy shapes with no freeze. Keep the maths free of the DOM and three.js, run it in a module worker, and transfer the array buffers instead of copying them.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Web_Workers_API/Transferable_objects (opened)
- **Library:** none needed
- **Support:** module workers: Chrome and Edge 80, Firefox 114, Safari 15 ([feed](https://api.webstatus.dev/v1/features/js-modules-workers))
- **Risk:** Answers can arrive after they are wanted: number the requests and drop old ones. On an error, finish the waiting jobs directly
- **Fallback:** call the same function on the main thread
- **I built one:** [bowl cut into shards](catalog.md#bowl-cut-into-shards)

### 70. Contrast measured on real pixels
Finds unreadable text over a moving scene, which a colour picker cannot. A script scrolls in steps. At each stop it screenshots the page with the text made transparent, finds the pixels next to the letters, and compares them with the text colour.
- **Link:** https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html (opened)
- **Library:** none; headless Chrome and a small PNG reader. The script was a one-off and is not in the site's repo
- **Support:** test only
- **Risk:** Ignore the best and worst 2% of pixels, or one spark fails the page. Studio used 4.5, or 3 from 24 px up. Run each theme and size, and between sections too, where the scene crosses the words
- **Fallback:** text on a solid sheet
- **I built one:** [text halo over a moving scene](catalog-motion.md#text-halo-over-a-moving-scene)

### 71. View transitions on one element
Two lists reorder at once, or a panel morphs, while the rest of the page stays clickable. `element.startViewTransition()` limits the snapshot to that element.
- **Link:** https://developer.chrome.com/docs/css-ui/view-transitions/element-scoped-view-transitions (read)
- **Library:** none needed
- **Support:** Chrome 147 for the page's demos; other browsers not stated there
- **Risk:** Starting one on an element that already runs one skips the first. Nested groups can cover classic scrollbars (known bug)
- **Fallback:** instant change: check that the method exists

## Touch, resizing and links

From the Studio site's code. Links were opened on 2026-12-25. Its touch handling was tried only with emulated touch in headless Chrome, and nothing here on a real phone.

### 72. Claim a finger only when it means it
A draggable scene behind a page otherwise traps the scroll, or strikes the object on every swipe. On touch, hold the gesture back: claim it after 150 ms, or at once if the first move is sideways. A first move up or down drops it and the page scrolls. A tap counts on release.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Element/pointercancel_event (opened)
- **Library:** none, about 80 lines
- **Support:** all current browsers (not looked up)
- **Risk:** Only a non-passive `touchmove` can stop the scroll once claimed. Let one `pointerId` own the gesture and ignore the rest. Give `pointercancel`, blur and a lost button their own path that commits nothing, or a scroll fires the action
- **Fallback:** a button that does the same
- **I built one:** [press to break](catalog.md#press-to-break)

### 73. Resize a canvas just before you draw
Setting a canvas's size clears it. If a frame ends between the resize and the draw, whatever is behind it flashes through. With a render loop, only mark the size as stale and apply it inside the loop, right before the draw. With the loop off, resize and draw in the same task.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/HTMLCanvasElement/width (opened)
- **Library:** none needed
- **Support:** all
- **Risk:** The same applies to a change of render scale or pixel ratio, not only of size
- **Fallback:** not needed
- **I built one:** [one scene behind every page](catalog.md#one-scene-behind-every-page)

### 74. Notice a change of pixel density
A window moved to another screen keeps its CSS size, so no `ResizeObserver` fires and the canvas stays blurry or oversized. In the loop, compare `devicePixelRatio` with the value last used. For paused and reduced-motion pages, listen to `matchMedia(`(resolution: ${devicePixelRatio}dppx)`)` once, resize, then listen again with the new value.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/Window/devicePixelRatio (opened)
- **Library:** none needed
- **Support:** all current browsers (not looked up)
- **Risk:** The query names one density, so it must be made again after each change. Not tried with two real screens
- **Fallback:** the next resize fixes it
- **I built one:** [one scene behind every page](catalog.md#one-scene-behind-every-page)

### 75. In-page links that work every time
With a client-side router, a `#` link can do nothing the second time, and Back returns to the section instead of where the reader was. Send every such link through one function: set `location.hash`, then remove the `#` with `history.replaceState`, keeping the router's state.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/History/replaceState (opened)
- **Library:** none, about 30 lines
- **Support:** all
- **Risk:** The address no longer holds the section, so it cannot be copied from there. `:target` stops matching, so mark the section with an attribute. Turn smooth scrolling on for that one jump only, or Back and Tab crawl
- **Fallback:** plain `#` links without JavaScript
- **I built one:** [torn gold stroke and filling cracks](catalog-motion.md#torn-gold-stroke-and-filling-cracks)

### 76. A mail link that is not too long
A contact form with no server opens `mailto:` with the message in the address, and some mail apps cut or refuse a long one. Encode first. Over about 1900 characters, copy the message, open the mail with the subject only, and say to paste it.
- **Link:** https://www.rfc-editor.org/rfc/rfc6068 (opened; it is the `mailto:` format, not the source of the limit)
- **Library:** none needed
- **Support:** all
- **Risk:** 1900 is a margin under a commonly quoted 2000, not a tested limit. Encoding can make text several times longer. If copying fails, use the full link. No real mail app was tried
- **Fallback:** a "Copy message" button and the plain address
- **I built one:** on Studio's contact form

## Scenes driven by data

From the Exchange demo and the research before it. Links were read on 2026-12-25 through a tool that summarises pages, so check the wording before quoting.

### 77. Many colours from one dial
A whole sky follows one number. Register the colours with `@property`, put them in the key frames of a paused animation, and choose the moment with a negative `animation-delay`.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@property (read)
- **Library:** none needed
- **Support:** `@property` works across current browsers since July 2024 (same page). Tried in Chrome only
- **Risk:** A site-wide reduced-motion rule that shortens animations breaks it, so exempt it. A line that changes from light to dark meets its background on the way: jump instead
- **Fallback:** the registered first values, one still light
- **I built one:** [light of the simulated hour](catalog.md#light-of-the-simulated-hour)

### 78. Hash in the browser
A visitor can check a record without trusting the page's own sum. Encode the exact text as UTF-8 and call `crypto.subtle.digest("SHA-256", bytes)`.
- **Link:** https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/digest (read)
- **Library:** none needed. It offers SHA-1, SHA-256, SHA-384 and SHA-512
- **Support:** only on `https` and `localhost`
- **Risk:** The bytes must be identical, so fix the record's format. If one party supplies the record and the hash, a match proves nothing about that party
- **Fallback:** a small SHA-256 of your own; say that it is not an independent check
- **I built one:** [check this yourself](catalog-motion.md#check-this-yourself-a-seal-the-browser-recomputes)

### 79. One picture becomes another in stages
Two experiments found that animating the change from one chart to another can help people read it. Let things keep their identity, and work in stages: move out, rearrange, move in.
- **Link:** https://idl.uw.edu/papers/animated-transitions (read). In virtual reality, users preferred a map that turns into a bar chart over two views side by side: https://arxiv.org/abs/2006.14120 (read)
- **Library:** none needed
- **Support:** all
- **Risk:** Keeping identity can reveal who is who. Keep the total near a second (judgement)
- **Fallback:** show the end state
- **I built one:** [row that sorts itself into the order book](catalog.md#row-that-sorts-itself-into-the-order-book)

### 80. Isometric SVG
Flat drawings stand up as blocks without 3D. The transform is `rotate(30)`, `skewX(-30)` and `scale(1, 0.8602)`. Work out what stands behind what, and draw that first.
- **Link:** https://dev.to/geliogabalus (post on isometric diagrams with SVG; read)
- **Library:** none needed
- **Support:** all (not looked up)
- **Risk:** Blocks hide each other and heights are hard to compare. For quantities use a front view (judgement)
- **Fallback:** the flat drawing

### 81. Curves that do not overshoot
A smooth line through data can bulge past the real values. A monotone spline never goes above or below its neighbours.
- **Link:** https://github.com/benjitaylor/liveline (read; a small live line chart that uses them)
- **Library:** liveline 0.0.7 MIT, 22 KB without React. Before 1.0, so pin it
- **Support:** canvas or SVG: all (not looked up)
- **Risk:** Smoothing still suggests values between readings
- **Fallback:** straight lines, as the Exchange demo has

### 82. Check a font's glyphs before choosing it
A missing currency sign falls back to another font in the middle of a price. Open the font file and look for the sign and for figures of equal width (`tnum`).
- **Link:** https://github.com/google/fonts (read; the font files)
- **Library:** none needed
- **Support:** test only
- **Risk:** Of eleven files checked, three had no ₹: Martian Mono, Kalnia and Tektur. A subset can also drop a sign the full file has (judgement)
- **Fallback:** the currency code in letters

## Testing motion in headless Chrome

Run once on Chrome 159, macOS, Apple M5, `--headless=new`. Results are for that machine only.

- CSS animations and `requestAnimationFrame` do run (31 callbacks in 500 ms).
- For a repeatable frame, run `document.getAnimations().forEach(a => { a.pause(); a.currentTime = 5000 })`, then take the screenshot. It covers CSS and Web Animations, not canvas. For canvas, let the app accept a fixed time.
- Reduced motion: `page.emulateMedia({ reducedMotion: 'reduce' })` in [Playwright](https://playwright.dev/docs/api/class-page#page-emulate-media), or the same in [Puppeteer](https://pptr.dev/api/puppeteer.page.emulatemediafeatures). The underlying DevTools command worked.
- Timers: [Playwright Clock](https://playwright.dev/docs/clock) fakes frames, timers and `performance.now`. Its page does not mention CSS animations.
- WebGL: with no extra flags the real GPU was used. `--disable-gpu` alone gave no WebGL. Two SwiftShader flag sets did not behave as [Chromium's page](https://chromium.googlesource.com/chromium/src/+/main/docs/gpu/swiftshader.md) says. So check that the context exists, and log the renderer name, before trusting a blank or a pass.
- Headless cannot show touch momentum, the phone toolbar resizing, haptics, sound or a real frame rate. Test on a real phone.

## Not verified

- iOS haptics after iOS 26.5: one detailed bug report, no Apple statement, no device test.
- Firefox's WebGPU state beyond the feed.
- Which parts of WebGPU compute work on the WebGL 2 fallback.
