# Ideas from the web, not built yet

Collected on 2026-12-25, in three rounds. Strongest first in each group. When you build one, move it to [catalog.md](catalog.md) or [catalog-motion.md](catalog-motion.md).

**How sure this is.** Nobody opened these sites in a browser. What happens comes from write-ups, mostly by the sites' own makers, read through a tool that summarises pages. Recheck numbers before quoting. "Search only" means only a search result or listing line was seen. Effort and "suits" are opinions.

- **Effort:** S is under a day, M is 1 to 3 days, H is a week or more, for one developer.
- **Suits:** Portfolio, Insurer and Startup are defined in [catalog.md](catalog.md). Studio is my software studio's site, now built, so check its entries before adding to it. Exchange is its product demo, also built.
- **Source:** the first link is the site, the second the write-up. Where a write-up's address trips this repo's secret scan, the link goes to that day's archive page, which lists the post.
- Take the idea, never the code or assets, unless the licence allows it.

## Start with these

1. [Link grows into the page title](#page-changes): cheap, quiet, and works on any stack.
2. [Logo handoff](#scroll-stories): ties the hero to the story.
3. [Cut-out preloader, shown once](#loading-and-intro): a strong first second that never repeats.
4. [Cursor captions](#pointer), with the [centre-item label](#phones) on phones: a clean work grid.
5. [Bar wipe with the project title](#page-changes): one shared transition brands a small site.
6. [One object that becomes each project](#heroes): one asset carries the whole site.
7. [Infinite drag canvas](#menus-and-navigation) with real links.
8. [Hiding dock](#menus-and-navigation): modern navigation for little code.
9. [Sticky-note pricing](#hover-and-small-interactions): makes a plain section memorable.
10. [Time-of-day theme with a draggable ring](#time-place-and-presence): the site differs on each visit.
11. [Secret on a small mark](#games-toys-and-easter-eggs): rewards the curious and costs no layout.
12. [Contribution skyline](#data): real data, no invented numbers.

## Heroes

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| One object, many shapes | One 3D object changes shape and colour as you pick each project; lines thicken near the cursor | Per-vertex mix, same vertex count | M to H | Studio | [houmahani.com](https://houmahani.com), [write-up](https://tympanus.net/codrops/2026/11/26/houmahani-kane-portfolio/) |
| Sliding tiles | Tiles slide into empty cells, some change shape, those near the cursor shrink | GSAP, CSS variables, MorphSVG | M | Studio, Startup | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Playable headline | Each letter is a note of a pentatonic scale; hover lights and plays it, scroll does it on phones | Web Audio | M | Portfolio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Poppable bubbles | Tap bounces, double tap pops, drag draws a new ring | One WebGL 2 shader with distance fields, Canvas 2D fallback, a reduced-motion path | M | Studio | [yichenxie.com](https://yichenxie.com), [write-up](https://tympanus.net/codrops/2026/10/06/yichen-xie-portfolio/) |
| Plucked rollers and ribbons | The pointer pushes springy rollers, each plays a note; a pulled ribbon rings down | Vertex bend, damped oscillation, Tone.js | H | Portfolio | [clipo.one](https://clipo.one), [write-up](https://tympanus.net/codrops/2026/12/23/clipo/) |
| Spectrum bars | Seven bars each play a track on hover and move like meters | `AnalyserNode` | M | Portfolio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Particle logo | Particles swirl round the logo | WebGL | M | Studio | [orchestrated.nl](https://orchestrated.nl), [write-up](https://tympanus.net/codrops/2026/12/15/orchestrated/) |

## Scroll stories

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Logo handoff | The logo leaves the hero and docks into the next section | Tween tied to scroll between two measured boxes | S to M | Studio, Startup | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Bars become the reel | Hero bars widen on scroll until they merge into a full-screen video | Pinned section, ScrollTrigger | M | Studio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Orbiting steps | Process icons circle the mark | MotionPath on SVG | S | Studio, Startup | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Comic that assembles itself | Scroll moves a camera along the panels of a page. For each new chapter they start scattered, then slide together into the full page. It rewards arriving; keep plain text for reading | React Three Fiber, Lenis, GSAP. The write-up names no reduced-motion path | H | Studio | [ten.375.studio](https://ten.375.studio/en), [write-up](https://tympanus.net/codrops/2026/07/08/) |
| Words that light up | Words light in turn; a video plays when its word arrives | SplitText | S without sound | Studio, Startup | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Eased sticky | Sticky elements slow into place instead of stopping dead | "CSS sticky with easing"; detail not given | S to M | All | [sticky.jesperlandberg.com](https://sticky.jesperlandberg.com/), [write-up](https://tympanus.net/codrops/2026/12/17/new-on-the-creative-web-1/) |
| Colour split on a fling | Red and blue separate only above a speed, in the direction of the fling | Fragment shader, frame-rate-corrected easing | M | Portfolio, Studio | [juanmoraromero.com](https://juanmoraromero.com), [write-up](https://tympanus.net/codrops/2026/10/22/juan-mora-romero-portfolio/) |
| Scroll-bent gallery | A column of work bends into a barrel as you scroll faster | Vertex shader driven by velocity | H | Studio | [mathiasadolfsson.dev](https://mathiasadolfsson.dev), [write-up](https://tympanus.net/codrops/2026/11/05/mathias-adolfsson-portfolio/) |
| Guide who plays when you stop | When scrolling stops, a mascot moves into the 3D scene that fills most of the screen and plays | three.js, spring lag | H | Portfolio | [clipo.one](https://clipo.one), [write-up](https://tympanus.net/codrops/2026/12/23/clipo/) |

## Page changes

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Link grows into the title | A menu link enlarges into the next page's heading and reverses on exit | Swup and GSAP Flip; view transitions could do it (opinion) | S to M | Portfolio, Studio | [joffreyspitzer.com](https://joffreyspitzer.com), [write-up](https://tympanus.net/codrops/2026/02/18/) |
| Bar wipe with the title | Five bars carry the project's title, then open from the middle to show the project | Halves inside `overflow: hidden` | S to M | Studio | [goodgrowth.com](https://goodgrowth.com), [write-up](https://tympanus.net/codrops/2026/08/27/) |
| Back to the same spot | A chosen card leaves last. Coming back returns you to the same place in an endless grid, so nobody loses their way | GSAP; how the place is kept is not stated | S to M | Studio, Portfolio | [197historiasilustradas.com](https://www.197historiasilustradas.com/en), [write-up](https://tympanus.net/codrops/2026/12/21/197-historias-ilustradas/) |
| Label leads the way | The cursor's label travels to the next page's hero | GSAP | M | Studio | [au-rel.io](https://au-rel.io), [write-up](https://tympanus.net/codrops/2026/11/09/au-rel-io/) |
| Pull into the next world | Scroll past the footer and a window opens on the next page, already running; pull far enough and it fills the screen. Keep the plain link, or people arrive by accident | three.js; only the visible rows of the next scene are drawn | H | Studio | [emotion-agency.com](https://emotion-agency.com), [write-up](https://tympanus.net/codrops/2026/12/18/emotion-agency/) |
| Magazine zoom-out | The page zooms out, splits into strips, and the next one zooms in; back reverses it | GSAP, `clip-path` | H | Studio | [brandonyasin.com](https://brandonyasin.com), [write-up](https://tympanus.net/codrops/2026/11/04/brandon-yasin-portfolio/) |
| Slide becomes the backdrop | A clicked card unbends into the case page's background | GSAP and a shader | H | Studio | [mathiasadolfsson.dev](https://mathiasadolfsson.dev), [write-up](https://tympanus.net/codrops/2026/11/05/mathias-adolfsson-portfolio/) |

## Menus and navigation

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Hiding dock | A floating dock replaces the navbar and hides at the hero and footer | How it hides is not stated | S | Portfolio, Studio | [raviklaassens.com](https://www.raviklaassens.com/), [write-up](https://tympanus.net/codrops/2026/04/07/) |
| Infinite drag canvas | Drag any direction for ever; items stay real links | Two offsets with modulo | M | Studio | [juanmoraromero.com](https://juanmoraromero.com), [write-up](https://tympanus.net/codrops/2026/10/22/juan-mora-romero-portfolio/) |
| List-to-grid switch | Items glide to new places when the view changes | A class and GSAP Flip | S | Portfolio, Studio | [joffreyspitzer.com](https://joffreyspitzer.com), [write-up](https://tympanus.net/codrops/2026/02/18/) |
| Bar becomes a card | The top bar turns into a centred card on scroll, and back | Not stated | M | Studio, Startup | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Menu of live pages | Menu tiles are small live copies of the real pages; the chosen one becomes the page | Components mounted in a preview mode, `inert` | H | Studio | [brandonyasin.com](https://brandonyasin.com), [write-up](https://tympanus.net/codrops/2026/11/04/brandon-yasin-portfolio/) |
| Desk as navigation | The computer links to work, a photo frame to about; hovering shows where each goes | Spline 3D scene | M | Portfolio | [ultragrid.studio](https://ultragrid.studio/), [write-up](https://tympanus.net/codrops/2026/09/30/ultragrid-portfolio/) |
| Globe of projects | Swipe a globe; it settles on one project with a magnetic stop | three.js, orthographic camera | H | Studio | [goodgrowth.com](https://goodgrowth.com), [write-up](https://tympanus.net/codrops/2026/08/27/) |
| Curved carousel | Projects sit on half an oval and stretch when moving fast | Trigonometry and a TSL shader | M to H | Studio | [mathiasadolfsson.dev](https://mathiasadolfsson.dev), [write-up](https://tympanus.net/codrops/2026/11/05/mathias-adolfsson-portfolio/) |
| Manual as navigation | A machine's manual is the menu, and a designed data screen takes over when the live picture fails | Not stated | M to H | Studio, Exchange | [Stripe holiday site](https://www.awwwards.com/sites/stripe-bfcm-machine) (gallery page) |

## Pointer

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Cursor captions | Title, category and year follow the pointer; tiles carry no captions | Pointer tracking | S | Studio, Portfolio | [au-rel.io](https://au-rel.io), [write-up](https://tympanus.net/codrops/2026/11/09/au-rel-io/) |
| Flow-map smear | A picture smears like liquid behind the cursor with a colour offset | Ping-pong flow map, one shader | M | Studio | [goodgrowth.com](https://goodgrowth.com), [write-up](https://tympanus.net/codrops/2026/08/27/) |
| Context cursor | Ring, dot, text bar or arrows depending on the target | Follower element. Keep the system cursor | M | Studio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Halftone trail | The pointer leaves printed dots that bleed onto the pictures and shrink over anything clickable, so the effect also says what can be pressed | Two passes: a fading texture, then a dot pattern | M | Studio, Portfolio | [ten.375.studio](https://ten.375.studio/en), [write-up](https://tympanus.net/codrops/2026/07/08/) |
| Ink drawn in characters | Strokes spread like ink in water and fade, drawn as text symbols. Off on phones | Two render targets that swap, a small glyph atlas, three.js | M | Portfolio | [modus.fantik.studio](https://modus.fantik.studio/), [write-up](https://discourse.threejs.org/t/96991) |
| World under the page | The cursor's trail uncovers a pixel world; a click starts a game | Not stated | M | Portfolio | [6g-studio.com](https://6g-studio.com/), [write-up](https://tympanus.net/codrops/2026/12/04/6g-studio-portfolio/) |
| Second cursor as guide | A named second cursor points things out. It was on an earlier version of this site | Not stated | M | Portfolio | [andrewreff.com](https://andrewreff.com/projects/a-portfolio-that-talks-back) |

## Text

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Code that colours itself | Code samples are coloured with no script | A font feature. Licence not verified | S | Portfolio | [geist-mono-highlight](https://geist-mono-highlight.vercel.app/), [write-up](https://tympanus.net/codrops/2026/12/23/new-on-the-creative-web-2/) |
| Burning selection | Selected text turns into fire, ice or lightning | WebGL | M | Portfolio | [hyperselect](https://alixsep.github.io/hyperselect/), [write-up](https://tympanus.net/codrops/2026/12/17/new-on-the-creative-web-1/) |
| Text that flows round a live shape | The about text wraps a floating character | A measured exclusion shape, updated several times a second | M to H | Portfolio | [6g-studio.com](https://6g-studio.com/), [write-up](https://tympanus.net/codrops/2026/12/04/6g-studio-portfolio/) |
| Title that melts and sheds sparks | The title melts under the pointer and sparks fly along the stroke; it sleeps when still. For one title, never for text to read | A small fluid simulation drives 4,000 particles; WebGPU, TSL. No fallback stated | H | Studio | [text-shed demo](https://spark.ethanchiu.io/fx/text-shed), [write-up](https://tympanus.net/codrops/2026/12/22/the-spark/) |
| Letters that swell | 3D letters push out near the pointer, change hue with speed, and spring back | WebGPU compute, TSL. No fallback stated; licence not stated | M | Studio | [write-up with demo](https://tympanus.net/codrops/2025/07/22/), Jul 2025 |

## 3D and physics

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Zero-gravity switch | One toggle inverts the colours, floats every card and slows the music | `mix-blend-mode` and a physics state | M, S without 3D | Studio | [6g-studio.com](https://6g-studio.com/), [write-up](https://tympanus.net/codrops/2026/12/04/6g-studio-portfolio/) |
| Bubbles that ring the glass | Stir bubbles in a glass ball; each hard hit bulges the glass and plays a note, lower for bigger bubbles. Quiet by default, starts on the first touch | Position-based physics on the CPU, WebGPU, Web Audio with eight voices at most. Repo has no licence | M to H | Portfolio | [garden anomaly](https://dasprinzip.com/tinker/day41), [write-up](https://tympanus.net/codrops/2026/08/06/) |
| Draggable physics cards | Real HTML cards can be thrown about. Add a reset button and leave vertical scroll alone on phones | matter-js, MIT | M | Studio | [cardstock](https://github.com/AitorGallardo/cardstock) |
| 3D path marquee | Cards travel along a drawn curve | React component. Licence not verified | S | Studio | [3d-path-marquee](https://3d-path-marquee.danielpetho.com/), [write-up](https://tympanus.net/codrops/2026/12/23/new-on-the-creative-web-2/) |
| Cloth posters | Posters hang from two pins and move in the wind | 50x75 plane, noise | M | Studio | [juanmoraromero.com](https://juanmoraromero.com), [write-up](https://tympanus.net/codrops/2026/10/22/juan-mora-romero-portfolio/) |
| Jelly glass grid | Drag an endless grid of glass video cards; the sheet lags, ripples and settles. Add links and arrow keys, which the write-up does not mention | WebGPU cloth solver, TSL, Motion. No fallback stated | H | Studio | [infinite-jelly-glass](https://infinite-jelly-glass.shader.se/), [write-up](https://tympanus.net/codrops/2026/09/08/) |
| Paper that folds and burns | Sheets roll, peel and burn | React Three Fiber, fluid solver, `paperlab` 0.9, Apache-2.0 | H, M to reuse | Portfolio | [paperlab](https://paperlab.nawwara.studio/), [write-up](https://tympanus.net/codrops/2026/10/18/real-folds-real-fire/) |
| Peelable cards | A corner lifts on hover; drag curls the card off, release and it flies back | Bend shader, springs | H | Studio | [clipo.one](https://clipo.one), [write-up](https://tympanus.net/codrops/2026/12/23/clipo/) |
| Take-apart model | Turn, open and dismantle an object piece by piece | 3D model | H | Startup | [delorean.evilrabbit.com](https://delorean.evilrabbit.com/), [write-up](https://tympanus.net/codrops/2026/12/23/new-on-the-creative-web-2/) |
| Clock full of shapes | Clock hands plough through 84 shapes; the cursor stirs | WebGPU compute, WebGL 2 fallback | H | Studio | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |

## Hover and small interactions

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Sticky-note pricing | A note curls on hover and turns like a page on click | Cylinder bend shader | M | Studio, Startup | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Lift by distance | Items near the cursor rise and change colour, falling off with distance | A weight function | S to M | All | [clipo.one](https://clipo.one), [write-up](https://tympanus.net/codrops/2026/12/23/clipo/) |
| Plucked underline | A link's underline opens where the pointer entered and rings like a string, 400 to 1200 ms. Flat for keyboard and reduced motion; a tap plucks it too | One SVG path, `scaleY` and `linear()`. MIT | S | All | [plucked-underline](https://microinteractions.dev/plucked-underline/) |
| Radio dot that pours | The chosen dot flows from the old option to the new one in 340 ms. Arrow keys skip it | Real radio inputs, an SVG blur filter, Web Animations. MIT | S | Startup, Insurer | [gooey-radio-group](https://microinteractions.dev/gooey-radio-group/) |
| Object switches | Toggles behave like a lamp cord or a toaster | Not stated | S to M | Portfolio | [turn-me-on](https://turn-me-on.shreerajnarwade.com/), [write-up](https://tympanus.net/codrops/2026/12/23/new-on-the-creative-web-2/) |

## Loading and intro

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Cut-out preloader | A small square in the logo opens to a rectangle, then the full screen (steps timed at 0.3, 1.1 and 0.8 s) | SVG even-odd `clip-path` | S to M | Studio | [raviklaassens.com](https://www.raviklaassens.com/), [write-up](https://tympanus.net/codrops/2026/04/07/) |
| Intro shown once | Intro lines land exactly on the page's real lines; return visits skip it | `getBoundingClientRect`, `sessionStorage` | M | Studio, Portfolio | [juanmoraromero.com](https://juanmoraromero.com), [write-up](https://tympanus.net/codrops/2026/10/22/juan-mora-romero-portfolio/) |
| Honest counter | Shows the lower of the animation and the real progress; skipped on reload | Not stated | S | Studio | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Stepped counter into video | 0 to 100 in chunky steps, then the background moves into the video's slot | GSAP `steps(14)` and Flip | S to M | Studio | [joffreyspitzer.com](https://joffreyspitzer.com), [write-up](https://tympanus.net/codrops/2026/02/18/) |
| Insert-disc boot | A spinning disc and a console boot screen | CSS `rotateY`, Web Audio | M | Portfolio | [goodgrowth.com](https://goodgrowth.com), [write-up](https://tympanus.net/codrops/2026/08/27/) |

## Footer and contact

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Looping footer scene | Two swords fight. Use an object the brand owns. Whether it loops is not stated | GSAP timeline | S | Studio | [raviklaassens.com](https://www.raviklaassens.com/), [write-up](https://tympanus.net/codrops/2026/04/07/) |
| Instrument footer | Across picks the note, up and down sweeps a filter, speed sets the volume; a ghost cursor shows how | Web Audio, no samples | M | Portfolio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Tree that answers the form | A tree stands by the contact form. An error flashes its leaves red-orange; success turns them green and they fall 2.5 times faster. Keep the written message | A shader pulse with a colour and a fall rate | M, H with the tree | Studio, Portfolio | [emotion-agency.com](https://emotion-agency.com), [write-up](https://tympanus.net/codrops/2026/12/18/emotion-agency/) |
| Note behind torn paper | A torn piece of paper in the footer hides a discount. A message works too | Not stated | S | Studio, Portfolio | [serotoninn.com](https://serotoninn.com/), [write-up](https://tympanus.net/codrops/2026/11/16/) |
| Submit fireworks | Sending the form sets off fireworks in the footer. No longer live | Texture | S | Studio | [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Mosaic people | The footer video is redrawn as crosses and dots; the cursor flips cells | Depth-map video | H | Studio | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |

## Characters

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Self-portrait puppet | A photo head on a stick figure turns to the pointer; controls change its actions | Poses as JSON on a 2D canvas | M | Portfolio | [au-rel.io](https://au-rel.io), [write-up](https://tympanus.net/codrops/2026/11/09/au-rel-io/) |
| Eyes lead, head follows | A face looks first, then turns. Renders only while moving | Web component, MIT | S | Studio, Startup | [bot-avatar](https://tympanus.net/codrops/discover/bot-avatar/) |
| Head-turning mascot | Nine head directions and nine expressions; it blinks when clicked | React, sprite sheet, MIT | S to M | Studio | [page-mascot](https://raw.githubusercontent.com/nilbuild/page-mascot/main/README.md) |
| Cat that follows the pointer | It naps while you type and can avoid parts of the page | Oneko, MIT code; the art's history is separate | S | Portfolio | [oneko](https://tympanus.net/codrops/discover/oneko/) |

## Games, toys and easter eggs

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Secret on a small mark | Hover the ® and it spins like a coin; wait and muffled game music opens up; click to play | Low-pass filter | S to M | Studio, Portfolio | [6g-studio.com](https://6g-studio.com/), [write-up](https://tympanus.net/codrops/2026/12/04/6g-studio-portfolio/) |
| One-rule toy | "Draw a perfect circle": one rule and a score. Give it its own page. Known from press articles; the site blocked our tools | Canvas | S to M | Portfolio | [neal.fun](https://neal.fun/) |
| Console note | A short greeting for people who open the developer tools. No secrets in it | `console.log` with `%c`. Search only | S | All | [blog](https://www.bryanbraun.com/blog/), post "Several Ways to Hide Easter Eggs on your Website", 1 Apr 2018 |
| Holiday touch on the logo | The logo changes on hover for a season. Put the dates in code so it switches itself off | Listing only | S | Studio, Startup | [designspells.com](https://www.designspells.com/) |
| Working gadget on a 404 | A usable iPod on a music service's 404 page | Listing only | M | Portfolio | [designspells.com](https://www.designspells.com/) |
| Key-sequence secret | A key code unlocks something. Add a tap version for phones, such as five taps on the logo | `keydown` | S | Portfolio | See [techniques.md](techniques.md) 62 |
| Hidden retro mode | After a first visit to the site's dream game, a pixel shard sometimes drifts by; click it for an 8-bit version of that game. On phones, hold a shard until it cracks to enter the dream | Canvas 2D | H | Portfolio | [daikifujita.com](https://daikifujita.com/), [write-up](https://tympanus.net/codrops/2026/12/09/daiki-fujita-portfolio-2026/) |
| Golf-course portfolio | Case studies are holes, with a playable first tee | Canvas, WebGL, Blender | H | Portfolio | [andrewreff.com](https://andrewreff.com/projects/a-portfolio-that-talks-back) |
| Webcam game | Steer by leaning and crouching. The camera prompt is a hurdle | Body tracking | H | Portfolio | [prea-kitesurf](https://prea-kitesurf.pages.dev/), [write-up](https://tympanus.net/codrops/2026/12/23/new-on-the-creative-web-2/) |
| Toy market you can steer | Change how orders arrive, send your own, and watch the order book answer. It teaches the book by play | Small simulation, SVG or canvas | M | Portfolio, Exchange | [order book model](https://nikhedonia.net/articles/order-book-model) |

## Sound

Off until asked for, with a mute that is remembered and a pause when the tab is hidden. Nothing may depend on sound.

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Sounds that do not repeat | Several variations per button, never the same twice running, panned by the cursor | Web Audio | M | Portfolio | [orchestrated.nl](https://orchestrated.nl), [write-up](https://tympanus.net/codrops/2026/12/15/orchestrated/) |
| Recorded button sounds | Real clicks and toggles. Licence not verified | Audio samples | S | Portfolio, Studio | [buttons.joshwcomeau.com](https://buttons.joshwcomeau.com/) |
| Sound or silence at the door | The visitor picks before entering. It costs everyone one click | The click unlocks audio | S | Portfolio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Section chords | Each section has its own progression and changes on the next bar | Web Audio | H | Portfolio | [orchestrated.nl](https://orchestrated.nl), [write-up](https://tympanus.net/codrops/2026/12/15/orchestrated/) |
| Tape stop between rooms | On a page change the old track slows like a stopping tape and the next one speeds into place; hovering a menu muffles everything | Playback rate to .5 and a low-pass filter to 200 Hz, 1.6 s. Howler, Web Audio | S to M | Studio, Portfolio | [emotion-agency.com](https://emotion-agency.com), [write-up](https://tympanus.net/codrops/2026/12/18/emotion-agency/) |

## Time, place and presence

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Time-of-day theme with a ring | Theme and photos follow local time; drag a ring to change the hour | CSS variables, GSAP Draggable, a script in the head to avoid a flash | M | Portfolio | [brandonyasin.com](https://brandonyasin.com), [write-up](https://tympanus.net/codrops/2026/11/04/brandon-yasin-portfolio/) |
| Now page | What I am focused on at present, with a date. Delete it when stale | Text | S | Portfolio | [nownownow.com](https://nownownow.com/about) |
| Greeting from the visitor's clock | A greeting that fits the hour, with a neutral default. No location lookup | Local time in the browser. The linked script is GPL-3.0 | S | Portfolio | [greeter](https://github.com/kmoo/greeter) |
| One shared object | A lamp anyone can switch, or a plant that grows with clicks. Real counts only, with a rate limit | A small backend | M | Portfolio, Studio | [playhtml.fun](https://playhtml.fun/) |
| Shared weather | Every visitor sees the same day, night and season | Not stated | M to H | Portfolio | [case study](https://www.awwwards.com/brunos-portfolio-case-study.html) |
| Live cursors | Other visitors' cursors, kept faint, and nothing when alone | PartyKit and a server | M | Studio | [cursor-party](https://github.com/partykit/cursor-party) |
| Moderated guestbook | Every entry is read by hand, then published as static text | A form and a review step | M | Portfolio | [susam.net](https://susam.net/reinstated-guestbook.html) |
| Now playing | The current track, hidden when nothing plays. Leaks habits, and the music service's rules change | Search only | S to M | Portfolio | [SpotLive](https://github.com/seven-317/SpotLive) |

## Sharing

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Result pages with previews | My scorecard, extended: one static page per result, so a shared link shows its own picture | State in the address, static pages | S to M | Portfolio | [dev.to](https://dev.to/1436941541), post "The Share Button Is the Product", 5 Jul 2026 |
| Plain-text result | A short summary with emoji for right and wrong answers, beside the picture | Native share, then clipboard, then download | S | Portfolio | [quiz share](https://cardano.org/docs/get-involved/components/quiz-share/) |
| Keep your drawing | Visitors doodle, save it, or send it to a gallery. Approve before showing | Canvas | M | Portfolio | [scribbles.gallery](https://scribbles.gallery) (loads; not explored) |
| Archive of past versions | Each year's design stays online | Static copies | S | Portfolio | [lynnandtonic.com](https://lynnandtonic.com/archive/) |
| Colophon | What the site is built with. Update it when the stack changes | Text | S | Portfolio, Studio | [una.im](https://una.im/colophon) |

## Data

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Contribution skyline | Each day of code contributions is a tower | Data-driven 3D, or a flat SVG | H, M flat | Portfolio | [git.gp](https://www.git.gp/), [write-up](https://tympanus.net/codrops/2026/12/23/new-on-the-creative-web-2/) |
| Stack price counter | Cards swap tools and the total counts to the price of the stack. Real prices only | Tween | S | Startup | [loopsii.com](https://loopsii.com), [write-up](https://tympanus.net/codrops/2026/11/28/loopsii/) |
| Faders with real units | Drag a fader; the readout is in real units and clicks at stops | Web Audio | M | Startup, Portfolio | [dkton.at](https://dkton.at), [write-up](https://tympanus.net/codrops/2026/11/12/dkton/) |
| Order book you can grab | Drag your own block along the price axis to set the price and pull its top to set the amount; the form stays in step. In a laboratory experiment people strongly preferred point-and-click ordering on a drawn book | Pointer events on SVG, with the form as the keyboard way | M | Exchange | [Cambridge Core](https://www.cambridge.org/core) (an experiment on drawn order books; first 60% read; the full address trips the scan) |
| Limit slider that says how likely | Two sliders set your price limits, and a note says how likely a trade is at that limit. From a field project with a real local market | Range inputs and one sentence | S | Exchange, Startup | [field study](https://ar5iv.labs.arxiv.org/html/1905.07242) |
| Heat trail of the order book | Time runs across, price up. Brightness shows how much waited at each price, dots show trades by size | Canvas 2D | M | Exchange, Portfolio | [bookmap.com](https://bookmap.com/) (their guide to market depth) |
| Flow only when something flows | Lines between parts appear only while there is a flow, and a part changes side when the direction turns | SVG | S to M | Exchange | [openHAB forum](https://community.openhab.org/) (thread 169412, an energy flow widget) |
| Check one row without seeing the rest | The browser recomputes hashes step by step from one row up to a published root; flip a bit and it is rejected. It proves nothing if one party supplies row, proof and root | Merkle tree, Web Crypto | M | Exchange | [Merkle proof demo](https://github.com/systemslibrarian/crypto-lab-merkle-proofs) |

## Phones

| Idea | What happens | Technique | Effort | Suits | Source |
|---|---|---|---|---|---|
| Centre-item label | The grid becomes a feed and the label follows the item in the middle | One observer; one video element reused | S to M | Studio, Portfolio | [au-rel.io](https://au-rel.io), [write-up](https://tympanus.net/codrops/2026/11/09/au-rel-io/) |
| One swipe, one item | A light swipe moves exactly one project | Snap worked out from where the swipe began | S | Studio | [goodgrowth.com](https://goodgrowth.com), [write-up](https://tympanus.net/codrops/2026/08/27/) |
| Haptic tick | A small buzz on a confirmed action. A bug report says iOS 26.5 and later allow it only on a real tap of a switch input. Not checked on a device. A bonus only | web-haptics, MIT | S | All | [web-haptics](https://github.com/lochie/web-haptics) |

## Leads nobody has looked at

Listed by galleries. Behaviour not verified. Open them before using them.

- Awwwards Sites of the Month 2026: [why.zero.university](https://why.zero.university/), [era-residence.com](https://www.era-residence.com/), [lamalama.com](https://lamalama.com/), [sondaven.com](https://sondaven.com/en). [List](https://www.awwwards.com/websites/sites_of_the_month/)
- Webby 2026, best visual design (aesthetic): Igloo Inc (winner), [The Renaissance Edition](https://www.shopify.com/editions/winter2026) (People's Voice), [phantom.land](https://phantom.land/) (nominee). [List](https://winners.webbyawards.com/winners/websites-and-mobile-sites/features-design/best-visual-design-aesthetic)
- Minimal Gallery, December 2026: [filip.fyi](https://filip.fyi/), [tommu.services](https://tommu.services/), [kaitamaki.com](https://kaitamaki.com/)
- Dark Mode Design: [thilina.dev](https://thilina.dev), [habitkit.app](https://habitkit.app), [builtbyforme.com](https://builtbyforme.com)
