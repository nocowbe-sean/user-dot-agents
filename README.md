# user-dot-agents

謝柄毅的 Claude Code 個人設定（dotfiles）。集中管理 skills、hooks、`settings.json`、`CLAUDE.md`，可在多台 macOS / Windows 電腦上用 symlink 快速套用。

## 目錄結構

```
user-dot-agents/
├── claude/                 # 真正的設定內容（受版控）
│   ├── skills/             # 自訂 skills
│   ├── hooks/              # PowerShell hook 腳本
│   ├── settings.json       # Claude Code 設定
│   └── CLAUDE.md           # 全域 AI 指令
├── install.sh              # 一鍵 symlink 回使用者目錄
├── .gitignore
└── README.md
```

> 注意：repo 內設定資料夾刻意命名為 `claude/`（不含點），避免 repo 根目錄出現 `.claude/`
> 被 Claude Code 誤判為「本專案設定」。

## 連結對照

執行 `install.sh` 後會建立以下 symlink：

| Repo 來源                | 連結目標                        |
| ------------------------ | ------------------------------- |
| `claude/skills`          | `~/.claude/skills`              |
| `claude/skills`          | `~/.agents/.claude/skills`      |
| `claude/hooks`           | `~/.claude/hooks`               |
| `claude/settings.json`   | `~/.claude/settings.json`       |
| `claude/CLAUDE.md`       | `~/.claude/CLAUDE.md`           |

## 使用方式

### 首次套用

```bash
git clone <this-repo> user-dot-agents
cd user-dot-agents
bash install.sh
```

macOS / Linux 可直接：

```bash
chmod +x install.sh
./install.sh
```

### Windows 注意事項

Windows 建立符號連結需要權限，二選一：

- 開啟「**開發人員模式**」（設定 → 隱私權與安全性 → 開發人員選項），或
- 以**系統管理員身分**開啟 Git Bash 再執行 `bash install.sh`

腳本在 Windows 上會呼叫 `mklink` 建立原生符號連結。

## install.sh 行為

對每個連結目標，腳本會先判斷狀態再處理：

| 目標現況                     | 動作                                   |
| ---------------------------- | -------------------------------------- |
| 已是指向本 repo 的 symlink   | 略過（可重複執行，idempotent）         |
| 是其他 symlink               | 移除後重建                             |
| 是真實檔案 / 資料夾          | 先備份成 `<目標>.backup` 再建立連結    |
| 不存在                       | 直接建立連結                           |

備份檔若已存在，會改用帶時間戳的 `<目標>.backup.YYYYMMDDhhmmss`，不會覆蓋舊備份。
所有 `*.backup` 皆已在 `.gitignore` 排除。

## 更新設定

因為是 symlink，直接修改 `~/.claude/...` 等同修改 repo 內檔案。提交即可：

```bash
cd user-dot-agents
git add -A
git commit -m "chore: 更新設定"
git push
```

其他電腦 `git pull` 後即生效，無需重跑 `install.sh`（除非新增了連結項目）。

## 還原

symlink 想改回真實檔案時，手動移除連結並從 repo 複製：

```bash
rm ~/.claude/settings.json
cp claude/settings.json ~/.claude/settings.json
```
