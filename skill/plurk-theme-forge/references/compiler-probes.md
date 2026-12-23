# Plurk CSS Compiler Notes & Safe Probes

## How to probe an at-rule or selector safely

**Preferred: `scripts/probe.ps1`** — saves a tiny probe, optionally reloads the profile tab + runs an eval, and **always restores the production CSS in `finally`**:

```powershell
& "$sk\probe.ps1" -ThemeTab <themeTab> -ProbeFile <probe.css> -ProfileTab <profileTab> -EvalFile <eval.js> -EvalOut <out.json>
```

It prints the compiled probe output and the restore summary (`SavedLen` should equal the current production compiled length: **64,899** for restored Obsidian Prism; v4 66,953; v5 (reverted) 68,106; v3 64,187; v2 62,992; v1 63,158; the old Obsidian theme 48,052).

Manual steps:

1. Keep the final raw CSS at `F:\temp\plurk-obsidian-prism.css` (current production; previous Obsidian Ultimate Performance stays at `F:\temp\plurk-obsidian-theme.css`; take a backup copy before risky probes).
2. Open `https://www.plurk.com/settings/theme`, set `#custom-css.value` to a **tiny** probe (never the real theme, to keep the disruption window short), click `#save-custom-css`, wait ~2–3 s, then fetch:

   ```js
   const r = await fetch('/Users/getCustomCss?user_id=8081357&_=' + Date.now(), { cache: 'no-store' });
   return await r.text();
   ```

3. If the page shows an alert (`@import` is disabled, etc.), dismiss it via the browse `dialog` tool (`action:"dismiss"`), then fix the probe.
4. Immediately restore the final raw file with `save-theme.ps1` and verify the fetched length (64,899 chars for restored Prism) **and** that the compiled tail (e.g. `._lch_ ~ .pop-window.colorbox .qual_holder` …) is present. Reload the profile tab and confirm `--pr-ease` is back on `html` / `._lch_`.

## Probe template

```css
@font-face { font-family: 'nixie'; src: url('https://fonts.gstatic.com/s/nixieone/v17/lW-8wjkKLXjg5y2o2uUYV-ty.woff2') format('woff2'); font-display: swap; }
@starting-style { .dash-group-left { opacity: 0.5; } }
@supports (display: grid) { .probe { color: red; } }
@layer probe { .probe2 { color: blue; } }
@property --probe-angle { syntax: "<angle>"; inherits: false; initial-value: 0deg; }
@scope (.plurk) to (.manager) { .text_holder { color: pink; } }
.probe3 { color: green; & .child { color: yellow; } }
body:has(.plurk.display) .probe4 { color: orange; }
._lc_:has(.plurk.display.plurk_box) .dash-group-form { opacity: 0 !important; }
._lch_ ~ .pop-view { backdrop-filter: blur(10px); }
```

After saving, look at the fetched output to see which at-rules survived and how selectors were rewritten.
Always re-test live layout after the probe: some at-rules (if stripped) may also drop nested rules.

## Verified results (2026-12-21)

- `@font-face` preserved.
- `@keyframes` silently dropped (including from top level).
- `@media` silently dropped entirely (including inner rules).
- Literal string `@import` anywhere in raw CSS (even comments) makes the save request fail with alert `"@import" is disabled`.
- `html` / `body` mapping only happens for standalone leading selectors (or comma list); `body:has(...)` becomes `._lc_ body:has(...)` and matches nothing.
- Raw selectors starting with `._lc_` or `._lch_` are left untouched; `._lch_ ~ .pop-view.pop-menu` and `._lch_ ~ .pop-view:has(.info_menu)` work and compile verbatim.
- `:has()` preserved; `. _lc_:has(.plurk.display.plurk_box) ...` compiles correctly.
- `._lc_ + comma + .bar-color` compiles to `._lc_, ._lc_ .bar-color` (so `._lc_, .bar-color, #timeline_holder` works: only `._lc_` is direct).
- Comments are stripped from saved CSS. Raw comment mentioning `@import` is still fatal before stripping.
- **`:has(a, b)` with commas is rewritten branch-by-branch**: raw `.text_holder:has(a.pictureservices,a.meta,.iframeembed,.ogvideo)` compiled to `.text_holder:has(a.pictureservices, ._lc_ a.meta, ._lc_ .iframeembed, ._lc_ .ogvideo)` — the extra branches require an ancestor `._lc_` *inside* `:has()` and never match. Only single-selector `:has(.plurk.display.plurk_box)` (or `:has(a.meta)`) stays intact. Split OR conditions into separate top-level selectors.
- `-webkit-line-clamp`, `-webkit-box-orient` etc. are preserved (used on `.text_holder` for 2-line clamp in Prism v2+).
- Plurk accepts raw 61,987 bytes (minified) / compiled 64,899 chars (restored Obsidian Prism; v5 was 65,061 / 68,106; v4 64,106 / 66,953; v3 63,199 / 64,187; v2 62,078 / 62,992; v1 62,202 / 63,158). **Raw input is silently truncated at 65,535 UTF-8 bytes** — see the dedicated section below. Compiled output above 65,535 is still served fully (v4 tail intact), so only raw size is capped.

## Phase 2 animation / at-rule probes (2026-12-21)

Test input and compiled/behaviour summary:

- **Top-level `@starting-style { .x { ... } }`** → dropped entirely.
- **Nested `.x { transition: ...; @starting-style { opacity: 0; } }`** → **preserved verbatim inside the prefixed outer rule**, e.g. `._lc_ .x { ...; @starting-style { opacity: 0; } }`. Chromium 159 supports nested `@starting-style`; it really creates a running CSS transition on first render / after `display: none → block` (verified with `getAnimations()` and mid-transition computed values).
- **Top-level `@supports (...) { .a { ... } @keyframes ... }`** → wrapper removed, inner qualified rule kept (`._lc_ .a`), inner `@keyframes` dropped.
- **Top-level `@layer x { .a { ... } @keyframes ... }`** → wrapper removed, inner qualified rule kept, inner `@keyframes` dropped.
- **Top-level `@property --x { ... }`** → emits corrupted output (`._lc_ } @property --x {...}`); do not use.
- **Top-level `@scope (...) { ... }` / `@container (...) { ... }`** → dropped entirely.
- **Nested `@keyframes`** (directly inside a style rule, or inside nested `@supports`/`@layer`) → kept by some parsers at best, but Chrome drops them: style rule cssText becomes `.x { }`, animations don't run. No pure-CSS keyframe escape found.
- **CSS custom properties** on `._lch_` and `._lch_ ~ .pop-view` compile fine and `var(--ob-*)` works in transitions and in nested `@starting-style`.
- **`transition-delay` vs `!important`** — if the `transition` shorthand is `!important`, a following non-important `transition-delay` is overridden; declare `transition-delay: ... !important` after it. Delay list maps by position to the shorthand's property list (ours: background-color, transform, translate, box-shadow, border-radius, opacity).
- **Individual `translate` / `scale`** properties are preserved; useful to keep `transform: translate(-50%, 0)` for centering while animating `translate` / `scale` separately.
- **`[style*="display: block"]` + nested `@starting-style`** works for JS-shown popups (account `.pop-view.pop-menu`, hovercard `.pop-view:has(.info_menu)`, `.response-display-options-menu`, `#time_show`) when native code sets inline `display: block`. Base rule keeps `opacity: 0; pointer-events: none; transform: ...; transition: ..., display 0.2s allow-discrete;` and the `[style*="display: block"]` rule restores visible styles with a nested starting-style. Exit fade relies on `display 0.2s allow-discrete` in Chromium.

## Global escape probes (2026-12-21) — real `html` / `body` / `#top_bar`

Question: `#top_bar` is a **previous** sibling of `._lch_`, and raw `html`/`body` compile to `._lch_`/`._lc_`. Tokyono-Sora (credit 欸個 / egg820 "black magic") and PixelPlurk use `:is('{') … :is([}])` selector sandwiches to reach out-of-scope elements. We saved probes and inspected both the compiled CSS and the browser's parsed `document.styleSheets` rules. **Obsidian Prism v1 now uses this in production** (17 escape rules: `--pr-*` tokens + real `html`/`body` + `#top_bar` bar-color/hairline/icons/tab indicator/logo/search input/account ring/name/alert).

### Probe 1 — Tokyono-Sora `top_bar.css` variant (works)

Raw:

```css
/* USE_DARK_ICONS */
'{:is('{'), 
#top_bar,
:is(url(})) {
  outline: 4px solid rgb(255, 0, 255) !important;
  background-color: rgb(0, 128, 128) !important;
  --probe-a1: 1;
}
body { --probe-plain-body: 1; }
html { --probe-plain-html: 1; }
```

Compiled (`SavedLen: 261`):

```css
._lc_ :is(' {'), #top_bar, :is(url(}
._lc_ )) {outline: 4px solid rgb(255, 0, 255) !important; background-color: rgb(0, 128, 128) !important; --probe-a1: 1;}
._lc_  {--probe-plain-body: 1;}
._lch_  {--probe-plain-html: 1;}
```

Live after reload: `#top_bar` computed `background-color: rgb(0, 128, 128)`, `outline: 3.657px solid rgb(255, 0, 255)`, `--probe-a1: 1` → **the top bar is reachable**. `--probe-plain-body` landed on `._lc_` only, `--probe-plain-html` on `._lch_` only (plain `body`/`html` mapping confirmed again).

### Probe 2 — PixelPlurk & README variants (which syntax survives?)

Raw lines (separate rules):

```css
:is('{'), html, :is([}]) { --probe-b1: 1; }
:is('{'), body, :is([}]) { --probe-b2: 1; outline: 5px solid rgb(1, 2, 3) !important; }
'{:is('{'), html /*}'*/ { --probe-b3: 1; }
:is(url({)), html, :is(url(})) { --probe-b4: 1; }
'{:is('{'), body, :is(url(})) { --probe-b5: 1; }
:is('{'), #top_bar, :is([}]) { --probe-b6: 1; }
```

Compiled (458 chars):

```css
._lc_ :is(' {'), html, :is([}
._lc_ ]) {--probe-b1: 1;}
._lc_ :is(' {'), body, :is([}
._lc_ ]) {--probe-b2: 1; outline: 5px solid rgb(1, 2, 3) !important;}
._lc_ '), ._lch_  {--probe-b3: 1;}
._lc_ :is(url( {)), html, :is(url(}
._lc_ )) {--probe-b4: 1;}
._lc_ :is(' {'), body, :is(url(}
._lc_ )) {--probe-b5: 1;}
._lc_ :is(' {'), #top_bar, :is([}
._lc_ ]) {--probe-b6: 1;}
```

Browser's `document.styleSheets` (`#theme-custom`, same-origin) `selectorText` and live computed values:

| Probe | Raw syntax | Browser `selectorText` | Live result |
|---|---|---|---|
| b1 | `:is('{'), html, :is([}])` | `._lc_ :is(), html, :is()` | `--probe-b1: 1` on `<html>` ✅ |
| b2 | `:is('{'), body, :is([}])` | `._lc_ :is(), body, :is()` | `--probe-b2: 1` on `<body>` + body outline applied ✅ |
| b3 | `'{:is('{'), html /*}'*/` | *(rule dropped)* | ✗ do not use |
| b4 | `:is(url({)), html, :is(url(}))` | *(rule dropped)* | ✗ do not use |
| b5 | `'{:is('{'), body, :is(url(}))` | `._lc_ :is(), body, :is()` | `--probe-b5: 1` on `<body>` ✅ |
| b6 | `:is('{'), #top_bar, :is([}])` | `._lc_ :is(), #top_bar, :is()` | `--probe-b6: 1` on `#top_bar` ✅ |

Mechanism: the compiler prefixes the prelude with `._lc_ ` and injects another `._lc_ ` before the closing `]`/`)` of the last branch, but leaves everything between the first and last comma-branch untouched. Chromium's forgiving `:is()` parser turns the junk first branch (`:is(' {')`) and last branch (`:is([} ._lc_ ])` / `:is(url(...))`) into empty `:is()` (match nothing), while the middle branch (`html`, `body`, `#top_bar`, any selector list you put there) stays global. Because the browser drops invalid/older forms (b3, b4), use only the two syntaxes that worked: `:is('{'), <targets>, :is([}]) { … }` (PixelPlurk 2026 raw) or `'{:is('{'), <targets>, :is(url(})) { … }` (Tokyono-Sora top_bar.css).

### `USE_DARK_ICONS` probe (official special comment)

- Saved CSS with `/* USE_DARK_ICONS */` as the first line, reloaded the profile.
- Page HTML/JSON still reported `"use_dark_icons": false`; `html`/`body` classes unchanged; `#top_bar .bar-icon` and `#plurk_logo a` stayed `rgb(255,255,255)`; no new dark-icon stylesheet; settings page HTML has no dark-icon field/hits.
- Conclusion (2026-12-21, base theme `metal-theme` + native `dark-theme/timeline.css`): treat `USE_DARK_ICONS` as a legacy official flag with **no observable effect** here. Top-bar icons are now font glyphs (`i.bar-icon.pif-*`) that you can recolor directly via the global escape. Don't spend time debugging this comment; if a light theme needs dark bar icons, just set `color` on `#top_bar` / `.bar-icon`.

### Permalink scope probe

- Navigated to `https://www.plurk.com/p/3jjd7miw4k` with the production CSS live: `body.html5.language-large-font.permaplurk`; `<link rel="stylesheet" id="theme-custom">` had **no `href`**; zero `--ob-*` tokens/rules; no `#plurk-dashboard`; layout children `#timeline_holder > (front-ad-banner, permanent-holder)`, `.clearfix`, `#form_holder`; `#permanent_body` absent.
- Custom theme CSS is only loaded on the profile/timeline page, not on single-plurk permalink pages. (Matches richliu.com 2026-04.)

### Restore confirmation

After every probe during the research pass, the then-production Obsidian raw file (`F:\temp\plurk-obsidian-theme.css`, 51,891 chars) was re-saved: compiled **48,052 chars**, `probeResidue=False`, `filter_tab::before` present, 16 `@starting-style`, 5 `allow-discrete`, 0 parse errors; profile reload showed `._lch_` `rgb(5, 6, 10)` and `--ob-ease`. During the Prism rewrite every save was followed by a compiled-length + tail check. Current production **Prism v4**: raw **65,061 bytes** (minified) → compiled **68,106 chars** (390 rules, 18 `@starting-style`, 2 `allow-discrete` occurrences, 0 tinycss2 errors, 16 escape rules, 0 rotate, 0 multi-branch `:is/:where/:has`, tail present). Prism v3 snapshot: raw 63,199 → compiled 64,187 (348 rules). v2: 62,078 → 62,992 (343 rules). v1: 62,202 → 63,158 (313 rules).

## Raw CSS truncation at 65,535 bytes (2026-12-21, Prism rewrite)

While building Obsidian Prism, a 71,724-char (73,820-byte UTF-8) raw CSS was saved with `Status 200`, but the fetched compiled CSS (59,839 chars) simply **ended mid-theme** — every rule after `#emoticon-selector`'s `.tabs-arrow.disabled:hover` rule was missing, including the whole `.more-options` inner block, `.pop-tooltip` and `.pop-window.colorbox` sections. No alert, no error.

Diagnosis by byte offsets in the raw file:

- Last rule present in compiled output ended at raw UTF-8 **byte 65,518**; the next rule started at byte **65,556**.
- The saved raw text was cut at byte **65,535** (classic 64 KiB − 1 / MySQL `TEXT` limit) — the cut landed inside the following comment/selector, so the compiler saw an incomplete trailing fragment and ignored it, then compiled everything before it.
- Proof it is the *raw input* boundary, not the compiled output: adding ~1.6 KB of rules earlier in the file shifted later rules out of the compiled result while the compiled length stayed ~59.8 KB. After trimming raw bytes to 64,515 (compiled 65,445, still under 65,535) the tail reappeared; after further pruning raw **62,202** → compiled **63,158** with the full `pop-window.colorbox h3` tail present.
- Safest budget: raw UTF-8 bytes ≤ ~65,000. **Only raw input is capped at 65,535** — compiled output may exceed it (v4 compiled 68,106 chars served fully with tail). A 66,422-byte test raw save lost its final meta-float rules (truncated before compiling), confirming the cut is at raw input. Use `scripts/minify_css.py` (string-aware; v3 raw 63,199 → 60,320 before v4 additions) and verify the compiled tail + tinycss2 0 errors + identical quoted strings.

## Background-tab transition throttling (test artefact)

When the agent tab is not the visible/focused tab, CSS transitions may be created but stay at `currentTime = 0` and computed styles show the starting values (cards can read `opacity: 0`). This is a rendering throttle, not a CSS bug. For deterministic screenshots after loading/state changes, run:

```js
const anims = document.getAnimations({ subtree: true });
for (const a of anims) { try { a.finish(); } catch (e) {} }
await new Promise(r => setTimeout(r, 250));
```

or wait for them to complete. To prove the animation itself exists, inspect running transitions (`transitionProperty`, `effect.getTiming().delay`, `playState`) right after reload/state change.

## State probes useful for testing

```js
// open state detection
const d = document.querySelector('.plurk.display');
const open = d && d.classList.contains('plurk_box'); // true only while response box open
```

- Browser-generated card clicks: use `find_any_card_click.js`-style blank point search + real `click` tool at coordinates; `elementFromPoint` must be inside `.plurk_cnt` but not inside `a`, `img`, `.response_count`, `.manager`, `plurk-reactions`.
- Reset: re-run navigate to profile URL. Synthetic `.click()` on a card can skip Plurk's pan/clamp logic; never trust it for positioning tests.
- Background tabs can throttle transitions: computed `opacity` may read mid-transition while backgrounded; rely on final screenshots after paint.

## v4 probes (2026-12-21): `:is()`/`:where()` branches also prefixed, raw cap re-test, minifier

- **Multi-branch `:is()`/`:where()`/`:has()` breakage (new):** raw probe rules compiled as:
  - `._lch_ ~ .pop-window.colorbox :is(.cbox_right,.cbox_plurk_holder)` → `:is(.cbox_right, ._lc_ .cbox_plurk_holder)` (2nd branch requires an ancestor `._lc_` inside the popup → never matches)
  - `._lch_ ~ .pop-window.colorbox :is(.cbox_right, .cbox_plurk_holder, .cbox_left)` → branches 2–3 prefixed with `._lc_ `
  - `._lch_ ~ .pop-window.colorbox :where(.cbox_right,.cbox_left)` → `:where(.cbox_right, ._lc_ .cbox_left)`
  - `._lc_ .text_holder:has(:is(a.pictureservices,a.meta,a.iframeembed,a.ogvideo))` → `:has(:is(a.pictureservices, ._lc_ a.meta, ._lc_ a.iframeembed, ._lc_ a.ogvideo))` (nested list still prefixed!)
  - `._lc_ .text_holder:is(:has(a.pictureservices),:has(a.meta))` → `:is(:has(a.pictureservices), ._lc_ :has(a.meta))`
  - top-level comma lists compile correctly: `#noti-list .a, #noti-list .b` → `._lc_ #noti-list .a, ._lc_ #noti-list .b`; parenthesized sibling chains inside a single `:has(a.meta~a.meta)` stay intact (`:has(a.meta ~ a.meta)`).
  - Rule: **never put commas inside `:is()`, `:where()` or `:has()`** except the top-level escape bookends; verify compiled has 0 multi-branch occurrences.
- **Raw truncation re-test:** raw 66,422 bytes saved with HTTP 200 but its final rules (`a.meta` float styling) were cut before compiling → always keep raw ≤ 65,000 (raw-only cap). Compiled 68,106 (>65,535) served fully with tail; earlier cautious note about a compiled 65,535 cap did not reproduce (compiled 65,635 and 68,106 both served intact).
- **Minifier (`scripts/minify_css.py`):** tokenizer-aware (quotes/escapes/comments); keeps only section markers (rewritten `/*N*/`), collapses whitespace, drops spaces after `,`/`:`/around `{};,`, drops trailing `;}` and `0.`→`.`, `0px`→`0`, shortens repeated-pair hex. Verified on v3 raw: 63,199 → 60,320 bytes, tinycss2 0 parse errors, all 50 quoted strings identical (incl. `:is('{')`), compiled 63,137 (vs 64,187 expanded — whitespace removal also reduces compiled size).
- **Final v4 save:** raw 65,061 / compiled 68,106 / 390 rules / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / 0 multi-branch :is / tail present. Live-verified states: home 15 cards 34–83px 0 overlaps; picture strip 64px (synthetic 4/5-pic clones single row), meta pills 156–240px; drawer states: profile collapsed [1451,55,300×80] (header name visible, translate none) → hover [1451,55,300×386] maxH 760.8 → leave 80; stats collapsed [1451,150,620×62] transform matrix(1,0,0,1,320,0) + Karma [1610,164,119×37] (22px right margin) → hover [1131,150,620×197] matrix(1,0,0,1,0,0) Karma [1139,162,130×40]; open picture card header 468px + `#form_holder` x=340 y=399 w=468 + HUD block + composer/drawers opacity 1; outside click clears `.plurk_box`; colorbox opens on real click (0 white-ish, dark bgs, borders 0, `.cbox_ads` none, thumbs 56px current 1/other .5) and closes on real `.cbox_close` click.

## v5 probes / findings (2026-12-21): masonry previews, native caps, float containment, raw budget

- **Native CSS caps discovered:** collapsed `a.ex_link.pictureservices` anchors compute `max-width: 200px` from Plurk base CSS — a 100%-width tile was silently capped to 200px until `max-width:none !important`; native `.text_holder` width is 180px; native `.manager` (inside opened `td_cnt`) is `float:right` so block-ified `td.td_cnt` must be `display:flow-root` (plain block let icons hang 16px below the card, overlapped by `#form_holder`).
- **`-webkit-box` + padding-top + absolute children:** synthetic test confirmed `display:-webkit-box; -webkit-box-orient:vertical; -webkit-line-clamp:2; padding-top:176px; overflow:hidden` + absolute child at (0,0,298×122) gives box height 168px (2 text lines below strip), absolute child untouched; Chromium computed `display` reports `flow-root` for `-webkit-box` yet clamp works.
- **8-column CSS grid board:** main board is `.timeline-cnt > .block_cnt:first-child { display:grid; grid-template-columns:repeat(auto-fill,minmax(330px,1fr)); gap:12px; align-content:start; align-items:start; justify-items:stretch; padding:46px 18px 24px 26px; box-sizing:border-box; pointer-events:auto !important }` + `.plurk { position:relative; left/top:auto; display:block; width:100%; margin:0; white-space:normal; z-index:1 }` — natural heights, row-major, aligned row tops; no columns/break-inside (user rejected the multicol/masonry board: 「不要瀑布」). Keep native `position:absolute` on the main board (NO `position:static` — native `scrollToPosition` pans via inline `left`) and scope the rule to `:first-child` (Plurk's hidden width-measure helper `.block_cnt` is the 2nd child of `.timeline-cnt`; an unscoped rule overrides its `display:none` into a visible empty overlay that swallows wheel/drag/click). Native `EventsManager.mouse.onDrag/onWheel` bind to the main `.block_cnt`; blank points hit it once the helper is hidden. Real click opens `.plurk_box` and `#form_holder` aligns below. Plurk JS may set negative `margin-top` on low cards when opening.
- **Raw budget:** v4 64,106 → v5 initial 66,763 (over 65,535) → removed old generic `.text_holder a.ex_link` rules (~800 B) + colorbox generic `h1–h3` / select / password / extra button-hover branches (~474 B) + minifier strips spaces around `>`/`~` outside strings (~80 B) → **65,061 bytes** (only ~474 B headroom), compiled **68,106 chars**, **390 rules**, 0 errors, 18 starting-style, 2 allow-discrete, 16 escapes, 0 rotate, tail present. Remove a rule before adding anything new.
- **Live verified (v5 final):** 16 cards, 8 columns at inline width 3080px, cards 349px wide, column-flow y 88..~600, max bottom 750, cards x 46..1919; 1-pic R18 card 320×168 blurred banner + 2-line text; 3-pic card 3×~103×120; meta cards 320×63 with 50×50 thumb; drawers collapsed profile [1571,55,180×80] / stats [1571,150,620×62] tf 440 / Karma [1610,164,119×37] → hover profile [1451,55,300×386] / hover stats [1131,150,620×197] tf identity / Karma [1139,162,130×40] → leave restores both; open card + outside close + colorbox real open/close (dark bgs, border 0, ads none, thumbs 56px).

### v5 final tweak — multicol masonry replaced by 8-column grid (「不要瀑布」)

User rejected the masonry/multicol board. `.block_cnt` was swapped from `columns:8; column-fill:auto; height:750px` (+ `.plurk` `margin-bottom:12px; break-inside:avoid`) to `.timeline-cnt > .block_cnt:first-child { display:grid; grid-template-columns:repeat(auto-fill,minmax(330px,1fr)); gap:12px; align-content:start; align-items:start; justify-items:stretch; padding:46px 18px 24px 26px; box-sizing:border-box; pointer-events:auto }` (native `position:absolute` kept) + `.plurk` `position:relative; left/top:auto; display:block; width:100%; max-width:100%; min-width:0; height:auto; margin:0; white-space:normal; z-index:1`. Previews, meta cards, flow-root card internals, 180px drawers, glows, colorbox unchanged. Final save: raw **65,061 bytes** → compiled **68,106 chars** / 390 rules / 0 tinycss2 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / 0 multi-branch :is / tail present. Computed grid: `display:grid`, 8 columns at inline width 3080px, cards ~349px, row tops aligned.

### v5.1 tweaks — blank-area panning restored, taller previews

- **Blank-area pan/scroll (users:「空白處會滾不動」 / 「滾不動」):** root causes: Plurk's `HorizontalTimelineHolderLayout` appends a hidden width-measure `<div class="block_cnt" style="display:none">` (`testWidthBlockCnt`, 2nd child of `.timeline-cnt`) and binds `EventsManager.mouse.onDrag/onWheel` to the main `.block_cnt`. Our unscoped `.timeline-cnt .block_cnt { display:grid }` rule also matched that helper, overriding its hide into an empty visible absolute grid overlay above the cards that swallowed wheel/drag/click; `pointer-events:none` on the main board made blank points miss the main `.block_cnt`; interim `position:static` made the main board ignore inline `left` set by JS. Final fix: `.timeline-cnt > .block_cnt:first-child { display:grid; ...; pointer-events:auto !important }` + native `position:absolute`; `.plurk` items no pointer-events override. Verified live: helper computed `display:none` (rect 0×0); main grid/absolute/auto; blank point (300,730) → `DIV.block_cnt`, card point → card cells (`TD.td_cnt`); blank synthetic wheel Δx180 moved inline left 0→-400px, card wheel Δy-150 returned to 0; real `browse.scroll` over board moved left to -307px; real card click opened `.plurk_box` + `#form_holder` [402,222,324×349] under card [402,88,324×137] with HUD block; blank click cleared focus.
- **Taller previews (user:「預覽圖要高」):** count vars raised: 1 → `--th:168px;--mh:176px` (320×168 banner), 2 → 142/150, 3 → 120/128, 4 → 96/104, 5 → 82/90; base tile fallback 168px. Measured live: 1-pic tiles up to 320×168 (292×168 at 321px card); 1-pic cards up to ~261px; 2 rows worst 88+256+12+256=612 fits 750.
- Final save (v5.2): raw **65,061 bytes** → compiled **68,106 chars** / 390 rules / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / tail present.

### v6 restoration — native timeline restored (「時間軸BUG太多 視情況還原」)

v5 grid/masonry + huge previews + panning fixes abandoned. Production rebuilt from stable v4 raw (`v4-min.css`) with only the v5 compact 180px drawer rules ported (profile 180/300 + width transition; stats translate 440 + collapsed Karma 20). Timeline board untouched: `.block_cnt` native absolute/block + hidden 2nd helper display none; `.plurk` native absolute inline `left`/`top`; native drag/wheel pans inline `left`; v4 previews 64px strip tiles + 56/44/38px meta pills. Final: raw **61,987 bytes** → compiled **64,899 chars** / **374 rules** / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / 0 multi-branch :is / tail present. Verified at 1751×895: 14 cards heights 17–83px, 0 overlaps; synthetic wheel 0→-400→-800px; real card click opens `.plurk_box` + `#form_holder` [158,400,468×119] under card [158,255,468×146]; dark colorbox opens/closes; drawers collapsed/hover verified. (All v5 probe findings below remain valid as compiler/native-DOM history; the v5 grid timeline itself is abandoned.)

### v7 preview scoping fix (「排版問題一堆」, 2026-12-21)

Closed-card v4 preview rules were leaking into open/display cards and `#form_holder` response `.plurk.response` items (absolute picture anchors and float/absolute meta pills overlapping names/text). Scoped all strip/pill geometry (holder flow-root/width/--cw/padding --pad, height 66px, picture anchors absolute + sibling left calc, meta float pills + absolute thumbs) to `.block_cnt > .plurk:not(.display)`; added safe base rules for all `.text_holder`s: pictures inline-block 56×56 rounded 13 (`margin:2px 5px 2px 0`), meta inline-flex 40px thumb wrapping (`margin:3px 6px 3px 0; padding:3px 10px 3px 3px; height:auto; line-height:1.35`). Verified live 1751×895: closed 16 cards heights max 83px, 0 overlaps, sample pic 64×64 absolute, meta 240×56 relative; open 6-pic card content holder [630,346.1,255.8×120] display block padding-left 0 with 6 pics wrapped 2 rows × 56px (x 630/694.6/759.2, y 348.1/408.1); response item metas single-column 46px pills with 52px step inside response box, no overlap. Final save: raw **61,987 bytes** (26 lines, 13 markers) → compiled **64,899 chars** / **374 rules** / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / 0 multi-branch :is / tail present; ~3,548 bytes raw headroom.

### v9 hover-stability / native-flow previews (「他會一直跳」, 2026-12-21)

Plurk toggles `.plurk.display.link_extend` on hover. Previous preview style changes between closed and display states (absolute strip ↔ flow) plus display width shrinking caused hover oscillation and visual jumping. Removed all custom preview positioning/strip/float/var rules; previews are native inline flow styled for dark theme (pictures inline-block 56px rounded-8; meta block pills with float-left 48px thumb rounded-7; plain ex_link color-only). Closed preview/meta holders use native sizing `display:block;width:180px;max-height:62px;overflow:hidden;padding-right:4px;line-height:1.34;-webkit-line-clamp:unset`; display `.plurk.display:not(.plurk_box)` keeps 430px Tokyono-style block card (text_holder 403px). Verified closed 16 cards max 79px 0 overlaps; widest closed card 385px hovered at far-right edge → `.display` 430×408.2 held stable across 8 samples / 2.45s (no toggle/oscillation); real open `.plurk_box` clean (cnt 460.3×163.2, form below, th 305.5×82.8). Final raw **61,987 bytes** → compiled **64,899 chars** / **374 rules** / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / tail present; both raw and compiled now under 65,535.

### v10 three-stage consistency (idle / hover / open, 「三個階段…要有一致性」)

Plurk adds `.display.link_extend` on hover; native `.display` changes width to 380px, un-clamps text_holder, and reveals reactions+manager (63px), while our v8 rules stacked hovered cards into 430px blocks and open `.plurk_box` reverted to 503px tables → idle/hover/open jumped. v10 unifies geometry: fixed `.block_cnt > .plurk { width:430px!important }`, 100% `> table`, `.plurk_cnt` (border-box, min-width 0), `.text_holder`; identical 2-line 62px clamp + inline flow for `.plurk:not(.plurk_box)` in both idle and hover; preview/meta holders width 100% max-height 62px overflow hidden block; reactions/manager hidden for non-plurk_box; hover effects apply via `.plurk:not(.plurk_box):hover` with card transform removed. Open `.plurk_box` keeps same 430/387.3/300.4 widths and columns, only un-clamps text height and reveals controls/form below. Verified: 16 closed cards `.plurk` 430px, max height 79px, 0 overlaps; real hover on dormcat card rect identical to idle ([529,606.4,430×79], cnt [549,606.4,387.3×79], th [619.9,613.4,300.4×62]), 7 samples × 300ms zero drift; real open `.plurk_box` [529,123.7,430×418.8], cnt [549,120.7,387.3×418.8], th [619.9,127.7,300.4×338.4], `#form_holder` [549,539.5,387.3×286.6] at cnt bottom. Final raw **61,987 bytes** → compiled **64,899 chars** / **374 rules** / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / tail present; raw headroom ~3,548 bytes.

### v11 hover expansion with unified geometry (「移上去要會展開」)

Idle clamp + reactions/manager hiding scoped to `:not(.display):not(.plurk_box)`; hover `.display:not(.plurk_box)` un-clamps via native display rules (full text height) at the same fixed 430px card / 387.3px cnt / 300.4px text column with same inline preview flow; reactions/manager visible in hover and open; open `.plurk_box` equals the hover-expanded card + form below. Verified: idle [969,257.6,430×79] cnt 387.3×79 th 300.4×62 → hover [969,257.6,430×418.8] cnt 387.3×418.8 th 300.4×338.4 (7 samples×300ms identical); open [969,123,430×418.8] cnt 387.3×418.8 th 300.4×338.4, `#form_holder` [989,539.5,387.3×286.6]; 14 closed cards max 79px 0 overlaps. Final raw **61,987 bytes** → compiled **64,899 chars** / **374 rules** / 0 errors / 18 starting-style / 2 allow-discrete / 16 escapes / 0 rotate / tail present; raw headroom ~3,548 bytes.
