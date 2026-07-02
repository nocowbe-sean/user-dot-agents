#!/usr/bin/env bash
#
# install.sh — 將本 repo 的設定連結回使用者目錄
#
# 適用 macOS / Linux / Windows(Git Bash)。
#
# 連結方式：
#   - macOS / Linux           : symlink (ln -s)
#   - Windows(有 symlink 權限) : symlink (mklink /D、mklink)
#   - Windows(無權限，免管理員): 資料夾 junction (mklink /J)、檔案 hardlink (mklink /H)
#
# Windows 若想使用「真正的 symlink」，請開啟「開發人員模式」或以系統管理員身分執行。
# 免權限的 junction/hardlink 也能正常運作；唯一差異：hardlink 檔案若被 git checkout
# 整個取代（換 inode），連動會斷開，屆時重跑本腳本即可重建。
#
# 對每個目標的處理：
#   - 已指向本 repo(同一實體)     → 略過（可重複執行）
#   - 是指向他處的 symlink        → 移除後重建
#   - 是真實檔案/資料夾/其他連結  → 先備份成 <目標>.backup 再建立連結
#   - 不存在                      → 直接建立連結
#
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/claude"

IS_WIN=0
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) IS_WIN=1 ;;
esac

ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$1"; }
err()  { printf '  \033[31m✗\033[0m %s\n' "$1"; }

# 移除一個「連結」（symlink / junction），不會刪到連結指向的實體內容
remove_link() {
  local p="$1"
  if [ "$IS_WIN" -eq 1 ] && [ -d "$p" ]; then
    cmd //c rmdir "$(cygpath -w "$p")" >/dev/null 2>&1
  else
    rm -f "$p"
  fi
}

# 建立連結：src → dst。回傳 0 成功
make_link() {
  local src="$1" dst="$2"
  if [ "$IS_WIN" -eq 1 ]; then
    local wsrc wdst
    wsrc="$(cygpath -w "$src")"
    wdst="$(cygpath -w "$dst")"
    if [ -d "$src" ]; then
      cmd //c mklink //D "$wdst" "$wsrc" >/dev/null 2>&1 \
        || cmd //c mklink //J "$wdst" "$wsrc" >/dev/null 2>&1
    else
      cmd //c mklink "$wdst" "$wsrc" >/dev/null 2>&1 \
        || cmd //c mklink //H "$wdst" "$wsrc" >/dev/null 2>&1
    fi
  else
    ln -s "$src" "$dst"
  fi
}

link_item() {
  local src="$1" dst="$2"

  if [ ! -e "$src" ]; then
    warn "來源不存在，略過：$src"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"

  # 已指向同一實體（symlink/junction/hardlink 皆適用）→ 略過
  if [ -e "$dst" ] && [ "$dst" -ef "$src" ] 2>/dev/null; then
    ok "已連結：$dst"
    return 0
  fi

  if [ -L "$dst" ]; then
    warn "移除舊 symlink：$dst"
    remove_link "$dst"
  elif [ -e "$dst" ]; then
    local bak="$dst.backup"
    [ -e "$bak" ] && bak="$dst.backup.$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$bak"
    warn "已備份：$(basename "$dst") → $(basename "$bak")"
  fi

  if make_link "$src" "$dst"; then
    ok "已連結：$dst → $src"
  else
    err "連結失敗：$dst（Windows 請確認權限，或改開開發人員模式）"
    return 1
  fi
}

echo "Repo   : $REPO_DIR"
echo "Source : $SRC_DIR"
echo "連結中..."

status=0
# ── 連結對照表 ─────────────────────────────────────────
link_item "$SRC_DIR/skills"        "$HOME/.claude/skills"          || status=1
link_item "$SRC_DIR/hooks"         "$HOME/.claude/hooks"           || status=1
link_item "$SRC_DIR/settings.json" "$HOME/.claude/settings.json"   || status=1
link_item "$SRC_DIR/CLAUDE.md"     "$HOME/.claude/CLAUDE.md"       || status=1
# skills 同時連結到 .agents/.claude
link_item "$SRC_DIR/skills"        "$HOME/.agents/.claude/skills"  || status=1
# ───────────────────────────────────────────────────────

[ "$status" -eq 0 ] && echo "完成。" || echo "完成（部分項目失敗，請見上方 ✗）。"
exit "$status"
