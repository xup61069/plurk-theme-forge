<img src="https://frontend-cdn.perplexity.ai/_agi_assets/marketing/hub/brand/logos/2026-10-21/perplexity-horizontal-lockup-offblack.png" style="height:48px;margin-right:32px"/>

# 找噗浪CSS規則

噗浪（Plurk）的自訂佈景使用標準 CSS 語法，主要透過控制「畫面背景」、「時間軸（河道）」與「主控台」三大區塊來客製外觀 。操作時只要點擊右上角帳號選單進入「自訂佈景」，將語法貼入「自訂佈景風格」欄位並按下儲存並更新即可套用 。[^1_1][^1_2][^1_3][^1_4]

## 常用核心選擇器對照

噗浪經歷過數次改版，許多早期部落格的舊選擇器已失效 。以下是目前較核心且實用的選擇器對應表 ：[^1_3][^1_1]


| 目標區塊 | CSS 選擇器 | 說明 |
| :-- | :-- | :-- |
| 整體畫面背景 | `body` 或 `html, body` | 控制整體底色、背景圖片與預設字體顏色 [^1_1][^1_2] |
| 河道時間軸 | `div.timeline-holder` / `#timeline_holder` | 控制河道背景、高度與上下位置 [^1_1][^1_3][^1_2] |
| 時間軸控制列 | `.timeline_control` | 調整河道下方時間軸與控制按鈕的位置 [^1_3] |
| 主控台區塊 | `div.segment-content` / `#dashboard_holder` | 控制主控台與個人資料欄的底色、陰影與位置 [^1_1][^1_3][^1_2] |
| 發噗輸入欄 | `.dash-group-form` / `#form_holder` | 控制發噗表單區塊的位置、寬度與透明度 [^1_3] |
| 單則噗首內容 | `.plurk_cnt` / `div[id^="plurk_cnt_"]` | 控制單則噗文卡片的底色、最小高度與外觀 [^1_3] |
| 回應數標籤 | `.td_response_count span` / `.new .response_count` | 控制一般回應數與未讀新回應的文字顏色或底色 [^1_3] |
| 噗文功能列 | `.manager` | 控制編輯、消音、轉噗、喜歡、噗幣等按鈕列 [^1_3] |
| 偷偷說噗文 | `.plurk[data-uid="99999"]` | 專門針對匿名偷偷說設定獨立底色或樣式 [^1_3] |
| R18 噗文 | `.plurk.porn` | 針對 R18 噗文改色，搭配 `.ex_link` 可模糊化圖片與連結 [^1_3] |
| 已消音噗文 | `.muted` | 調整已消音噗文的透明度或顯示方式 [^1_5] |
| 噗浪生物 | `#dynamic_logo` | 調整或替換河道上的噗浪生物尺寸與圖片 [^1_6] |

## 編寫規則與注意事項

- 優先權覆蓋：噗浪原生樣式的權重較高，修改背景、顏色或尺寸時通常需要在屬性值後方加上 `!important` 才能覆蓋預設值 。[^1_1]
- 頁首限制：頂部頁首為固定結構，目前無法透過自訂佈景語法進行修改 。[^1_1]
- 背景圖寫法：使用自訂圖片時須在 `url()` 內填入圖片的直接連結網址，並搭配 `repeat`、`no-repeat` 或 `fixed` 控制排列方式 。[^1_7][^1_1]
- 註解與圖示：在語法中加入官方特殊註解 `/* USE_DARK_ICONS */` 可讓介面改用深色圖示；此外，透過噗浪內建功能分享佈景時，系統會自動移除程式碼內的註解 。[^1_2][^1_3]


## 實用基礎範本

以下範本結合了基礎三區塊配色、偷偷說獨立底色與 R18 圖片模糊化效果，可直接貼入測試並替換色碼 ：[^1_3][^1_1]

```css
/* 整體背景、河道與主控台底色 */
body { background: #1e1e1e !important; }
div.timeline-holder { background: #252526 !important; }
div.segment-content { background: #2d2d30 !important; }

/* 偷偷說改為獨立底色 */
.plurk[data-uid="99999"] .plurk_cnt,
.plurk[data-uid="99999"] .manager {
  background-color: #d9edf7;
}

/* R18 噗內圖片與連結預設模糊，滑鼠移上後清晰 */
.plurk.porn .plurk_cnt .td_cnt .ex_link {
  filter: blur(4px);
}
.plurk.porn .plurk_cnt .td_cnt .ex_link:hover {
  filter: none;
}
```


## 除錯與輔助工具

- 瀏覽器檢查工具：由於噗浪官方不定期更新版面結構，按 F12 開啟開發者工具直接檢查網頁 DOM，是查詢最新元素名稱最準確的方式 。[^1_2][^1_3]
- 即時預覽擴充功能：安裝 Chrome 外掛 [Plurk Style Previewer](https://chromewebstore.google.com/detail/plurk-style-previewer/dckpgielleifdaillngbakljdedomaeh) 可在側邊欄貼上語法並即時預覽，不需反覆按儲存測試 。[^1_8][^1_9]
- 視覺化產生器：想快速建立基礎架構可使用 [Plurk CSS Generator v.2](https://hoshikata.github.io/PlurkCSSGenerator/) 細調噗首、噗內與回應數樣式，或透過 [噗浪佈景主題 CSS 產生器](https://vialeila.neocities.org/app/plurk_css/) 選定五個主題色直接生成完整語法 。[^1_10][^1_11]

<span style="display:none">[^1_12][^1_13][^1_14][^1_15][^1_16][^1_17][^1_18][^1_19][^1_20][^1_21][^1_22][^1_23][^1_24][^1_25][^1_26][^1_27][^1_28][^1_29][^1_30]</span>

<div align="center">⁂</div>

[^1_1]: https://www.masaxline.com/blog/3b5a8f54576

[^1_2]: https://www.plurk.com/stylingHelp

[^1_3]: https://hackmd.io/t5nPJmG_SZ-lLdAXttfY5A

[^1_4]: https://www.plurk.com/p/3h4vjgzpr3

[^1_5]: https://www.plurk.com/p/lgoasl

[^1_6]: https://gist.github.com/hoshikata/8fd91d5d5bf0134130a3

[^1_7]: https://dacota.tw/blog/post/28847007

[^1_8]: https://www.plurk.com/p/3jcx7veb7k

[^1_9]: https://chromewebstore.google.com/detail/plurk-style-previewer/dckpgielleifdaillngbakljdedomaeh

[^1_10]: https://vialeila.neocities.org/app/plurk_css/

[^1_11]: https://hoshikata.github.io/PlurkCSSGenerator/

[^1_12]: https://m66660000.pixnet.net/blog/posts/3034881317

[^1_13]: https://www.plurk.com/p/njapjw

[^1_14]: https://jdev.tw/blog/1467/plurk-css-adjustment-summary

[^1_15]: https://chibc.pixnet.net/blog/posts/3029621651

[^1_16]: https://www.scribd.com/doc/71423712/Theme-Plurk

[^1_17]: https://m66660000.pixnet.net/blog/posts/3033067965

[^1_18]: https://www.plurk.com/p/nxmng1

[^1_19]: https://jdev.tw/blog/1467/plurk-css-adjustment-summary/comment-page-2

[^1_20]: https://www.plurk.com/s/p/ocj79o

[^1_21]: https://www.plurk.com/p/p2090i

[^1_22]: https://www.plurk.com/p/o6zwul

[^1_23]: https://www.plurk.com/p/pb4u0v

[^1_24]: https://www.plurk.com/p/o2iilu

[^1_25]: https://www.plurk.com/p/n98fnz

[^1_26]: https://yaimishan.pixnet.net/blog/posts/5021183145

[^1_27]: https://m66660000.pixnet.net/blog/posts/3031457564

[^1_28]: https://www.plurk.com/p/ob2ctr

[^1_29]: https://www.plurk.com/p/obi5kl

[^1_30]: https://www.plurk.com/p/oo8ri9


---

# 找給AI看的，skill之類

目前公開的 GitHub 與各大 Skills 市集中，**沒有**專門針對「撰寫噗浪 CSS 佈景」的現成 Agent Skill；現存的噗浪 Skill 多半用於 API／MCP 操作（如 [plurk-mcp-skills](https://github.com/congcongfu/plurk-mcp-skills/blob/main/SKILL.md)）或抓取趨勢（如 [plurk-trend](https://lobehub.com/zh/skills/neversight-learn-skills.dev-plurk-trend)）。不過你可以直接依 Agent Skills 標準，在本地建立一份 `SKILL.md` 給 Claude Code、Codex 或 Cursor 使用 。[^2_1][^2_2][^2_3][^2_4][^2_5]

## 各工具放置路徑

依照你使用的 AI 工具，將下方的檔案放在對應目錄即可自動觸發 ：[^2_3][^2_4][^2_5]


| AI 工具 | 檔案格式 | 建議放置路徑 |
| :-- | :-- | :-- |
| Claude Code（專案用） | `SKILL.md` | `.claude/skills/plurk-css/SKILL.md` [^2_6][^2_5] |
| Claude Code（全域用） | `SKILL.md` | `~/.claude/skills/plurk-css/SKILL.md` [^2_3] |
| OpenAI Codex | `SKILL.md` | `.agents/skills/plurk-css/SKILL.md` [^2_4] |
| Cursor | `.mdc` 規則檔 | `.cursor/rules/plurk-css.mdc` [^2_4][^2_5] |

## 可直接使用的 SKILL.md 範本

將以下內容存成 `SKILL.md`，AI 在你提到噗浪佈景或 Plurk CSS 時就會自動載入這套規則 ：[^2_6][^2_3]

```markdown
---
name: plurk-css
description: 撰寫、除錯與修改噗浪（Plurk）網頁版自訂佈景 CSS。當使用者要求調整噗浪河道配色、字型、大河道排版、偷偷說、R18 模糊或修改 Plurk 樣式時使用。
---

# Plurk CSS 開發規則

## 硬性限制
- 僅輸出純 CSS，不可假設能修改 HTML DOM 或注入 JavaScript。
- 噗浪預設樣式權重高，覆蓋背景、顏色、寬高與定位時優先加上 `!important`。
- 頂部頁首為固定結構，無法透過自訂佈景修改，請勿針對頁首輸出無效覆蓋。
- 背景圖片必須使用圖片直連網址 `url(https://...)`。
- 若整體為淺色背景，於檔案開頭加入官方特殊註解 `/* USE_DARK_ICONS */` 以切換深色圖示。
- 噗浪分享佈景時會自動清除註解，重要結構仍可保留簡短區塊註解方便使用者本地維護。

## 核心現代選擇器對照
- 整體背景與字色：`html, body`、`body`
- 河道時間軸容器：`div.timeline-holder`、`#timeline_holder`
- 時間軸底部控制列：`.timeline_control`
- 主控台與個人資料：`div.segment-content`、`#dashboard_holder`、`#plurk-dashboard`
- 發噗輸入欄：`.dash-group-form`、`#form_holder`
- 單則噗首卡片：`.plurk_cnt`、`div[id^="plurk_cnt_"]`
- 回應區塊與回應噗：`#form_holder .response_box .plurk .plurk_cnt`
- 回應數標籤：`.td_response_count span`（未讀：`.new .response_count`）
- 噗文功能列：`.manager`、`.manager a`
- 偷偷說（匿名噗）：`.plurk[data-uid="99999"]`
- R18 噗文：`.plurk.porn`（外部圖片與連結：`.plurk.porn .plurk_cnt .td_cnt .ex_link`）
- 消音噗文：`.muted`
- 噗浪生物：`#dynamic_logo`

## 輸出與除錯流程
1. 若使用者未提供現有 CSS，先確認目標色系（亮色／暗色）與是否需要大河道或隱藏特定區塊。
2. 遇到未列於上方對照表的細部元素，明確告知噗浪 DOM 會隨改版變動，請使用者用 F12 複製該元素的 HTML 片段後再精準撰寫選擇器，不可憑空猜測舊版 class 名稱。
3. 最終輸出完整可直接貼入「自訂佈景 → 自訂佈景風格」的 CSS 區塊，並提醒可用 Chrome 擴充功能 Plurk Style Previewer 即時預覽。
```


## 擴充參考檔的進階用法

依照官方最佳實踐，`SKILL.md` 本體應維持精簡，把冗長的選擇器清單或完整範例拆到同資料夾下的 `references/` 子目錄，讓 AI 需要時才讀取 。[^2_4][^2_7][^2_3]

- 放入現代實戰範本：下載開源佈景如 [PixelPlurk.css](https://github.com/maid-cat/PixelPlurk.css) 或 [噗浪大河道佈景](https://hackmd.io/t5nPJmG_SZ-lLdAXttfY5A) 存為 `references/examples.css`，AI 修改複雜版型時就有真實的現代 DOM 選擇器可參照 。[^2_8][^2_9]
- 放入自己的現行 CSS：把你目前河道使用的 CSS 存成 `references/current-theme.css`，並在 `SKILL.md` 註明「微調樣式前先讀取此檔」，可大幅減少改壞既有版面的機率 。[^2_10][^2_3]

<span style="display:none">[^2_11][^2_12][^2_13][^2_14][^2_15][^2_16][^2_17][^2_18][^2_19][^2_20][^2_21][^2_22][^2_23][^2_24][^2_25][^2_26][^2_27][^2_28][^2_29][^2_30][^2_31][^2_32][^2_33][^2_34][^2_35][^2_36][^2_37][^2_38][^2_39][^2_40][^2_41][^2_42][^2_43][^2_44][^2_45]</span>

<div align="center">⁂</div>

[^2_1]: https://github.com/congcongfu/plurk-mcp-skills/blob/main/SKILL.md

[^2_2]: https://lobehub.com/zh/skills/neversight-learn-skills.dev-plurk-trend

[^2_3]: https://www.pongo.com.tw/claude-skills-guide/

[^2_4]: https://dev.to/a-vargas/your-ai-coding-agent-has-no-taste-give-it-a-designmd-432d

[^2_5]: https://dev.to/entelligence-ai/claudemd-agentsmd-cursor-rules-and-skills-the-complete-agent-configuration-guide-5a0i

[^2_6]: https://code.claude.com/docs/en/best-practices

[^2_7]: https://ithelp.ithome.com.tw/articles/10420168

[^2_8]: https://hackmd.io/t5nPJmG_SZ-lLdAXttfY5A

[^2_9]: https://github.com/maid-cat/PixelPlurk.css

[^2_10]: https://www.plurk.com/p/3ihk2dxnc9

[^2_11]: https://www.bnext.com.tw/article/90055/how-to-prompt-2026

[^2_12]: https://prompts.tw/

[^2_13]: https://www.plurk.com/p/3j2lgx6my6

[^2_14]: https://thc1006.github.io/ai-prompting-guide/docs/intro

[^2_15]: https://www.plurk.com/p/3jdtswikqw

[^2_16]: https://support.claude.com/en/articles/13119606-provision-and-manage-skills-for-your-organization

[^2_17]: https://support.claude.com/en/articles/12512180-use-skills-in-claude

[^2_18]: https://shippedcode.dev/claude-skills-for-design/

[^2_19]: https://www.promptcowboy.ai/

[^2_20]: https://www.plurk.com/lacatena

[^2_21]: https://www.plurk.com/help/en/more-functions

[^2_22]: https://www.plurk.com/help/zh/more-functions

[^2_23]: https://www.plurk.com/p/nlo2sz

[^2_24]: https://www.plurk.com/p/p85iq9

[^2_25]: https://www.plurk.com/s/p/3h4vjgzpr3

[^2_26]: https://www.plurk.com/p/no4l26

[^2_27]: https://www.plurk.com/s/p/nwwi48

[^2_28]: https://www.plurk.com/s/p/oriltg

[^2_29]: https://www.plurk.com/p/pafe0v

[^2_30]: https://www.plurk.com/s/p/oswdj9

[^2_31]: https://www.plurk.com/p/ogg8nj

[^2_32]: https://www.plurk.com/

[^2_33]: https://gist.github.com/1210693/bbce1ae882affbf2d0a71fbfcfc9b4c7a14bfeab

[^2_34]: https://briian.com/6032/get-plurk-theme.html/comment-page-1/amp

[^2_35]: https://github.com/congcongfu/plurk-mcp-skills/blob/main/README.md

[^2_36]: https://gist.github.com/distresslife/e77a0c21195af28bea50

[^2_37]: https://www.plurk.com/p/3iahldqmsp

[^2_38]: https://m66660000.pixnet.net/blog/posts/3033857201

[^2_39]: https://www.plurk.com/cssnchill

[^2_40]: https://ithelp.ithome.com.tw/m/articles/10409921

[^2_41]: https://www.plurk.com/stylingHelp

[^2_42]: https://www.plurk.com/p/p2090i

[^2_43]: https://www.plurk.com/p/oo8ri9

[^2_44]: https://hoshikata.github.io/PlurkCSSGenerator/

[^2_45]: https://www.scribd.com/doc/71423712/Theme-Plurk

