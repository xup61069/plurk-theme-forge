# Obsidian Theme Verification Checklist

> Written during Obsidian v1, updated for the current production theme **Obsidian Prism restored native timeline** (`F:\temp\plurk-obsidian-prism.css`; borderless, subtle glows, native v4 8-lane timeline + compact media-first previews (64px strip thumbs + meta pills), compact 180px right-anchored profile/stats drawers, dark image colorbox viewer, no rotation, viewport 1751×895; v5 grid/huge-preview timeline reverted). Obsidian v1 raw is preserved at `F:\temp\plurk-obsidian-theme.css`.

Test at the real Edge zoom (layout viewport ≈ 1751 × 895 CSS px with Prism's scrollbar lock; 1742 × 896 before it). Reload the profile tab before each scenario; forced-state test CSS is acceptable for visual verification, real clicks are required for Plurk interaction logic.

## A. Initial load / timeline

- [ ] `document.documentElement.scrollHeight === innerHeight` (no page vertical scrollbar), cards not clipped by bottom composer.
- [ ] `document.fonts.check('32px nixie') === true`; Karma shows the thin Nixie One numerals.
- [ ] Background image + 0.5 black gradient visible, `#timeline_holder` has no native background/line.
- [ ] Only date markers (`.day_start`: `今天` / `12 月 22 日`) show at top-left; `.time_start` hidden (no overlapping `08:01/08:00/今天` stack).
- [ ] Timeline board (restored native v4, no layout override): main `.timeline-cnt > .block_cnt` computed `display:block; position:absolute; pointer-events:auto` (inline width ~3300px, inline `left` starts `0px`), hidden 2nd helper `.block_cnt` `display:none` (0×0); `.plurk` cards `position:absolute` with native inline `left`/`top` (8 track percent tops). No theme grid/columns/flow rules on `.block_cnt` or `.plurk`.
- [ ] Timeline geometry & pan check at 1751×895: all non-banner cards 34–83px tall, **0 overlaps**, max bottom ≤750; native helper `.block_cnt` display none; blank/card wheel or drag changes main `.block_cnt` inline `left` (0→-400→-800px) and pans visually; real card click opens `.plurk_box` with `#form_holder` directly below and card width matching; outside blank click clears focus/HUD.
- [ ] Three-stage consistency (idle/hover/open): all timeline cards `.timeline-cnt .block_cnt > .plurk` width 430px; idle clamps text/preview holders to max-height 62px (2 lines / block clip), hides reactions+manager (`:not(.display):not(.plurk_box)`); hover `.display:not(.plurk_box)` expands vertically only (same 430 card / 387.3 cnt / 300.4 text column, full text height max-height none, reactions/manager visible), stable when sampled; open `.plurk_box` is the same expanded card + `#form_holder` directly below at 387.3px width. Previews use native inline flow everywhere (pictures inline-block ~56px rounded 8; meta block pills with float-left 48px thumb rounded 7), no absolute strips/floats/vars.
- [ ] Opened/display/responses layout: open card `.text_holder:has(a.pictureservices)` computes `display:block; width:auto; height:auto; padding-left:0; overflow:visible` with pictures `position:relative; display:inline-block` (56×56, wrapping rows, zero overlap with name/text); response items in `#form_holder` have `a.meta { display:inline-flex; height:auto; float:none }` with 40px static thumbs, wrapping cleanly in the response box (normal scroll), no absolute images/pills over names or text.
- [ ] Borderless look: no 1px outline cues anywhere — no gradient borders on drawers/composer/popups/HUD/browse buttons, no card `::before` ring, no top-bar `::after` hairline, no inset `0 0 0 1px` rings on chips/inputs/checkbox/tooltip/avatar, no colorbox white hairlines; separation via tonal glass + soft shadows + **subtle** glows (v4: all glows faint — aura alpha .16/.22 @ opacity .4/.5, Karma/avatar/top-bar/button halos reduced), subtle dividers/underlines allowed.
- [ ] Count badge dark grey (`.new` badge brighter); no bright native red.
- [ ] Profile drawer: avatar 56px circle, name cream serif, handle grey, no trailing `29 歲,`, arrow ellipsis for long names.
- [ ] Stats peek: only right part visible, Nixie number fully visible, no clipping.

## B. Hover / focus states

- [ ] Profile drawer collapsed: compact **180×80 header flush right:0** (rect 1571..1751 × y55..135, radius 20px 0 0 20px, translate none, max-height 80) showing avatar + “Kadid” + @xup61069 (name ends ≈1730). Hover at (1650,95): width 300 → rect [1451,55,300×386] (max-height 85vh = 760.8px, radius 18px 0 0 18px, overflow-y auto) revealing about/reel/bio/meta/location/relationship; leaving restores 180×80. Expanded content readable, `Kadid Reel 2022` chip 160×44, `已婚` under label.
- [ ] Stats drawer 97.56 peek: flush right:0, collapsed rect [1571,150,620×62] (visible peek 1571..1751 = 180px aligned with the profile header), `transform: matrix(1,0,0,1,440,0)`, radius 20px 0 0 20px; `#karma` [1610,164,119×37] fully visible (right edge 1729 ≈ name edge 1730, 22px margin — no clipped 6). Hover from neutral at (1650,185): rect [1131,150,620×197], transform identity, max-height 85vh, radius 18px 0 0 18px, Karma [1139,162,130×40] at left, stats rows/friends/fans reveal; leaving restores collapse.
- [ ] Stats drawer slides fully in, Karma + stats table + friends/fans columns readable, white compact section headings, 20px rounded-square avatars, hover feedback; no internal scrollbar.
- [ ] Filter menu expands upward with glass panel, 7 items, first items visible, no text clipped; hovered/selected pills distinct.
- [ ] Account menu `.pop-menu`: dark glass panel, arrow matches, language `<select>` dark, icons readable, separators subtle.
- [ ] User hovercard `.pop-view:has(.info_menu)`: dark glass panel, arrow matches, follow/notify dark pills, menu hover subtle, report/block icons muted.
- [ ] New message / `檢視未讀回應` pills legible, `.unread_generic` soft dark grey.

## C. Main composer

- [ ] Empty: no bright scrollbar thumb at right edge; textarea `clientHeight === scrollHeight === 37`, padding `0 4px`.
- [ ] Single line typed: pill stays 74.8px tall, text vertically centered, no scrollbar, counter hidden.
- [ ] Multi-line typed: textarea grows in 37px steps, outer pill grows upward, stays above viewport bottom.
- [ ] Icons grayscale → native color on hover with bounce (translateY/scale, no tilt/rotation; no filter on container breaking colors); qualifier pill scales 1.08 on hover; gradient Plurk button slides its 220%-wide gradient + sheen sweep + lifts on hover with dark text; typing/focus gives input pill a soft violet glow (no ring).
- [ ] Clearing input returns to 74.8px height and hides scrollbar again.

## D. Card open / replies / close

- [ ] Open with 0 replies: compact response panel (`min-height:0`), muted empty message, reply mini form, `時間` text, manager icons readable, HUD `#time_show` fixed bottom-right; **composer and both drawers stay visible**; open animation plays (card lift −3px + subtle aura opacity .5, response panel unfolds `scale .94→1` + slide, rows cascade, mini form drops, manager icons/reaction adder spring in — no rotation). Layout: card + manager icons contained (td.td_cnt flow-root), `#form_holder` aligned exactly at card left/below (e.g., card [1189,85,349×298] → form [1189,383,349×82]), preview strip remains at top-left of the opened header with full text below.
- [ ] Open with 1–8 replies: response box scrolls inside if needed, reply list readable, likes / replurks / reactions chips dark (`#161b2e`), not cyan/orange/red; rows stagger in.
- [ ] Open card near right edge or bottom: real click lets Plurk pan/clamp it into view; card + reply form fully visible; composer/drawers/HUD remain visible (only native `#form_holder` shows).
- [ ] Hover response: response-manager bar dark glass, readable; row hover slides 3px right (`translateX(3px)`) subtly.
- [ ] Hover `.response-status`: "回應顯示方式" pill becomes visible and is dark/readable (not white-on-near-white).
- [ ] Reply input: unmodified mini form (tiny, caret visible, icons grayscale, no missing Plurk button).
- [ ] Outside click: `.display.link_extend` without `.plurk_box`; `#form_holder` hidden, HUD hidden, leftover expanded card returns to base bg (`#0e1220`), full 14px radius, `transform:none`; composer/drawers already visible throughout.
- [ ] Clicking inside the leftover card re-opens its response box (open animation replays).
- [ ] Image colorbox (click a picture link): popup `.pop-window.colorbox.show.shown` opens; right panel 380px, `.cbox_right` rgb(10,13,24), `.divplurk` rgb(14,18,32), `.response_box` rgb(9,12,23) border 0, `.mini_form` rgb(10,13,24), `.input_holder` rgb(20,26,46), `.cbox_ads` display none; no white-ish elements; picture thumbs 56px radius 14 (current target opacity 1, others .5); names light bold, qualifier violet tint, `.response-display-options` glass pill, `.empty` #8a92b4; thin colored scrollbars; close X real-click closes popup.

## E. Phase 3 surfaces (popups + atmosphere)

- [ ] Ambient overlay `._lch_::before` visible (soft indigo/violet glows top-right & bottom-left, centre vignette), does not block clicks (`pointer-events:none`), does not sit above cards/drawers.
- [ ] Notification center (`#bar-notify` click): dark glass panel, arrow matches, "通知" header + muted-teal toggle, rows dark with subtle dividers + staggered entrance, hover highlight, bold white names, muted timestamps; click outside fades/closes. Top bar fully themed via global escape (glass `.bar-color` no hairline, gradient logo, active-tab gradient underline, hover pills, glowing icons (faint), glass search input, avatar soft halo + name).
- [ ] Emoji picker (click compose smiley): dark glass panel, white header title "常用表情", dark gear button, emoji tiles on transparent grid with hover scale, footer `#emoticon-tabs` dark with current tab highlighted, arrow matches, panel enters from lower-right (above composer).
- [ ] Composer qualifier/lock dropdown + pinned shortcuts/other `.pop-menu` remain dark generic (no white flash).
- [ ] After F5 in the foreground: page eventually shows ambient overlay + staggered card entrance; live sheet may catch native Plurk FOUC before custom CSS loads (outside CSS control). OpenCode Browse toolbar disappears once agent tabs are closed and tab refreshed.
- [ ] Agent tabs closed; Edge original tab refreshed via `edge-ui.ps1 -SendF5` and final full-screen shot checked.

## F. Performance / sanity

- [ ] No horizontal page scroll; `innerWidth` unchanged; no console-affecting broken CSS rules in fetched `theme-custom` (parse with tinycss2: 0 errors).
- [ ] No animation of `backdrop-filter`, large `filter`, or layout properties on many elements; prefer `transform`/`opacity`.
- [ ] All new features survive the compiler: `._lc_:has(...)`, `._lch_ ~ ...`, `:not()`, etc. still present in fetched compiled CSS.
- [ ] Final raw CSS saved back to `F:\temp\plurk-obsidian-prism.css` (current production; Obsidian v1 raw stays at `F:\temp\plurk-obsidian-theme.css`); server fetched length matches the final save (restored Prism: compiled 64,899 chars, raw 61,987 bytes minified, 374 rules, 18 starting-style, 2 allow-discrete, 0 errors, 0 rotate, tail `.qual_holder, .qual_holder *` present).
- [ ] Zero `rotate` occurrences in raw + compiled CSS; zero multi-branch `:is()/:where()/:has()` (the compiler prefixes 2nd+ branches); raw is minified via `scripts/minify_css.py` with quoted strings preserved (all 50 identical) and tinycss2 0 errors; raw ≤ 65,535 (compiled may exceed, only raw is capped).
- [ ] Agent tabs closed; user's Plurk tab refreshed (only after confirming the active Edge tab is Plurk) and screenshot confirms modal gone + new theme visible — or, if the active tab is something else, the user is told to press F5 on the Plurk tab.

## G. General theme shipping checklist (any Plurk theme)

- [ ] Raw CSS kept locally; saved through the real `#save-custom-css` button and compiled output fetched (`getCustomCss`) — never shipped from a live-injected/DevTools-only test.
- [ ] tinycss2 parse of compiled CSS: 0 errors; every intended new selector found in compiled text; no `._lc_ body:has(` or malformed prefixes; **no comma inside `:has()`, `:is()`, or `:where()` in raw CSS** (compiler prefixes 2nd+ branches → silently disables them) — write plain top-level comma selector lists.
- [ ] Raw file UTF-8 bytes ≤ ~65,000 (hard silent cap **65,535**; only raw input is capped — compiled output may exceed and still serve) and the **compiled tail** (last rule) is present after save. Use `scripts/minify_css.py` to reclaim raw bytes (v3→v4: ~2.9 KB saved before additions) — never naive regex over `:is('{')`.
- [ ] Escape rules use working syntax `:is('{'), <targets>, :is([}])` or `'{:is('{'), <targets>, :is(url(}))`, survive compiled output, and raw edits didn't mangle `:is('{')` (e.g. `:is(' { ')`); old `url({})` / `/*}'*/` forms avoided.
- [ ] No `@import` (even in comments); no top-level `@keyframes`/`@media`/`@starting-style`; no `@property`/`@scope`/`@container`; nested `@starting-style` only where wanted.
- [ ] Scope model respected: ordinary rules assume `._lc_` prefix; popups use `._lch_ ~ …`; global escape blocks (`:is('{'), <targets>, :is([}])`) are grouped, minimal, use the 2026-working syntax, and were verified live (old `url({})` / `/*}'*/` forms avoided).
- [ ] Every selector used exists in the live DOM today (checked with an eval presence query) or is explicitly documented as community/state-dependent; dead legacy selectors (`#top_login`, `#logo`, `.permaplurk #permanent_body`, `.load-hoder`) removed.
- [ ] `html`/`body` mapping understood: real page background/scroll uses global escape; `._lch_` has no `transform` (fixed layers stay viewport-fixed).
- [ ] `@font-face` fonts load (`document.fonts.check(...)`), woff2 has `font-display: swap`, external URLs are direct and CORS-friendly.
- [ ] State logic: open state keyed on `.plurk.display.plurk_box`; browse mode `.display.link_extend` leaves leftover card rounded/normal; `.plurk_box` on `#form_holder` not treated as open; Prism v2+ keeps composer + drawers visible when a card opens (only HUD appears), while Obsidian v1 hid them; opened card usable with 0 / 1 / many responses.
- [ ] Popups: hidden+visible states work with inline `display:block` (`[style*="display: block"]`), entry animation plays, exit closes, no white flash, arrows match; `#noti-list`, `#emoticon-selector`, `.pop-menu`, hovercard, `.more-options` (incl. `.option-limit` not white), `.pop-tooltip`, `.pop-window.colorbox` checked. Iframe `.pop-window.show` modals (e.g. gift) can only have outer overlay/frame styled — interior stays native by design.
- [ ] Perf/motion: transform/opacity based; no animated backdrop-filter/filter; blur is static or precomputed (Tokyono static blur generator) on low-GPU machines; background-tab throttle not mistaken for a bug (use `finish-animations.js`).
- [ ] Layout robustness: 100% and 175% zoom, narrow/portrait widths if RWD claimed, long names/bio, image+embed cards, 8-lane timeline pan, cards near screen edges, no horizontal page scroll.
- [ ] Expectations documented for the user: 8-column CSS grid board (row-major, aligned rows, no waterfall; panning reveals columns 5–8; rows grow with card count); huge previews (1-pic full-width ~320×168 banner, 2–5 tile rows, 63px meta link cards with 50px thumbs); compact 180px drawers (name + 97.56 visible collapsed, hover 300px / 620px); no rotation; subtle glows; native FOUC; iframe pop-window interiors unthemeable; `/p/…` permalinks never get custom CSS.
- [ ] Production restored after probes (compiled length matches), agent tabs closed, user's Edge tab refreshed with F5 only if it is the active Plurk tab; otherwise instruct the user.
