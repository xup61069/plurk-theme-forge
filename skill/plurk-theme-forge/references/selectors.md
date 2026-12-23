# Plurk DOM & Selector Reference (live-verified 2026-12-21)

Source of truth: live DOM dump on `https://www.plurk.com/xup61069` (Edge 159, 175% zoom, ≈1742×896 CSS viewport, logged in as `xup61069`, base theme `metal-theme`). Counts were taken on a timeline with 14 `.plurk` cards (one `.new` ×4, one `.porn`, one `data-uid="99999"`, one ad banner).

Legend:

- ✅ **Live 2026-12-21** — observed in the DOM on this date.
- 🕘 **Verified earlier (Obsidian phases, 2026-12-21)** — state was opened/forced during theme work (popups, replies, hovercard, etc.); not always present in the initial DOM.
- 📚 **Community-documented** — published selector, but not present in today's DOM sample (state/account dependent or legacy); re-check before relying on it.
- ❌ **Dead / absent** — not found in live DOM; old tutorials still mention it. Don't use.

---

## 1. Page skeleton (timeline / profile page)

```
html (transient classes e.g. "ikhvdxd idc0_350")
└ body.html5.language-large-font.timeline
  ├ div#layout_body                       position:relative; z-index:0
  │ ├ div#top_bar.clearfix                position:absolute; 42px tall; z-index:2000; display:flex
  │ │ ├ div.bar-color                     native bar background layer (bg image; z-index:-2000)
  │ │ ├ div#top-bar-main                  ≈1/3 width
  │ │ │ └ ul.item-container
  │ │ │   ├ li#navbar-timeline.item.tab.portal.current > a > i.bar-icon.pif-home
  │ │ │   ├ li#navbar-portal.item.tab.portal > div#bar-portal > i.bar-icon.pif-topplurk
  │ │ │   ├ li#navbar-shortcut.item.tab.portal > div#bar-shortcut > i.bar-icon.pif-pin
  │ │ │   └ li#navbar-search.item.hideMobile.portal.nohover > div > input + i.bar-icon.pif-search
  │ │ ├ div#top-bar-title                 ≈1/3 width; contains div#plurk_logo.nohover > a.pif-plurklogo
  │ │ └ div#top-bar-user                  ≈1/3 width
  │ │   └ ul.item-container
  │ │     ├ li#navbar-premium.item.hideMobile > a#bar-premium > i.bar-icon.pif-bone
  │ │     ├ li#navbar-notify.item.hideMobile  > a#bar-notify  > i.bar-icon.pif-notify
  │ │     └ li#navbar-account.item > div#nav-account > img + span
  │ ├ div#layout_content_html._lch_       ← compiler's `html` target
  │ │ └ div#layout_content._lc_.clearfix  ← compiler's `body` target & default prefix `._lc_`
  │ │   ├ div#timeline_holder.timeline-holder.banana_show
  │ │   ├ div.timeline_control
  │ │   ├ div#dashboard_holder
  │ │   ├ footer.clearfix > div#footer            (display:none in timeline)
  │ │   └ div#form_holder.plurk_box               (always has class plurk_box; inline display:none when closed)
  │ ├ div#noti-list.pop-view              (always in DOM; inline display:none until opened)
  │ ├ div.pop-view.pop-tooltip ×12        (always in DOM; display:none; shared tooltip pool)
  │ ├ div.pop-window.colorbox             (always in DOM; .pop-window-overlay + .pop-window-view)
  │ ├ div.pop-view.more-options           (always in DOM; display:none)
  │ └ … other popups created on demand (#emoticon-selector, .pop-menu, hovercard, etc.)
  ├ div#plurk-portal-outlet               (web-component portal: plurk-tooltip etc.; outside #layout_body)
  └ extension junk (ignore): #hoverzoom-left/right, #immersive-translate-browser-popup, etc.
```

Key facts:

- `html` computed background is transparent; **`body` carries the native base-theme background** (here `rgb(17,17,17)` + `blackmetal.png`), plus `dark-theme/timeline.css` is linked. `._lch_` paints the viewport (Obsidian sets `#05060a` + gradient), which is why scoped themes look complete without touching real `body`.
- Three top-bar columns each ≈566.8px wide at a 1742px viewport: `#top-bar-main` x=20.9, `#top-bar-title` x=587.7, `#top-bar-user` x=1154.5. `#navbar-timeline` is 46×34, first `.bar-icon` is 28×34, `#navbar-account img` is 20×20 at x=1612.6, y=11.
- **Top bar is a previous sibling of `._lch_`**, so normal scoped rules (`._lc_ …`) and sibling rules (`._lch_ ~ …`) cannot reach it. Reach it with the global escape (see `compiler-probes.md`) — verified live 2026-12-21. Obsidian leaves the top bar native on purpose.
- Popups that are **following siblings** of `#layout_content_html` (`#noti-list`, `.pop-view`, `.pop-menu`, `.pop-window`) are reachable with `._lch_ ~ …`.
- The compiler prefixes every ordinary selector with `._lc_ `; standalone `html` → `._lch_`, `body` → `._lc_` (so raw `body { … }` is NOT the real `<body>`; it styles `#layout_content`). To style real `html`/`body`, use the global escape.

## 2. Top bar (✅ live; native ids + font icons)

| Element | Notes |
|---|---|
| `#top_bar` | `position:absolute; display:flex; height:42px; z-index:2000`, transparent by default |
| `#top_bar .bar-color` | Full-size native background layer (`bg image`, z-index:-2000). Set `background:none` to kill the base-theme texture |
| `#top-bar-main` / `#top-bar-title` / `#top-bar-user` | Three third-width columns |
| `#top_bar .item-container` / `.item` / `.tab` / `.portal` / `.tab.current` | Nav item states; `#top_bar .tab.current` (or `#top-bar-main .tab.current`) has an `::after` indicator (Tokyono styles `#top_bar #top-bar-main .tab.current:after`) |
| `#navbar-timeline` → `a` → `i.bar-icon.pif-home` | Timeline (home) tab, `.current` when active |
| `#navbar-portal` → `#bar-portal` → `i.bar-icon.pif-topplurk` | Top plurks / portal |
| `#navbar-shortcut` → `#bar-shortcut` → `i.bar-icon.pif-pin` | Pinned shortcuts |
| `#navbar-search` → `div` → `input` + `i.bar-icon.pif-search` | Search field (native input bg `rgb(255,255,255)`) |
| `#top-bar-title` → `#plurk_logo.nohover` → `a.pif-plurklogo` | Center logo (icon-font glyph; 28.5×27 box, font-size 24px) |
| `#navbar-premium` → `a#bar-premium` → `i.bar-icon.pif-bone` | Premium / bone |
| `#navbar-notify` → `a#bar-notify` → `i.bar-icon.pif-notify` | Opens `#noti-list` |
| `#navbar-account` → `#nav-account` → `img` + `span` | Account menu avatar (20px, radius 4px native) + name |
| `.bar-icon` | Icon font glyph, native color white (`rgb(255,255,255)`), font-size 18px |

`#top_login` ❌, `#top_bar .content` ❌, `#edit_link` ❌, `#alert_beacon` ❌ — removed from the modern top bar.

## 3. Timeline surface

| Selector | Notes |
|---|---|
| `#timeline_holder.timeline-holder.banana_show` | ✅ inline `height: 748.257px`; native background transparent in this theme. `.timeline-holder` class exists (old 大河道 guides use it) |
| `#timeline_cnt.timeline-cnt` | ✅ container of card lanes |
| `.block_cnt` | ✅ two nodes: main lane (`inline width: 3520px; height:100%!important`) + second `.block_cnt` `display:none` |
| `#timeline_bg.timeline-bg` | ✅ time axis layer: `#bottom_line.bottom-line` + `.block_bg` containing `.bottom_start.*` labels |
| `.bottom_start.day_start.div_bottom` | ✅ day marker e.g. `今天` (one) |
| `.bottom_start.time_start.div_bottom` | ✅ per-card time labels, e.g. `11:13` (14) |
| `#bottom_line.bottom-line` | ✅ timeline baseline |
| `#time_show.timeline-timeshow.morning` | ✅ tooltip (`<span>今天 11:10</span>`), `display:none; left:<n>px`; `.morning/.day/.evening/.night` classes by time of day |
| `.browse_button` ×2 | ✅ each has inline `style="right:10px; top:35%"` / `left:10px; top:35%; display:none`. Right: `.cmp_arrow_right.pif-arrow-right` + `.cmp_back_to_today.pif-arrow-left` (“Begin”). Left: `.cmp_arrow_left.pif-arrow-left` + `.cmp_back_to_today` |
| `#dynamic_logo` → `img#creature` | ✅ Plurk creature, `src="https://s.plurk.com/creatures/big/<hash>.png"` |
| `#timeline_holder` children order | `#timeline_cnt.timeline-cnt`, `#timeline_bg.timeline-bg`, `#time_show`, 2×`.browse_button`, `#dynamic_logo` |
| `.timeline_control` → `#timeline_control_holder` | ✅ hosts `#filter_tab` (`ul`) + `#updater` |
| `#filter_tab` → `li > a.off_tab` / `a.filter_selected` | ✅ `#filter_tab a.filter_selected` = selected pill (“所有訊息”); `.off_tab` other rows; `.unread_generic` count badge inside |
| `#updater` | ✅ 檢視未讀回應 + `.unread_generic`; inner `a` collapses to width 0 when not hovered |
| `footer.clearfix` / `#footer` | ✅ in DOM, `display:none` on timeline |
| `#resp_banner_ads` | ✅ inside `#form_holder`, `display:none` unless an ad loads |

## 4. Plurk card anatomy (`.block_cnt .plurk`)

Card DOM (✅ live):

```
div#p<pid>.plurk.cboxAnchor [style="left: 274.291px; top: 28.75%;"] data-uid="<author uid>" data-pid="<pid>"
└ table > tbody > tr
  ├ td.td_img > div.p_img > a > img[src="https://avatars.plurk.com/<uid>-small<hash>.gif"]
  ├ td
  │ └ div#plurk_cnt_<pid>.plurk_cnt
  │   ├ table > tbody > tr.tr_cnt
  │   │ ├ td.td_qual > span > a.name[data-uid][style="color:#…"] “顯示名稱” + span “&nbsp;”
  │   │ └ td.td_cnt
  │   │   ├ div.text_holder           text + inline <a class="ex_link"> / <a class="ex_link meta"> / <a class="meta iframeembed ogvideo"> / <a class="ex_link pictureservices"> / <a class="hashtag">
  │   │   ├ div[data-pid="<pid>"]     qualifier/plurk-content wrapper
  │   │   └ div.manager              6 action links (see below)
  │   └ div.time > a[href="/p/<id>"] > span.posted[data-posted][data-edited] > time.timeago “7 分鐘”
  └ td.td_response_count > a[href="/p/<id>"] > span.response_count (inline display:none when 0)
```

- Card classes seen live: `plurk cboxAnchor`; `plurk cboxAnchor new`; `plurk cboxAnchor porn`; `plurk cboxAnchor plurk-content-banner plurk-content-banner--empty` (ad/banner card, id ends in `ad`); open state adds `display` and (`plurk_box` while focused). Anonymous plurks have **no special class** — only `data-uid="99999"`.
- `.plurk_cnt` is natively **`position: relative`** ✅. Embed anchors `a.meta.iframeembed.ogvideo` (YouTube/X/Threads) carry no `.ex_link` class and all carry `.meta` in live DOM. Restored Prism (v4 native timeline, no theme layout override): `.timeline-cnt > .block_cnt` keeps native `position:absolute` (inline width ~3300px, inline `left` panned by native drag/wheel) plus a hidden 2nd width-measure `.block_cnt` helper (inline `display:none`; leave untouched — broad `.timeline-cnt .block_cnt` rules made it an overlay). `.plurk` cards are native absolute with inline `left` + `top` lane percentages (`5.5%`, `17.125%`, `28.75%`, `40.375%`, `52%`, `63.625%`, `75.25%`, `86.875%`); native table structure, no theme block/flow overrides; card heights 34–83px. Picture previews are absolute top-left strip tiles 64×64px (54×54 for 5+ pics), holder `--cw` 380/440/470px + `--pad` 70/140/210/280/300px, closed picture/meta holder 66px height; meta/embed pills are 56/44/38px floats (`--mv`/`--mw` 240/174/114px) with absolute thumb + ellipsis, hover lift −2px. Profile drawer collapsed is 180×80 flush right:0 (hover width 300); stats drawer uses `transform:translate(440px,0)` for an aligned 180px peek with collapsed `#karma_holder { translate:20px 0 }` (97.56 at 1610..1729), hover translate(0,0) 620px.
- **Image colorbox viewer (v4 dark):** clicking `a.pictureservices` opens `.pop-window.colorbox.show.shown` (sibling of `._lch_`): `.pop-window-overlay` + `.pop-window-view` > `.pop-window-content` > `.cbox-flex` > `.cbox_left` (`.img-holder` black, `.cbox_img`, `.cbox-img-url`, `.cbox-img-next.pif-next`) + `.cbox_right` (`.cbox_close.pif-cancel`; `.cbox_plurk_holder` > `.divplurk` = `.avatar`, `.user .name`, `.time`, `.content .text_holder`, `plurk-reactions`, `.controls .manager`; `#cbox_response.cbox_response` > `.response_box` with `.response_info`, `.load-holder .button`, `.list-container` > `.list` > `.divresponse` rows (`.avatar/.user/.content/.time/.response-manager`), `.empty`; `.poster_holder` > `.mini_form` > `.plurkForm` with `.submit_img`, `.input_holder` (`#cbox_input`), `.qual_holder` (`.m_qualifier`), `.icons_holder`, `.char_updater`/`.press-enter`; `.cbox_ads`). Native white artifacts: `.response_box` border-top 0.914px #eee, `.cbox_ads` border-top 0.914px (1px white bottom line), `.empty` #555, `.response-display-options` #f5f5f9, bright `.qualifier`, white `.divplurk/.mini_form/.input_holder`; hidden popups `display:none`.
- Inline `left` is px, `top` is one of 8 lane percentages: `5.5%`, `17.125%`, `28.75%`, `40.375%`, `52%`, `63.625%`, `75.25%`, `86.875%` (used by PixelPlurk's grid-column timeline hack: `.plurk[style*="top: 5.5%;"] { grid-row: 1/2 }` …).
- `.manager` (✅ 14 cards): `a.mute.pif-volume.mute-off`, `a.pif-replurk.replurk.replurk-off`, `a.pif-like.like.like-off`, `a.pif-star.bookmark.mark-off`, `a.pif-bone.gift`, `a.pif-option.option` (toggle classes `-on` / `-off`; community also lists `.promote`, `.cancel`, `.delete`, `.edit` on other cards).
- `.qualifier` inside `td.td_qual` when replurking, e.g. `<span class="qualifier q_replurks">轉噗<i class="pif-replurk"></i></span>` (✅; `.qualifier.q_*` qualifier variants are community-documented for all 30+ moods, `q_freestyle` on `.m_qualifier` composer).
- `plurk-reactions` custom element (✅ 13) contains light DOM: `div.reactions > div.reactions__adder > i.pif-add-reaction`, plus `plurk-tooltip`, reaction buttons (`.reaction`, `.reaction--clicked`, `.reactions__adder` — 🕘/📚). Responses use `plurk-response-reactions`.
- Response count (✅): `<span class="response_count" style="display: none;">0</span>` for 0; visible for unread/new. `.new .response_count` matches 4 unread cards; `.td_response_count span` matches all 14.

Special variants:

| Selector | Status | Meaning / use |
|---|---|---|
| `.plurk.new` | ✅ (4) | Unread new responses; `.new .response_count` highlighted |
| `.plurk.porn` | ✅ (1) | R18 flag; blur recipe `.plurk.porn .plurk_cnt .td_cnt .ex_link { filter: blur(4px); }` + `:hover { filter:none }` |
| `.plurk[data-uid="99999"]` | ✅ (1) | Anonymous 偷偷說; card has normal classes |
| `.plurk.muted` / `.muted` | 📚 | Muted plurk; none in today's sample (no muted item on timeline) |
| `.plurk.display` | 🕘 | Opened card (`display` class stays after outside click) |
| `.plurk.display.link_extend` | 🕘 | Browse mode after outside click (no `.plurk_box`) — composer/drawers must come back |
| `.plurk.display.plurk_box` | 🕘 | Focus mode: response box open / HUD visible; the only state that may hide composer/drawers |
| `.plurk-content-banner` / `--empty` | ✅ (1) | Inline banner/ad card; exclude from card logic if needed |
| `#form_holder.plurk_box` | ✅ | Always carries `plurk_box`; inline `style="display:none"` when closed → never key focus mode off `.plurk_box` on `#form_holder` alone |

## 5. Dashboard / drawers / composer

`#dashboard_holder` → `#plurk-dashboard.own` (native holder rect at 1742px: x=381.1, y≈790, 980×55; children are native blocks, theme drawers are fixed-position):

```
#dashboard_holder
└ div#plurk-dashboard.own
  ├ div.dash-group-form
  │ └ div.dash-segment.dash-segment-post > div.segment-content
  │   └ div#plurk_form[style="display: block;"] > form#pane_plurk.plurkaction.pane > div#main_poster
  │     └ div.plurkForm
  │       ├ div.drop_indicator “拖曳檔案到此上傳”
  │       ├ div.click.submit_img.submit_img_color[data-qual="freestyle"] > span.submit_img__text “Plurk” + img.submit_img__loading
  │       ├ div.input_holder
  │       │ ├ div.qual_holder > div.dd_img.m_qualifier.q_freestyle[data-qual] > span + i.pif-dropdown
  │       │ ├ div.textarea_holder > textarea#input_big.content[name="content"] (inline height:37px)
  │       │ └ div.share_holder > div.cboxAnchor > div.preview-list > ul.image-url-list / ul.video-list / ul.poll / ul.video-count / li.add_photo / input[name=image]
  │       ├ ul.icons_holder
  │       │ └ li.cmp_emoticon_off.pif-emoticon · li.cmp_media_off.pif-media · li.cmp_video_off.pif-video
  │       │   · li.cmp_anynomous_off.pif-anynomous (sic) · li.cmp_poll_off.pif-poll · li.cmp_privacy_off.pif-privacy
  │       ├ div.plurk_to > span.plurk-to-privacy.pif-privacy · span.plurk-to-response.pif-message-private
  │       │   · span.plurk-to-replurk.pif-follow-replurk-cancel · span.plurk-to-reaction.pif-reaction-close
  │       │   · span.plurk-to-porn.pif-porn · span.plurk-to-anonymous.pif-info > a “發文規則”
  │       └ div.char_updater
  ├ div.dash-group-left
  │ └ div.dash-segment.dash-segment-profile
  │   ├ div.segment-content
  │   │ └ div#dash-profile
  │   │   ├ a > img#profile_pic.profile-pic
  │   │   ├ div#full_name > span.display_name + span.nick_name
  │   │   ├ div.profile-info > span#span_years + span#m_or_f
  │   │   └ div.profile-icons
  │   └ div.segment-content
  │     └ div#dash-additional-info
  │       ├ p#about_me.aboutme.cboxAnchor   (contains a.meta.iframeembed.ogvideo, a.ex_link, a, br)
  │       ├ p#location_container > span#location
  │       └ p#relationship_container > b + br + span#relationship
  └ div.dash-group-right
    ├ div.dash-segment.dash-segment-stats > div.segment-content
    │ └ div#dash-stats
    │   ├ h2 (hidden by theme)
    │   ├ div.dash-stats-karma > div.karma_hover > span#karma_holder > span#karma_div > span#karma.karma_red.karma_green “97.56”
    │   │   + span#karma_arrow.show.pif-arrow-down
    │   └ table#dash-stats-table > tbody > tr > th + td#profile_views | td#plurks_count | td#response_count | td#join_date | td#last_visit
    ├ div.dash-segment.dash-segment-friends > div.segment-content
    │ └ div#dash-friends > h2 “朋友” + div#dash-friends-pics > div.show_all_friends + div.show_mutual_friends + div#friend_holder.friend_holder > ul
    ├ div.dash-segment.friendsList.dash-segment-fans > div.segment-content
    │ └ div#dash-fans > h2#h2_fans “粉絲” + div#dash-fans-pics > div.show_all_friends + div#fan_holder.friend_holder > ul
    └ div.dash-segment.dash-segment-award > div.segment-content
      └ div#dash-award > div.award_bar.clearfix > div.cmp_* + a.link_arrow > i.pif-arrow-points
```

Notes:

- `#plurk-dashboard` is the static native wrapper; overlays/drawers visible today are the result of Obsidian's fixed positioning of `.dash-group-left`, `.dash-group-right`, `.dash-group-form` (native `#dashboard_holder` is a 55px-tall block at the bottom: y≈790).
- Stats table ids: `#profile_views`, `#plurks_count`, `#response_count` (td), `#join_date[title]`, `#last_visit`; rows are `th + td + th + td`.
- Award badges: `.award_bar > .cmp_9`, `.cmp_10000_views`, `.cmp_1000_plurks`, `.cmp_5000_comments`, `.cmp_upload_profile_image`, `.cmp_50_fans`, `.cmp_5000_days` (✅ sample); `a.link_arrow > i.pif-arrow-points`.
- Composer field: `textarea#input_big.content`; main form id `#pane_plurk`; response mini form (inside `#form_holder`) is `div.poster_holder > div.mini_form > div.plurkForm.mini-mode.response-theme`.
- `.q_freestyle` exists 3× live (`.m_qualifier.q_freestyle`); `.qualifier.q_freestyle` as a standalone card class was 0 in the sample (it's `.qualifier.q_replurks` on the replurk card). The full list of `q_*` moods (asks, buys, draws, eats, feels, freestyle, gives, has, hates, hopes, is, likes, loves, needs, plays, replurks, says, sells, shares, thinks, wants, was, whispers, will, wishes, wonders, writes …) is community-documented and used by generators.

## 6. Open card / responses / popups

Present in the initial DOM (✅):

- `#form_holder.plurk_box` → `div.response_box`: `.response_info.clearfix` (`#favorite_count` / `.favorite_count`, `.replurk_count`, `.reaction_count`, `.bookmark_info`, `.private_info.pif-privacy`, `a.scam_alert.pif-warning`, `.response-status` > `.response-count.pif-message` + `.response-display-options`), `.load-holder.load-older-holder` (`.load-oldest`, `.load-older`), `.list-container` (`.list`, `.loading`, `.empty`, `.list-container__bottom-indicator`), `.load-holder.load-newer-holder`; plus `.toasts-holder`, `.poster_holder` (mini form), `#resp_banner_ads`.
- `div.pop-window.colorbox` → `.pop-window-overlay` + `.pop-window-view` (inline `left/top/width/height`) + `.pop-window-content` > `.clearfix.cbox-flex` > `.cbox_left / .cbox_right / .cbox_ads`.
- `div#noti-list.pop-view[style="display:none"]` → `.pop-view-content` > … > `.noti-holder`; `.pop-view-arrow`.
- `div.pop-view.more-options[style="display:none"]` → `.pop-view-content` > `.option-limit` (`.title`, `.options > table > tr[data-value]` e.g. `everybody`, `custom`, `selected`) + `.other-options`.
- `div.pop-view.pop-tooltip` ×12 (shared tooltip pool; `.pop-view-content` text + `.pop-view-arrow`).

Opened/created on demand (🕘 verified during Obsidian phases; selectors used there):

| Popup | Selector pattern | Trigger |
|---|---|---|
| Notification center | `.pop-view#noti-list[style*="display: block"]`; `.noti-holder`, `.header`, `.noti-alert-switch` (`.pusher`, `.off`), `li.new-noti`, `.noti-holder::-webkit-scrollbar`, `.friend_man` | `#bar-notify` |
| Emoji picker | `.pop-view#emoticon-selector[style*="display: block"]`; `#emoticon-selector-holder`, header `.title/.comment/.manager-button`, `#emoticons-holder` tiles `ul li`, JS `.scroll-bar` inside `.scroll-holder`, footer `#emoticon-tabs` (`.current`, `.tabs-arrow`), `.emoticon-loading` | compose `.icons_holder li.pif-emoticon` |
| Account / generic menu | `.pop-view.pop-menu` (hidden base `opacity:0; pointer-events:none`; shown by inline `display:block`), `.pop-view-content li a`, `li.sep`, `<select>` inside | `#navbar-account`, filter/pin menus |
| User hovercard | `.pop-view:has(.info_menu)` + `[direction=...]` (`--ob-pop-from`) | hovering user links |
| Response display options | `.pop-menu.response-display-options-menu` / `.pop-view…` with `.pop-view-content` | `.response-display-options` |
| Response manager bar | `.response.show-response-manager`, `.response-manager` (`.edit`, `.mention`, `.option`, `.time a`), `.highlight_owner .name` | hovering a response |
| Poll / custom emoticon / settings forms | `div.pop-window.colorbox` variants (`.divplurk`, `.pop-window-view`, `.pop-window-content`) | various UI actions |
| Privacy / who-can-see (more-options) | `.pop-view.more-options[style*="display: block"]`; inner `.option-limit` (native white block; `.title`, `.options tr[data-value]`, `.custom-list`, `.comp-input`), `.other-options` (`.label`, `.selection`, `.checkbox`, `.question-mark`) | compose `.icons_holder li.cmp_privacy_off`; opens inline `display:block; left; bottom; z-index:980003` (✅ Prism-themed) |
| Floating tooltips | `.pop-view.pop-tooltip` | icon hovers |

General popup pattern used by Obsidian (and Obsidian Prism, with `--pr-pop-from`): hidden base rule sets `opacity:0; pointer-events:none; transform: var(--pr-pop-from);` + `transition: …, display .2s allow-discrete !important;`, visible rule matches `[style*="display: block"]` and declares `opacity:1; pointer-events:auto; transform: translate(0,0) scale(1);` with a nested `@starting-style` for entry. Exit relies on `display … allow-discrete`. If a popup turns out not to use inline `display: block`, extend the visible selector.

### Two kinds of `.pop-window` (✅ 2026-12-21)

- `div.pop-window.colorbox` — always in the DOM (`display:none` until shown): `.pop-window-overlay` + `.pop-window-view[style="left/top/width/height"]` → `.pop-window-content` → `.cbox-flex` (`.cbox_left`, `.cbox_right`, `.cbox_ads`). DOM-based modal; Obsidian Prism styles it via `._lch_ ~ .pop-window.colorbox …` (background/inputs/buttons).
- **Iframe modals** get classes `pop-window show shown` on demand (e.g. gift: clicking `.manager a.gift` on an open card): `.pop-window-overlay` (native opacity .4) + `.pop-window-view[style="left:…;top:…"]` > **`iframe.pop-window-frame`** loading another Plurk page, e.g. `src="/Premium/gift?plurk_id=359798913225350"` (800×610). Because that page loads no custom CSS, its interior stays native white — only the outer overlay and `.pop-window-view` frame/radius/shadow can be styled. Don't mistake it for a broken colorbox rule.

## 7. Single-plurk permalink pages are OUT of custom-theme scope (✅ 2026-12-21)

Navigating to `https://www.plurk.com/p/3jjd7miw4k`:

- `body.html5.language-large-font.permaplurk`; `<link rel="stylesheet" id="theme-custom">` exists but **has no `href`** → custom CSS is not loaded; `#ob-*` tokens and theme rules absent.
- No `#plurk-dashboard`; `#layout_content` children: `#timeline_holder` (children `front-ad-banner`, `permanent-holder`), `.clearfix`, `#form_holder`; a single `.plurk`; `#permanent_body` ❌ (older generators' `.permaplurk #permanent_body` selectors are stale).
- 2026-04 blog (richliu) confirms the same: custom theme applies to the timeline; single-plurk pages need a userscript/extension to theme. Tell users this when they ask why their theme doesn't show on a permalink.

## 8. Legacy / community-only selector status

| Selector | Status | Note |
|---|---|---|
| `#top_login`, `#top_bar .content`, `#edit_link`, `#alert_beacon` | ❌ | Old (Firebug-era) top bar; replaced by `#top-bar-main/-title/-user` + `#navbar-*` |
| `#page_title` | ❌ in DOM (page_title null) | Set a page title via `/settings/theme` `#page-title-input`; legacy guides style `#page_title` when configured |
| `#plurk-dashboard` | ✅ | Still the native dashboard wrapper id |
| `#logo`, `#logo img` | ❌ | Use `#dynamic_logo img#creature` (or `#plurk_logo a` for the top-bar logo) |
| `#note` | ❌ | Not in live DOM |
| `.dots`, `.info_box` | ❌ | Old UI |
| `.permaplurk #permanent_body` | ❌ | Old permalink markup |
| `.muted` / `.plurk.muted` | 📚 | Community mute selectors; not present in today's sample |
| `div.timeline-holder` / `.timeline-holder` | ✅ | Same element as `#timeline_holder` |
| `.div_bottom`, `.day_start`, `.time_start`, `.bottom_start` | ✅ | Time labels (`.div_bottom` on both day/time markers) |
| `.load-older`, `.load-newer`, `.load-oldest`, `.load-newest` | ✅ | Response loading buttons inside `.response_box` |
| `.load-hoder` | ❌ | Typo in an old generator, not real |
| `#emoticon-selector`, `.pop-menu` etc. | ✅ on demand | Not in the initial DOM; match only when opened |
| `plurk-reactions`, `plurk-response-reactions`, `plurk-tooltip` | ✅ / 🕘 | Web components with light DOM |
| `.heart`, `.reaction_count .button` | 🕘/📚 | Reaction chips; `.reaction_count` and `.button` exist in response info |

## 9. Native base theme & settings surface

- Account base theme here: `theme_db: metal-theme`; `<link>` to `https://assets.plurk.com/static/theme/v5/dark-theme/timeline.css`; `body` background `rgb(17,17,17)` + `blackmetal.png`; `.bar-color` same texture. Custom CSS is layered on top of the chosen base theme, so killing native backgrounds often needs explicit `background: none !important` on `body`, `.bar-color`, `#timeline_holder`, `._lc_`, `._lch_`.
- `/settings/theme` form controls (✅): `#page-title-input` (text), `#bgimg-image` (file) + `#bgimg-select` (上傳背景圖片) + `#bgimg-remove` (刪除), `#custom-css` (`textarea[name="free_css"]`), `#save-custom-css` (儲存並更新), `#chk-creature-special` (checkbox). No checkbox for dark icons.
- Server-rendered page JSON includes `use_dark_icons` (false in our probe even with `/* USE_DARK_ICONS */` at the top of saved CSS — see compiler-probes.md) and `page_title`.
- Native dark-reader/toolbar junk in DOM from extensions (`#hoverzoom-*`, `#immersive-translate-browser-popup`, `html` random classes, `dark-reader-style` on settings page) is not Plurk's; don't write selectors against it.
