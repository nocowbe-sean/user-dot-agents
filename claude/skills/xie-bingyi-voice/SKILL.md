---
name: xie-bingyi-voice
description: 用「謝柄毅」的克隆聲音把文字生成語音（TTS / 語音克隆）。當使用者說「用謝柄毅的聲音說…」「用柄毅的聲音唸…」「把這段話用謝柄毅的聲音生成」「謝柄毅 voice say…」「幫我用我的聲音錄一段」，或要求把一句或多句文字轉成謝柄毅音色的語音檔時使用。可在任何專案目錄中觸發，會自動呼叫本機已安裝的 VoxCPM2 語音克隆工具。
---

# 謝柄毅 語音生成 (VoxCPM2 TTS)

把文字用「謝柄毅」的克隆聲音生成 wav 語音檔。底層使用本機已安裝好的 VoxCPM2 語音克隆專案，無論目前在哪個專案目錄都能使用。

## 工具位置（絕對路徑，固定）

- 專案根目錄：`C:\Users\nocow\project\voxcpm2-voice-cloner`
- 專用 Python：`C:\Users\nocow\project\voxcpm2-voice-cloner\.venv\Scripts\python.exe`
- 聲音名稱：`謝柄毅`（參考音與逐字稿已存在 `voices\謝柄毅\`）
- 輸出資料夾：`C:\Users\nocow\project\voxcpm2-voice-cloner\output\`

## 重要前提

- 這台是 **CPU 模式**，生成很慢：每句約 3～5 分鐘（已自動套用 float32 加速）。
- 因此**一定要用背景執行**（`run_in_background: true`），並在完成通知後再回報結果，不要同步等待阻塞。
- 模型載入：冷啟動約 1～5 分鐘，每次執行各自載入一次。
- 若 `.venv` 或 `voices\謝柄毅\ref_voice.wav` 不存在，代表工具尚未安裝或聲音未錄製，請告知使用者先到專案執行 `install.bat` 與錄音，不要自行重裝。

## 使用方式

先判斷句數，選對應指令。所有指令都在背景執行。

### 單句（一句話）

用 `clone.py`：

```
C:\Users\nocow\project\voxcpm2-voice-cloner\.venv\Scripts\python.exe \
  C:\Users\nocow\project\voxcpm2-voice-cloner\clone.py \
  "要生成的文字" --voice 謝柄毅 \
  --output C:\Users\nocow\project\voxcpm2-voice-cloner\output\描述性檔名.wav
```

- `--output` 自訂檔名（取一個能看出內容的中文名），省略則預設 `output\cloned_voice.wav`。

### 多句（兩句以上，較省時）

模型只載入一次，依序生成全部。先把每句寫成一行存成清單檔（放在 scratchpad 或暫存路徑），再執行 `clone_batch.py`：

```
C:\Users\nocow\project\voxcpm2-voice-cloner\.venv\Scripts\python.exe \
  C:\Users\nocow\project\voxcpm2-voice-cloner\clone_batch.py \
  --list "清單檔絕對路徑.txt" --voice 謝柄毅 \
  --outdir C:\Users\nocow\project\voxcpm2-voice-cloner\output\本次主題
```

- 清單檔：每行一句，空行略過。
- 輸出檔名自動編號：`01_句子前段.wav`、`02_…`，存在 `--outdir` 指定的資料夾。

## 完成後回報

- 讀取背景任務輸出，擷取每句的「耗時 / RTF / 已存檔路徑」。
- 用繁體中文回報：句子內容、語音長度、檔案絕對路徑。
- 提醒使用者可直接開啟該 wav 試聽。

## 其他聲音

若使用者要用別的聲音（需先在專案 `voices\` 目錄錄製），把 `--voice` 改成對應名稱即可；預設一律用 `謝柄毅`。
