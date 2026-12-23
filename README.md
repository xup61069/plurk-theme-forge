# Plurk Themes & Theme Forge

Plurk 自訂佈景 CSS 與主題編寫 skill 的開源合集。

- **Obsidian Prism**（最新，2026-12-21 v11）— `obsidian-prism.css`
- **Obsidian Kinetic**（舊版）— `obsidian-kinetic-pro.css`
- **Plurk Theme Forge**（OpenCode / Claude Code skill）— `skill/plurk-theme-forge/`

作者：xup61069

---

## Obsidian Prism（最新）

黑曜石深色玻璃介面，無可見邊框線，只用柔和陰影與淡淡光暈製造層次；固定 8 軌原生時間軸，卡片三階段一致，適合長時間掛在 Plurk 河道上。

### 特色

- **無邊框玻璃外觀**：卡片、抽屜、發噗器、彈出視窗皆無 1px 外框或漸層邊線，只保留細微分隔線。
- **低調光影**：全部光暈已調淡（卡片光暈 alpha `.16/.22`、`blur(18px)`，hover `.4` / 開啟 `.5`）。
- **無旋轉動畫**：全主題 0 個 `rotate()`，只使用位移、縮放、透明度與模糊。
- **原生 8 軌道時間軸**：不覆寫 Plurk 原生 `.block_cnt` / `.plurk` 絕對定位，保留原生拖曳與滾輪平移；收起卡片 0 重疊。
- **三階段一致的卡片（閒置 / 移上去 / 打開）**：
  - 所有卡片固定 430px 寬，內文欄與欄位結構不變。
  - 閒置：2 行截斷（`max-height: 62px`），隱藏反應列與管理按鈕。
  - 移上去：同寬同位置，只縱向展開完整內文並顯示反應列／管理按鈕。
  - 打開：與 hover 展開後同尺寸，正下方接上回應區與輸入框。
- **原生 inline-flow 預覽**：圖片連結為 inline-block 圓角縮圖、連結為原生 block 卡片（深色底＋左側縮圖）；不使用自製絕對定位縮圖條或浮動預覽，開卡／回應／引用都不會重疊。
- **緊湊抽屜**：右上個人抽屜收起 180×80（頭像＋名字），hover 展開 300px；卡馬／統計抽屜收起時保留 97.56 並對齊名字右緣，hover 展開 620px。
- **深色圖片檢視器（colorbox）**：點圖片開啟的檢視器全面深色化（背景 `#0a0d18` / `#0e1220` / `#090c17`，移除白線、深色回覆框、56px 圓角縮圖）。
- **相容性**：Plurk 自訂 CSS 編譯器（65,535 bytes raw 上限）；raw 61,987 bytes → compiled 64,899 chars、374 rules、0 解析錯誤、18 個 nested `@starting-style`。

### 安裝

1. 登入 Plurk 後開啟「設定 → 自訂佈景」。
2. 把 [`obsidian-prism.css`](obsidian-prism.css) 的完整內容貼進「自訂佈景風格」欄位。
3. 儲存並重新整理個人頁面（必要時 Ctrl+F5 強制重新載入）。

> 只會套用在個人河道頁；單一噗 `/p/…` 頁面不會載入自訂 CSS。raw CSS 不可超過 65,535 UTF-8 bytes，超過會被後端靜默截斷。

---

## Obsidian Kinetic（舊版）

終極黑曜石・`._lch_` 背景掛載・全域平滑淡入完整版。舊版主題保留在 [`obsidian-kinetic-pro.css`](obsidian-kinetic-pro.css)。

- 檔案：`obsidian-kinetic-pro.css`
- 安裝方式相同：複製全文貼到「自訂佈景風格」儲存。

### 外部資源（舊版）

`obsidian-kinetic-pro.css` 會外連以下資源：AkiNixieNumber 數字字型（chiaki.uk）、滿版背景圖（duk.tw）。資源屬於各自作者，不在本 repo 授權範圍內。

---

## Plurk Theme Forge（Skill）

`skill/plurk-theme-forge/` 是一套寫給 AI coding agent（OpenCode / Claude Code 等支援 SKILL.md 的環境）的 Plurk 自訂 CSS 開發 skill，內容包含：

- `SKILL.md` — 工作流程、編譯器陷阱、Obsidian Prism 正式版規格與除錯紀錄。
- `references/selectors.md` — 實測 DOM / selector 對照。
- `references/compiler-probes.md` — Plurk CSS 編譯器行為、raw 截斷、`:is()/:where()/:has()` 逗號陷阱。
- `references/recipes.md` — 可重用 CSS 食譜。
- `references/checklist.md` — 狀態別驗證清單。
- `references/changelog.md` — 從 Obsidian Kinetic、Prism v1→v11 的變更歷史與死路。
- `references/sources.md`、`references/leads-perplexity-2026-12.md` — 社群主題（Tokyono-Sora、PixelPlurk.css 等）與資料來源。
- `scripts/` — `minify_css.py`（保留字串的 raw CSS 壓縮器）、`save-theme.ps1`、`probe.ps1`、`bcall.ps1`、`run-eval.ps1` 等 Edge 實測輔助腳本。

### 安裝 skill

把 `skill/plurk-theme-forge` 整個資料夾複製到你的 agent skills 目錄，例如：

```powershell
# OpenCode
Copy-Item -Recurse .\skill\plurk-theme-forge "$env:USERPROFILE\.config\opencode\skills\plurk-theme-forge"
# Claude Code
Copy-Item -Recurse .\skill\plurk-theme-forge "$env:USERPROFILE\.claude\skills\plurk-theme-forge"
```

> Skill 內的參考文件是真實開發時的 session 筆記，含有本機路徑（如 `F:\temp\...`）、測試帳號與 Plurk 實測數據；在其他環境使用時請自行調整路徑與帳號，不要把測試腳本指向他人的帳號。

---

## License

MIT License，詳見 [LICENSE](LICENSE)。
