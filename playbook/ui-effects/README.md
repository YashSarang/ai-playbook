# UI effects

Every animation, feature and playful extra on my websites, how each was built, and the best ideas from the web I have not used yet. It is here so that any agent building a site for me reuses what worked.

| Page | What it holds |
|---|---|
| [catalog.md](catalog.md) | Built: scenes, pointer effects, characters, games, sound (38 entries) |
| [catalog-motion.md](catalog-motion.md) | Built: motion rules, arrivals, scroll, page changes, controls, demos, illustration (56 entries) |
| [recipes.md](recipes.md) | Numbers and code to rebuild the particle hero, the game and its card, the page-change wave, the arrival system, a breakable object, one scene for every page and a row that sorts into a chart |
| [ideas.md](ideas.md) | Not built yet: 113 ideas with sources, strongest first |
| [techniques.md](techniques.md) | 82 techniques: how, link, library, licence, size, support, fallback |
| [sources.md](sources.md) | Where to look, what to read, how to refresh these pages, and the log |

Last refreshed on 2026-12-25, when a product demo of my software studio (**Exchange**) was added. The catalogue was written from source code and test notes, not from watching the sites, and the ideas from write-ups. Each page says what is not verified.

## How an agent uses this

1. Read this page, then only the entries the table below points to.
2. Prefer something already built: copy its approach, values and fixes. The biggest have a full [recipe](recipes.md). Portfolio is the main source of drop-in parts. The other four repos (Insurer, Startup, Studio, Exchange) are private, so ask me for access.
3. Change the shapes, colours and words to fit the new brand. Two of my sites should not look related.
4. Need something new? Take it from [ideas.md](ideas.md), then find its method in [techniques.md](techniques.md).
5. When it ships, add it to the catalogue with its cost, fallbacks and every bug you fixed.

## Principles

1. **One strong idea per site.** Portfolio is a market that turns into a pond. The insurance site is water and ribbons. The studio site is a broken bowl mended with gold. The exchange demo is a row of houses that sorts itself into the order book. Every effect comes from that idea; anything that does not is cut.
2. **Ration the showpieces.** The insurance site allows four. Everything else is quick and small. One thing pulses at a time.
3. **Real text in the DOM.** Canvas and WebGL are decoration behind it: `aria-hidden`, no pointer events, never over text.
4. **Motion answers an action.** A scroll, a hover, a click, a drop. Portfolio's text never moves on arrival, and both sites go quieter where people read.
5. **The finished state is the base CSS.** Scripts only add the waiting state, so nothing is lost when a script fails.
6. **Small amounts.** 3 to 4% scale, 3 to 6 degrees of tilt. Big movement only for the showpieces.
7. **Platform first.** CSS, Canvas 2D, Web Animations, view transitions, scroll timelines. A library earns its place for shared layout and exit animation.
8. **Honest play.** Demos say what is simulated. No counters on invented figures. Credit borrowed ideas.

## What must always hold

| Rule | Check |
|---|---|
| **Reduced motion** | Movement sits inside `prefers-reduced-motion: no-preference`. Scripts, canvas and WebGL check it too, listen for changes, and draw one still frame. A lost animation leaves a visible confirmation |
| **Pause control** | Anything that moves by itself for over 5 seconds alongside other content can be paused, stopped or hidden ([WCAG 2.2.2](https://www.w3.org/WAI/WCAG22/Understanding/pause-stop-hide.html)). One button stops loops, canvas, marquees and sound |
| **Keyboard** | Every hover effect also works on `:focus-visible`. Every drag has a button or key. Single-letter shortcuts can be turned off ([WCAG 2.1.4](https://www.w3.org/WAI/WCAG22/Understanding/character-key-shortcuts.html)) |
| **No hidden content without JavaScript** | Turn JavaScript off: all text and links are there |
| **No WebGL** | Block it: a picture or gradient shows. Handle a lost context |
| **Idle cost** | Loops stop off screen, in a hidden tab and at rest. Pixel ratio is capped at 2, lower for heavy shaders |
| **Same speed everywhere** | Easing uses elapsed time, not frames, or it runs twice as fast at 120 Hz |
| **Phones** | Size from `lvh` or `svh`, never `innerHeight`. Vertical swipes always scroll. Inputs are 16 px |
| **Flashing** | Never more than three flashes a second ([WCAG 2.3.1](https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html)) |
| **Sound** | Off until asked for |

Known gaps on my own sites, so do not copy them: Portfolio's demo timers ignore reduced motion, its lantern gives no reduced-motion feedback, and its backdrop, capybara and sphere never pause off screen. The startup site hides some content without JavaScript, and its scroll-bound movement ignores reduced motion. On the studio site, phones have no way to open the command menu, the companion cannot be dragged by keyboard, and nobody has listened to the sound or tried a real phone. The exchange demo does not work without JavaScript, its layout during the tour depends on `:has()`, and nobody has tried it on a real phone, in Safari or Firefox, or with a screen reader.

## How I add motion to a site

1. **Inventory.** An agent lists what the site already does, its brand shapes, its stack, and which text must not change.
2. **Research.** Agents read this folder first, then the web for what is missing. Every finding keeps its URL.
3. **Concepts with prototypes.** Several agents each propose one idea for the whole site, with a small working page.
4. **Judges.** Other agents score them on fit, readability, cost and fallbacks. Take the winner, plus the best parts of the rest.
5. **Spec.** One document: the idea, motion tokens, the few showpieces, and for each effect its trigger, values and fallbacks.
6. **Parallel build.** One agent per area, with separate files. Shared tokens and the arrival system are built first.
7. **Review.** Fresh agents look for bugs, broken fallbacks and changed text. One fix pass follows.
8. **Browser checks.** See below. Say plainly what was not checked.

Steps 7 and 8 wait for my yes and run once, after the build is final ([why](../orchestration.md#testing-once-at-the-end-when-i-say-so)). The strongest model runs the job and takes the decisions that matter. Cheaper ones do the rest.

**Browser checks:** desktop, and a real phone height (390x664, which leaves room for the browser's toolbar). Repeat with reduced motion, JavaScript off, WebGL blocked, keyboard only, and both themes. Go through every page change, including back. Desktop Chrome cannot show touch momentum, the toolbar resizing, haptics or a phone's frame rate, so try a real phone. [How to test motion in headless Chrome](techniques.md#testing-motion-in-headless-chrome).

## I want X, use Y

| I want… | Use | Avoid |
|---|---|---|
| A hero people remember | [Particle swarm](catalog.md#particle-swarm-story), or [ribbon sea](catalog.md#ribbon-sea-with-a-boat) for a calmer brand. For one object that carries the whole site, [a scene behind every page](catalog.md#one-scene-behind-every-page) | A stock globe or gradient |
| Atmosphere on every page | [Living backdrop](catalog.md#living-backdrop) or [dithered sea](catalog.md#dithered-noise-sea) | Video backgrounds |
| A headline that arrives | [Word by word, in CSS](catalog-motion.md#word-by-word-headline) | Fading the largest element in from zero |
| Sections that arrive | [Arrival system](catalog-motion.md#arrival-system), then [arrivals by content](catalog-motion.md#arrivals-chosen-by-content) | The same fade-up everywhere |
| The pointer to matter | [Cursor ribbon](catalog.md#cursor-ribbon-and-click-sparks) or [pixel trail](catalog.md#pixel-trail) | Hiding the system cursor |
| Scroll progress | [Boat strip](catalog-motion.md#boat-strip-scroll-progress-in-the-header) | A line that crosses the text |
| To show steps | [Step ribbon](catalog-motion.md#step-ribbon-and-flow-arrows), or one [pinned walkthrough](catalog-motion.md#pinned-walkthrough) | Pinning more than once |
| A list to feel alive | [Colour flood](catalog-motion.md#buttons-links-and-rows-that-flood) or [strike-through](catalog-motion.md#strike-through-list) | Moving the text itself |
| Something to break and repair | [Press to break](catalog.md#press-to-break) and [shards carried home](catalog.md#shards-carried-home) | Making it the only way to anything |
| Text over a moving scene | [Text halo](catalog-motion.md#text-halo-over-a-moving-scene) or [paper sheets](catalog-motion.md#torn-paper-sheets) | Judging contrast by eye |
| Page changes with character | [Page-change wave](catalog-motion.md#page-change-wave) | A preloader on every page |
| One highlight in a nav or toggle | [Sliding marker](catalog-motion.md#sliding-nav-marker) | One highlight per item |
| To prove a product works | [Self-running demos](catalog-motion.md#self-running-demos) or [approval gates](catalog-motion.md#workflow-demo-with-approval-gates) | Screenshots, unlabelled fake data |
| To explain a product in a minute | [Guided tour](catalog-motion.md#guided-tour-run-one-day), with one step the visitor does | A video, or a tour that acts for the visitor |
| A scene that is also a chart | [Row that sorts itself](catalog.md#row-that-sorts-itself-into-the-order-book), with [countable points of light](catalog.md#countable-points-of-light) | Heights or speeds without a printed scale |
| To show real numbers | [Rolling digits](catalog-motion.md#rolling-digits) or [counting slider](catalog-motion.md#counting-slider-and-shrinking-bars) | Invented figures |
| A personality | [Mascot](catalog.md#capybara-mascot), or a [3D companion](catalog.md#carved-companion) | A mascot beside serious copy |
| Visitors to stay and play | [One-button game](catalog.md#beat-the-spread-a-one-button-trading-game) with a [ghost](catalog.md#ghost-opponent) | A game that takes over the keys |
| Visitors to share | [Scorecard](catalog.md#shareable-scorecard), [card from the live scene](catalog.md#share-card-from-the-live-scene) or a [challenge link](catalog.md#same-break-again-saved-cracks-and-a-challenge-link) | Forced sharing |
| Things to discover | [Command menu](catalog.md#command-menu-with-hidden-commands) and [achievements](catalog.md#achievements-and-toast) | Hiding anything important |
| A form that feels good to send | [Lantern](catalog.md#lantern-send-off-contact) or [pennant burst](catalog.md#pennant-burst) | Celebrating before it succeeds |
| Sound | [Synthesised jazz](catalog.md#ambient-jazz-synthesised) or [notes that rise with progress](catalog.md#struck-clay-and-plucked-notes) | Autoplay |
| Covers without images | [Seeded chart art](catalog-motion.md#seeded-chart-art) | Stock photos |
