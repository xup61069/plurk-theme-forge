# Plurk CSS Recipes & Techniques

Battle-tested snippets and approaches for Plurk's server-compiled custom CSS. Everything here is written the way Plurk's compiler expects — check `compiler-probes.md` for the verified at-rule and escape-route behaviour, and `selectors.md` for the live DOM.

> Scope reminder: ordinary selectors are auto-prefixed with `._lc_ `. Standalone `html` becomes `._lch_`, standalone `body` becomes `._lc_`. Popups are following siblings of `._lch_` (`._lch_ ~ .pop-view…`). Real `<html>`, `<body>`, and `#top_bar` need the global escape (recipe 1). Never write `@import` anywhere; `@keyframes` and `@media` are stripped.

---

## 1. Global escape: real `html`, `body`, `#top_bar`, buttons, inputs

Verified live 2026-12-21 (Edge 159) and **used in production by Obsidian Prism v1–v4** (16 escape rules in v2+: `--pr-*` tokens + overflow lock on real `html`/`body` + `#top_bar` layers/icons/logo/search/account).

```css
/* anything between the two bookends stays UN-prefixed */
:is('{'), html, :is([}]) {
  background: #05060a;
}
:is('{'), body, :is([}]) {
  background: #05060a;
  overflow-y: auto;            /* only if you really want page scrolling */
}
:is('{'), #top_bar .bar-color, :is([}]) {
  background: none !important; /* kill the native base-theme texture */
}
```

How the compiler mangles it: raw `:is('{'), body, :is([}])` compiles to

```css
._lc_ :is(' {'), body, :is([}
._lc_ ]) { ... }
```

Chromium normalises the selector to `._lc_ :is(), body, :is()` — the first and last branches match nothing (empty `:is()`), and the middle branch applies to the real element. Any number of global targets (`input, textarea, select, button, .someclass, #top_bar …`) can sit in that middle region.

Variant seen in Tokyono-Sora `top_bar.css` (also verified live): `'{:is('{'), #top_bar, :is(url(})) { … }` compiles to `._lc_ :is(' {'), #top_bar, :is(url(}\n._lc_ )) { … }`, browser normalises to `._lc_ :is(), #top_bar, :is()`.

**Do not use** the older PixelPlurk README forms `:is(url({)), html, :is(url(}))` or `'{:is('{'), html /*}'*/` — on 2026-12-21 Edge 159 the first compiled to a rule the browser dropped and the second compiled to `._lc_ '), ._lch_ {…}` and never matched. See `compiler-probes.md`.

Caveats:

- This is a parser differential (credit: 欸個 / egg820, used by Tokyono-Sora & PixelPlurk). Plurk can change the compiler at any time. Prefer normal scoped selectors; keep global-escape rules in one clearly marked section so they are easy to migrate; test on live after every save.
- Do not mix the bookends inside `:has()`/`:not()` etc. Keep each escape rule as `:is('{'), <plain global selectors>, :is([}]) { … }`.
- Because of the `._lc_ ` prefix inserted before the first branch, the first branch is `._lc_ :is(' {')` — harmless. Don't try to use the first or last branch.
- **Never run naive regex/brace compaction on raw CSS**: the quote+brace strings inside `:is('{')`/`:is([}])` (and inside selectors) get mangled (`:is(' { ')` breaks the escape) and multi-line comments confuse line-based strippers. Hand-edit or use a tokenizer-aware formatter, then re-verify the compiled output.

Use cases: theming `#top_bar` and `.bar-color`, overriding the real `body` background/scroll, global form controls (`input`, `textarea`, `select`, `button`) in modals/portals, styling `.pop-window` content that isn't a sibling of `._lch_` (only if sibling rules can't reach it).

---

## 2. Top bar theming

Live-verified top bar facts: `#top_bar` is 42px, absolute, z-index 2000, flex with three 1/3 columns; `.bar-color` is the native background layer (base-theme image); icons are font glyphs `<i class="bar-icon pif-*">`; account avatar is `#navbar-account img` (20px); search input is `#navbar-search input`.

```css
/* optional: kill native bar texture + paint your own glass bar */
:is('{'), #top_bar .bar-color, :is([}]) { background: none !important; }
:is('{'), #top_bar, :is([}]) {
  color: #e8eaf1;
  background: rgba(10, 12, 18, 0.72);
  backdrop-filter: blur(18px) saturate(160%);
  -webkit-backdrop-filter: blur(18px) saturate(160%);
}
/* icon glyphs inherit color; recolor active tab indicator */
:is('{'), #top_bar .bar-icon, :is([}]) { color: #c9ccd6; }
:is('{'), #top_bar .tab.current .bar-icon, :is([}]) { color: #ffffff; }
:is('{'), #top_bar #top-bar-main .tab.current:after, :is([}]) {
  background: #fff; left: calc(50% - 1.5px); top: 32px; width: 3px; height: 3px; border-radius: 5px;
}
:is('{'), #top_bar #top-bar-main #navbar-search > div input, :is([}]) {
  background: rgba(255, 255, 255, 0.08); color: #fff; border: 0; border-radius: 8px;
}
```

Reference implementation: Tokyono-Sora `top_bar.css` (tokens `--top-bar-text-color`, `--top-bar-bg-color`, `--top-bar-blur-px`, `--top-bar-blur-saturate` defined on `body` then used on `#top_bar`). Obsidian leaves the top bar native on purpose.

---

## 3. Page background, ambient layers, native surfaces

```css
/* real page behind everything (escape); wrap in body */
:is('{'), html, :is([}]) {
  background: #05060a;
}
/* Obsidian-style scoped canvas: ._lch_ is what the compiler calls html */
._lch_ {
  background-color: #05060a;
  background-image: linear-gradient(rgba(8, 9, 11, 0.5), rgba(0, 0, 0, 0.5)), url('https://…');
  background-size: cover; background-position: center; background-attachment: fixed;
}
/* static ambient glows, below content, non-interactive */
._lch_::before {
  content: ""; position: fixed; inset: 0; z-index: 0; pointer-events: none;
  background:
    radial-gradient(60% 55% at 92% 0%, rgba(112, 132, 255, 0.17), transparent 70%),
    radial-gradient(55% 50% at 0% 100%, rgba(98, 74, 224, 0.14), transparent 70%);
}
```

- Do **not** put `transform` on `._lch_` — it turns fixed children (HUD, drawers, composer) into relative-positioned elements.
- To strip a base-theme surface: `body`, `#timeline_holder`, `._lc_`, `.bar-color`, `footer.clearfix, #footer` are the usual culprits (`background: none !important; border: 0 !important;`). `#timeline_holder`, `#timeline_cnt`, `#timeline_bg`, `#bottom_line` and `.div_bottom` labels are the timeline pieces (hiding `.time_start`, keeping `.day_start` works well; see Obsidian).
- Community classic (m66660000): `._lc_, ._lch_, div.bar-color, footer.clearfix, #footer { background: none !important; border: 0 !important; }` + `html { background: #222 url('…') center top repeat !important; background-size: cover !important; }`.

---

## 4. Card variants: anonymous, R18, muted, unread, banner

```css
/* 偷偷說 anonymous — only identifying mark is data-uid="99999" */
.plurk[data-uid="99999"] .plurk_cnt,
.plurk[data-uid="99999"] .manager { background-color: #16221f !important; }

/* R18 — blur external links/images until hover */
.plurk.porn .plurk_cnt .td_cnt .ex_link { filter: blur(4px); transition: filter 0.2s ease; }
.plurk.porn .plurk_cnt .td_cnt .ex_link:hover { filter: none; }

/* muted (community selector; no muted card in the 2026-12-21 sample) */
.plurk.muted .plurk_cnt { opacity: 0.45; }

/* unread responses */
.new .response_count { color: #ffe58a !important; }
.td_response_count span.response_count { /* pill */ }

/* ad / banner card — optional hide */
.plurk.plurk-content-banner { display: none !important; }

/* hide response count when 0 (inline style already does it natively) */
```

- Count badge lives in `td.td_response_count > a > span.response_count`; `.new .response_count` is the unread state. The span carries inline `display:none` when 0.
- Card wrapper `.plurk` has inline `left: <px>` and `top: <one of 8 %>`; id is `p<pid>`, inner `.plurk_cnt` id is `plurk_cnt_<pid>`. Prefix selectors: `div[id^="plurk_cnt_"]` (大河道) still works.
- `.manager` action links: `.mute.pif-volume`, `.replurk.replurk-off`, `.like.like-off`, `.pif-star.mark-off`, `.pif-bone.gift`, `.pif-option.option` (toggle `-on/-off`). Older guides also list `.promote`, `.cancel`, `.delete`, `.edit`.

---

## 5. Collapsed 2-line text clamp (Obsidian bug fix)

Native JS caps `.text_holder` at ~32px; if you raise `line-height` (e.g. 1.55 → 20.15px per line), a 2-line collapsed card gets cut. Allow 2 lines on collapsed cards only:

```css
.timeline-cnt .plurk:not(.display):not(.plurk_box) .text_holder { max-height: 40.5px !important; }
.plurk.display .text_holder { max-height: none !important; }
```

---

## 6. External link pills (fix exploding embeds)

Native `a.ex_link img` can be 48px tall, broken thumbnails 160×64, embeds 48px icons — inside custom padded pills this explodes card height.

```css
.plurk a.ex_link { display: inline-flex; align-items: center; max-width: 100%; border-radius: 8px; padding: 2px 8px; }
.plurk a.ex_link img, .plurk a.meta img { width: 15px; height: 15px; object-fit: cover; }
.plurk a.ex_link.pictureservices { display: inline-flex; height: 20px; padding: 0 6px 0 2px; }
.plurk a.pictureservices img { width: 14px; height: 14px; border-radius: 4px; }
.plurk a.meta.iframeembed.ogvideo img { width: auto; height: 18px; }
```

Live classes: `a.ex_link`, `a.ex_link.meta`, `a.meta.iframeembed.ogvideo` (embeds carry `.meta` in live DOM), `a.ex_link.pictureservices` (image link), `a.hashtag`. Restored Prism (v4 native lanes): picture links are **absolute top-left strip tiles** inside `.text_holder` — holder `--cw` 380px default / 440px for 4+ pics / 470px for 5 pics, `padding-left:var(--pad)` 70/140/210/280/300px reserves the strip; thumbs 64×64px rounded-square (`--pv:54px;--st:60px` for 5+ pics); sibling chain `a.pictureservices~a.pictureservices` sets `left: calc(var(--st,70px) * k)`; closed picture/meta holders `display:flow-root; height:66px; line-height:22px; overflow:hidden` (cards ≤83px, 0 overlaps on native lanes). Meta/embed pills `a.meta` are relative floats: `max-width:min(var(--mw,240px),100%)`, `height/line-height:var(--mv,56px)`, `padding:0 10px 0 calc(var(--mv,56px) + 8px)`, radius 15, glass background `rgba(255,255,255,.065)`, nowrap + ellipsis, absolute thumb; 2 metas → `--mv:44px;--mw:174px`, 3 → `38px/114px`; hover lift −2px. Native anchor `max-width:200px` needs no override at 64px. Avoid multi-branch `:is()/:where()/:has()` (compiler prefixes 2nd+ branches).

---

## 7. Popups outside `#layout_content`: sibling selectors

Popups are following siblings of `#layout_content_html._lch_`: `#noti-list`, `.pop-view`, `.pop-menu`, `.pop-window`. Reach them with `._lch_ ~ …`.

```css
._lch_, ._lch_ ~ .pop-window, ._lch_ ~ .pop-view { --ob-pop: 1; } /* share tokens */

/* hidden base + entry/exit with discrete display */
._lch_ ~ .pop-view#noti-list,
._lch_ ~ .pop-view#emoticon-selector,
._lch_ ~ .pop-view:has(.info_menu),
._lch_ ~ .pop-view.pop-menu {
  opacity: 0;
  pointer-events: none;
  transform: translateY(6px) scale(0.97);
  transition: opacity 0.2s ease, transform 0.3s var(--ob-ease), display 0.2s allow-discrete !important;
}
/* visible when native JS sets inline display: block */
._lch_ ~ .pop-view#noti-list[style*="display: block"] {
  opacity: 1; pointer-events: auto; transform: none;
  @starting-style { opacity: 0; transform: translateY(6px) scale(0.97); }
}
```

- Hovercard start direction can use `[direction=top|bottom|left|right]` with a per-direction custom property (`--ob-pop-from`) read inside the nested `@starting-style`.
- Popup content backgrounds: native popups are light (`#F9F9FD`, `#fff`); override `.pop-view-content`, `.pop-view-arrow`, `.pop-window-view`, `.pop-window-content`, `.cbox-flex` etc.
- Tokyono uses `._lch_ ~ .pop-window .divplurk / .response_box / .pop-window-view` and `._lch_ ~ .pop-view#noti-list li.new-noti`; PixelPlurk uses `._lch_ ~ .pop-window :where(.pop-window-view)` and `._lch_ ~ .pop-view.more-options …`.
- Generic `.pop-window.colorbox` (poll editor, emoticon manager, settings forms) has `.cbox_left/.cbox_right/.cbox_ads` and `.pop-window-overlay`; `.pop-view.pop-tooltip` is the shared tooltip pool. **Iframe pop-windows** add classes `pop-window show shown` and embed `iframe.pop-window-frame` (e.g. `/Premium/gift`), whose interior is another Plurk page without custom CSS — only style the outer `.pop-window` overlay and `.pop-window-view` frame. `.pop-view.more-options` (privacy popup) has a native white `.option-limit` block that must be set `background: transparent !important` before row/text colors show.

---

## 8. Entry animations without `@keyframes` (nested `@starting-style`)

Top-level `@keyframes`, `@media`, `@starting-style` are stripped; **nested** `@starting-style` inside the element's own rule is preserved and works (Chromium/Edge 159).

```css
:root { /* define on ._lch_ in real Plurk CSS */ }
._lch_ { --ob-ease: cubic-bezier(0.16, 1, 0.3, 1); --ob-soft: cubic-bezier(0.22, 1, 0.36, 1); --ob-hover: cubic-bezier(0.2, 0.8, 0.2, 1); }

.plurk { opacity: 1; translate: 0 0; transition: opacity 0.34s var(--ob-ease), translate 0.28s var(--ob-ease); }
.plurk { @starting-style { opacity: 0; translate: 0 10px; } }  /* compiler keeps this */
```

- Use `translate`/`scale` (individual properties) for animation when you also need `transform` for centering (`transform: translate(-50%, 0)` for the composer).
- Stagger cards with `--ob-in` on `nth-child(2..7)` and a `transition-delay` list. If the `transition` shorthand is `!important`, the delay list must also be `!important` and come after it.
- Loop/idle animations are impossible (keyframes stripped). Scroll-driven animations need keyframes/scroll-timeline — not viable on Plurk's locked-scroll layout.
- Test in a foreground tab; background agent tabs can freeze transitions at `currentTime 0`. Finish with `document.getAnimations({subtree:true}).forEach(a => { try { a.finish(); } catch(e){} })`.

---

## 9. Focus mode / browse mode state logic

```css
/* Focus mode ONLY while a card is open with its response box */
._lc_:has(.plurk.display.plurk_box) .dash-group-form { opacity: 0 !important; pointer-events: none !important; }
._lc_:has(.plurk.display.plurk_box) .dash-group-left,
._lc_:has(.plurk.display.plurk_box) .dash-group-right { opacity: 0; pointer-events: none; }

/* hover rules on cards must exclude the opened card */
.plurk:not(.display):not(.plurk_box):hover .plurk_cnt { transform: translateY(-1px) scale(1.008); }
```

- Outside click leaves `.display.link_extend` **without** `.plurk_box` (browse mode) — the composer and drawers must return, and `.browse_button` appears.
- `#form_holder` always has `.plurk_box`; check its inline `display` or use `.plurk.display.plurk_box` instead.
- `._lc_:has(...)` is how the compiler expects `body:has(...)`; writing `body:has(...)` produces `._lc_ body:has(...)` and never matches.

---

## 10. Layout hacks from modern open-source themes

- **大河道 (wide timeline)**: `#timeline_holder` (`.timeline-holder`) height/top, `.timeline_control { bottom: … }`, `#dashboard_holder { top: … }` and `.dash-group-form { position: fixed !important; top/left/width/opacity }` + `:hover, :focus-within { opacity: 1; z-index: 5001 }` (方格子 hackmd).
- **Vertical single-column river from Plurk's 8-lane plane** (PixelPlurk, MIT — commits active through 2026-03): turn `.timeline-cnt .block_cnt` into a grid, force `.timeline-cnt .plurk { top: 0 !important; height: auto; grid-column: 1; grid-row: 1 / 2 }` and map each lane to a row via inline-style attribute selectors: `.plurk[style*="top: 5.5%;"] { grid-row: 1 / 2 }`, `17.125% → 2/3`, `28.75% → 3/4`, `40.375% → 4/5`, `52% → 5/6`, `63.625% → 6/7`, `75.25% → 7/8`, `86.875% → 8/9`. Combined with `#timeline_holder { height: calc(100vh - 42px - 70px) !important; max-height: … }`, `.timeline-cnt .plurk.display { max-height: none }`. Treat as advanced: Plurk's pan/click JS still writes inline `left`, and opening cards must stay usable.
- **Letting the page scroll**: `:is('{'), body, :is([}]) { overflow-y: auto; }` (Tokyono) or brace-smuggled `body { overflow-y: auto }` (Tokyono-Sora main CSS / inject_plurk gist). Use sparingly — the fixed drawers/HUD assume a locked viewport.
- **Pointer lock while a card is open** (Tokyono `custom.css`): `#timeline_holder:has(.link_extend.plurk_box) { pointer-events: none; }` then re-enable links with `#timeline_holder .link_extend.plurk_box .manager, #timeline_holder .link_extend.plurk_box a { pointer-events: auto; }`.
- **Plush toy / creature**: `#dynamic_logo > img#creature` — hide `img#creature` and give `#dynamic_logo` a background/size/position (疾患 gist, vialeila plush-toy generator). Native markup has no `#logo`; `#logo img` in old themes is dead.
- **Filters / updater**: `#filter_tab` (glass panel on `::before`, not on the `ul` itself) + `#updater`; rows flex-centered with `padding: 0 12px; line-height: 25px`; `.unread_generic` 18px inline-flex pill (see Obsidian phase 4 changelog).
- **Hiding native chrome**: `.time_start` (per-card times), `.div_bottom` (all bottom labels), `#bottom_line` (axis line), `footer.clearfix, #footer` (hidden natively on timeline), `#resp_banner_ads` (ad).

---

## 11. Fonts & icons

```css
@font-face {
  font-family: 'nixie';
  src: url('https://fonts.gstatic.com/s/nixieone/v17/lW-8wjkKLXjg5y2o2uUYV-ty.woff2') format('woff2');
  font-display: swap;
}
#karma { font-family: nixie, sans-serif !important; }
```

- `@font-face` is preserved at top level; multiple families are fine (PixelPlurk ships Cubic 11 + PlurkIconFont; Tokyono ships AkiNixieNumber). Verify with `document.fonts.check('32px nixie')`.
- PixelPlurk replaces icon glyphs by mapping a custom `PlurkIconFont` onto `[class^="pif-"]::before, [class*=" pif-"]::before` (their global escape list). If you just want to recolor icons, use `color` on `i.pif-*` / `.bar-icon` instead.
- Icon classes seen live: `pif-home`, `pif-topplurk`, `pif-pin`, `pif-search`, `pif-plurklogo`, `pif-bone`, `pif-notify`, `pif-dropdown`, `pif-emoticon`, `pif-media`, `pif-video`, `pif-anynomous`, `pif-poll`, `pif-privacy`, `pif-replurk`, `pif-like`, `pif-star`, `pif-option`, `pif-arrow-right/left/up/down/top/bottom`, `pif-arrow-points`, `pif-check`, `pif-add-reaction`, plus 30+ `pif-*` icons used across popups. Note the native typo `pif-anynomous` / `cmp_anynomous_off`.

---

## 12. Motion & performance

- Tokens used by Obsidian: `--ob-ease: cubic-bezier(0.16,1,0.3,1)` (easeOutExpo), `--ob-soft: cubic-bezier(0.22,1,0.36,1)` (easeOutQuint), `--ob-hover: cubic-bezier(0.2,0.8,0.2,1)`.
- Animate `transform` / `translate` / `scale` / `opacity` first; colors/box-shadow second; never animate `filter`/`backdrop-filter`, widths or large layout properties.
- Backdrop-filter is expensive when large/live: Tokyono-Sora documents that live blur can stutter without GPU acceleration and offers a static blur generator (`https://chiaki.uk/Tokyono-Sora`). PixelPlurk avoids live blur entirely with pixel-art borders/masks.
- No `@media (prefers-reduced-motion)` is possible (top-level `@media` stripped; nested `@media` untested) — keep motion short and subtle by default.
- RWD without `@media`: use `clamp()`, `min()`, `max()`, `vh/vw`, `flex/grid`, `:has()` (Tokyono-Sora's approach); test 100% and 175% browser zoom and portrait widths.

---

## 13. Compiler-safe authoring checklist

1. No literal `@import` anywhere — including comments (save dialog aborts).
2. No top-level `@keyframes`, `@media`, `@starting-style`; no `@property`, `@scope`, `@container`.
3. `@supports`/`@layer` only if you accept the wrapper being removed and inner `@keyframes` dropped.
4. Nested `@starting-style` and `@font-face` are the two special at-rules that work.
5. Write `._lc_:has(...)` instead of `body:has(...)`.
6. `transition` shorthand with `!important` needs a matching `!important` `transition-delay` list after it.
7. Keep global-escape blocks (recipe 1) grouped and labelled; re-test them after every Plurk update or compiler change.
8. Always save through the real theme editor and inspect the compiled `getCustomCss` output — a rule can look fine injected live and still be mangled server-side.
9. **Keep raw UTF-8 bytes under 65,535** (hard cap on **raw input only**; compiled output may exceed and still serves — restored compiled 64,899). Restored Prism (v4 native timeline + 180px drawers): raw 61,987 (minified; ~3,548 bytes headroom) / compiled 64,899 / 374 rules; v5 (reverted) 65,061 / 68,106 / 390; v4 64,106 / 66,953 / 384; v3 63,199 / 64,187 / 348. Use `scripts/minify_css.py` (string-aware): keeps quoted strings identical (verify), `/*N*/` markers, drops newlines/spaces after `,`/`:`/punct and around `>`/`~`, trailing `;}` semicolons, `0.`/`0px`/repeated hex. Delete redundant rule blocks (v5 dropped old generic `a.ex_link` pill rules + colorbox h1–h3/select/password/extra hover branches). Re-parse with tinycss2 and verify the compiled tail; the save endpoint silently cuts raw past byte 65,535.
10. Avoid 60 KB+ of raw CSS with verbose comments: remember raw byte size includes comments (Chinese chars = 3 bytes) and indentation; compiled size only counts CSS. If you add rules, trim elsewhere or compact formatting/values.
11. Never put commas inside `:has(...)`, **`:is(...)` or `:where(...)`**: the compiler prefixes every branch after the first with `._lc_ ` (e.g. `:has(a.meta, ._lc_ a.iframeembed)`, `:is(.cbox_right, ._lc_ .cbox_plurk_holder)`) — even inside selectors that already start `._lc_` or `._lch_ ~` — so 2nd+ branches silently stop matching. Write full top-level comma-separated selectors (each branch fully written); only the escape bookends `:is('{'), <targets>, :is([}])` are safe top-level lists. Verify 0 multi-branch `:is/:where/:has` in raw/compiled; avoid `:has()` entirely when you can (Prism v2+ uses `-webkit-line-clamp:2` for text-only cards).
12. A "no borders/edges" request means removing every 1px outline cue: gradient borders (two-layer `padding-box/border-box` backgrounds), `box-shadow: inset 0 0 0 1px` rings, `0 0 0 1px` halos, top-bar hairlines, `::before` border masks and native colorbox hairlines (`.response_box`/`.cbox_ads` border-top). Replace with soft dark shadows + tonal glass; keep only subtle list dividers/link underlines. Keep glows faint (v4 user asked for subtle glows only: aura alpha .16/.22, blur 18px, opacity .4/.5; halos/Karma/text-shadows/buttons reduced). A card aura on `.plurk_cnt::after` must be a transparent-centre radial (masked rings read as borders; solid gradients wash the card text).
14. Don't animate rotation (`rotate()`, `rotate:` or alternating ±deg tilts): use translate/scale/opacity only; keep stagger delays on `opacity`/`translate`/`scale` and immediate hover feedback on `transform` (delay 0s). Verify `rotate` count 0.
15. Image colorbox viewer (`a.pictureservices` click) is sibling DOM outside `._lc_`; theme it under `._lch_ ~ .pop-window.colorbox` (bg #0a0d18, `.divplurk` #0e1220, `.response_box` #090c17 border 0, `.mini_form` #0a0d18, `.input_holder` #141a2e, `.empty` #8a92b4, `.cbox_ads{display:none}`, thumbs 56px with current-target opacity 1 vs .5, thin colored scrollbars). Generic `.pop-window.colorbox` input/textarea/button rules cover other colorbox forms.
16. Profile drawer & stats peek (v5 compact 180px): `.dash-group-left { right:0; width:180px; max-height:80px; border-radius:20px 0 0 20px }` shows avatar + name (name ends ~x offset 159), hover `{ width:300px; max-height:85vh; border-radius:18px 0 0 18px; overflow-y:auto }` with `width` in the transition. `.dash-group-right { right:0; width:620px; transform:translate(440px,0) !important }` gives an aligned 180px peek; `.dash-group-right:not(:hover) #karma_holder { translate:20px 0 }` (+ translate transition) puts 97.56 at x 1610..1729; hover `translate(0,0)` expands to 620px and returns Karma to translate 0. Don't retract off-screen (user wants the name visible) and don't use pseudo-element triggers outside `overflow:hidden` boxes.
13. When adding entrance stagger on children (`.pop-menu li a`, noti rows, emoji tiles, more-options rows, manager icons, response rows), remember the shorthand's `!important` and add a matching positional `transition-delay` list also marked `!important`, with per-child `--pr-i` variables; keep hover feedback on a property whose delay is 0s (`transform`) while the entrance uses `opacity`/`translate`/`scale`.

17. Keep the timeline native (v5 timeline REVERTED): attempting a CSS grid/multicol board with huge previews (v5) broke Plurk's `HorizontalTimelineHolderLayout` (absolute `.block_cnt` panned via inline `left`; hidden 2nd `.block_cnt` width-measure helper; absolute `.plurk` inline `left`/`top`) and was reverted after 「時間軸BUG太多 視情況還原」. Native 8 lanes cap cards ~83px → use v4 compact previews: 64px strip thumbs (`--pv/--st/--pad/--cw`) + 56/44/38px meta pills (`--mv/--mw`). If ever touching the board, keep main `.block_cnt` native `position:absolute` + `pointer-events:auto` and scope any selector to `.timeline-cnt > .block_cnt:first-child` so the helper stays `display:none`; never `pointer-events:none` on the main board, never `position:static`.