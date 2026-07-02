---
name: commit-message-writer
description: 分析目前的程式碼變更（git diff），產生一則符合 Conventional Commits 規範、描述使用繁體中文的 commit 訊息給使用者確認，但不會自動執行 commit。當使用者說「寫 commit 訊息」「幫我生成 commit message」「這次變更要怎麼 commit」「設計 commit 變更訊息」「commit 一下」「總結這次改了什麼成 commit」，或在準備提交前需要一則清楚的 commit 訊息時使用。即使使用者只是簡短說「commit」或「訊息」而沒有明講格式，只要情境是在 git 專案中準備提交變更，就應該觸發本 skill。
---

# Commit Message Writer

幫使用者把目前的程式碼變更整理成一則 **Conventional Commits** 格式、描述用**繁體中文**的 commit 訊息。產出後交給使用者確認，**不要自動執行 `git commit`**——使用者要自己決定何時提交。

## 核心流程

1. **找出要描述的變更**
   - 先看已暫存的變更：`git diff --cached --stat` 與 `git diff --cached`
   - 若沒有任何已暫存內容，改看工作區：`git diff --stat` 與 `git diff`，並在回覆中提醒使用者「目前還沒有 `git add`，以下訊息是根據未暫存的變更產生」
   - 同時看一下 `git status` 掌握新增/刪除/改名的檔案
   - 變更很大時，用 `--stat` 先抓全貌，再針對關鍵檔案讀 diff，不必把每一行都讀完

2. **判斷這是不是「一件事」**
   - 如果變更明顯是多個不相關的目的（例如同時改了登入邏輯又順手改了 README 排版又調了 CI 設定），先告訴使用者「這次包含 N 件不同的事，建議拆成多個 commit」，並為每一件各給一則訊息。Conventional Commits 的價值在於一則 commit 對應一個清楚的意圖，混在一起會讓歷史難以閱讀與 revert。
   - 如果是同一目的的多個檔案改動，就合成一則。

3. **產出訊息**，遵循下面的格式規範。

4. **呈現給使用者**：把訊息放在程式碼區塊中方便複製，並附上對應的 `git commit` 指令讓使用者自行執行。不要自己跑 commit。

## 格式規範

```
<type>(<scope>): <繁體中文描述>

<可選的內文，說明「為什麼」這樣改>

<可選的 footer，例如 BREAKING CHANGE 或 issue 編號>
```

**type**（保持英文小寫，這是規範的一部分，方便工具解析）：

- `feat` — 新增功能
- `fix` — 修正錯誤
- `docs` — 只改文件
- `style` — 不影響邏輯的格式調整（空白、分號、排版）
- `refactor` — 重構，不改外部行為也不修 bug
- `perf` — 效能優化
- `test` — 新增或修改測試
- `build` — 影響建置系統或外部相依（npm、webpack 等）
- `ci` — CI 設定與腳本
- `chore` — 其他雜項（不影響原始碼或測試的維護工作）
- `revert` — 回復先前的 commit

**scope**（選填）：受影響的範圍，例如模組、資料夾或功能名稱，用小寫英文或既有命名。判斷不出明確範圍時就省略，寫成 `feat: ...` 即可，不要硬湊。

**描述**：用繁體中文，祈使、精簡，講「做了什麼」而非「我做了什麼」。開頭不加句號。控制在約 50 字內。

**內文（body）**：簡單變更不需要。當「為什麼這樣改」不是一看 diff 就懂時才補上——解釋動機、取捨或背景，而不是複述 diff 已經顯示的內容。內文與主旨之間空一行，每點可用 `-` 條列。

**footer**：
- 破壞性變更：`BREAKING CHANGE: <說明>`
- 關聯議題：`Closes #123`

## 範例

**範例 1（單純修正，不需內文）**
變更：修好結帳頁在 Safari 算錯運費的問題
```
fix(checkout): 修正 Safari 運費計算錯誤
```

**範例 2（新功能，補上動機）**
變更：新增會員資料 CSV 匯出
```
feat(member): 新增會員資料 CSV 匯出功能

門市人員需要把當日新會員帶回總部匯入 CRM，先以 CSV 過渡，
待 API 串接完成後再移除。
```

**範例 3（破壞性變更）**
變更：把設定檔格式從 JSON 改成 YAML
```
refactor(config): 將設定檔格式改為 YAML

BREAKING CHANGE: 舊的 config.json 不再被讀取，需手動轉成 config.yaml。
```

**範例 4（建議拆分）**
當 diff 同時包含登入修正與文件更新時，回覆中先說明建議拆成兩則，再分別給：
```
fix(auth): 修正登入逾時未正確登出

docs: 補充 README 環境變數說明
```
並附上分別 `git add` 對應檔案再 commit 的提示。

## 注意事項

- 一律**不執行** `git commit`、`git add` 或任何會改動 repo 狀態的指令。只讀取（diff/status/log）與產出文字。
- 若完全沒有任何變更（diff 為空），直接告訴使用者沒有偵測到變更，不要編造訊息。
- 不確定 type 時，用 diff 的實質效果判斷：有沒有改變使用者可見的行為？是修 bug 還是加功能？是純整理還是純文件？
