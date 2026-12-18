#!/usr/bin/env bash
# Claude Code 작업별 모델 자동 전환 설치 스크립트
# 사용법: git clone 후 저장소 폴더에서 `bash install.sh`
# - 메인: opusplan (계획 = Opus, 구현 = Sonnet)
# - code-reviewer: Opus
# - web-researcher, Explore: Haiku
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
AGENTS_DIR="$CLAUDE_DIR/agents"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ! -d "$SRC_DIR/agents" ]; then
  echo "✗ $SRC_DIR/agents 폴더를 찾지 못했어요. 저장소를 clone한 폴더에서 실행해 주세요."
  exit 1
fi
SETTINGS="$CLAUDE_DIR/settings.json"
mkdir -p "$AGENTS_DIR"

STAMP="$(date +%Y%m%d-%H%M%S)"

# 같은 이름의 파일이 있고 내용이 다를 때만 타임스탬프 백업
# (여러 번 실행해도 원본 백업이 덮이지 않음)
write_agent() {
  local file="$AGENTS_DIR/$1"
  local tmp
  tmp="$(mktemp)"
  cat > "$tmp"
  if [ -f "$file" ] && cmp -s "$tmp" "$file"; then
    rm -f "$tmp"
    echo "  ✓ $file (이미 최신)"
    return 0
  fi
  if [ -f "$file" ]; then
    cp "$file" "$file.bak-$STAMP"
    echo "  기존 $1 → $1.bak-$STAMP 백업"
  fi
  cat "$tmp" > "$file"
  rm -f "$tmp"
  echo "  ✓ $file"
}

echo "서브에이전트 설치 중..."
for src in "$SRC_DIR"/agents/*.md; do
  write_agent "$(basename "$src")" < "$src"
done

echo ""
echo "메인 모델을 opusplan으로 설정 중..."

manual_fallback() {
  echo "  settings.json은 건드리지 않았어요. (서브에이전트는 설치 완료)"
  echo "  $SETTINGS 에 \"model\": \"opusplan\" 한 줄을 직접 추가해 주세요."
  exit 1
}

# 파일이 없거나 공백뿐이면 새로 생성
if [ ! -f "$SETTINGS" ] || ! grep -q '[^[:space:]]' "$SETTINGS"; then
  printf '{\n  "model": "opusplan"\n}\n' > "$SETTINGS"
  echo "  ✓ $SETTINGS"
else
  NEW="$(mktemp)"
  MERGE_OK=0
  if command -v node >/dev/null 2>&1; then
    if node -e '
      const fs = require("fs");
      let s;
      try { s = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); }
      catch (e) { console.error("  ✗ settings.json이 올바른 JSON이 아니에요: " + e.message); process.exit(2); }
      if (s === null || typeof s !== "object" || Array.isArray(s)) {
        console.error("  ✗ settings.json 최상위가 객체({})가 아니에요."); process.exit(2);
      }
      if (s.model !== undefined && s.model !== "opusplan") {
        console.log("  기존 model: " + JSON.stringify(s.model) + " → \"opusplan\" (백업에서 되돌릴 수 있어요)");
      }
      s.model = "opusplan";
      fs.writeFileSync(process.argv[2], JSON.stringify(s, null, 2) + "\n");
    ' "$SETTINGS" "$NEW"; then MERGE_OK=1; fi
  # macOS의 /usr/bin/python3는 개발자 도구가 없으면 설치 팝업만 띄우는 껍데기라 실제 실행되는지 확인
  elif python3 -c 'pass' >/dev/null 2>&1; then
    if python3 -c '
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        s = json.load(f)
except Exception as e:
    sys.stderr.write("  ✗ settings.json이 올바른 JSON이 아니에요: %s\n" % e); sys.exit(2)
if not isinstance(s, dict):
    sys.stderr.write("  ✗ settings.json 최상위가 객체({})가 아니에요.\n"); sys.exit(2)
if "model" in s and s["model"] != "opusplan":
    msg = "  기존 model: %s → \"opusplan\" (백업에서 되돌릴 수 있어요)\n" % json.dumps(s["model"], ensure_ascii=False)
    sys.stdout.buffer.write(msg.encode("utf-8")); sys.stdout.flush()
s["model"] = "opusplan"
with open(sys.argv[2], "w", encoding="utf-8") as f:
    json.dump(s, f, indent=2, ensure_ascii=False); f.write("\n")
' "$SETTINGS" "$NEW"; then MERGE_OK=1; fi
  else
    echo "  ✗ JSON을 병합할 node나 python3를 찾지 못했어요."
  fi

  if [ "$MERGE_OK" != 1 ]; then
    rm -f "$NEW"
    manual_fallback
  fi

  if cmp -s "$NEW" "$SETTINGS"; then
    echo "  ✓ $SETTINGS (이미 최신)"
  else
    cp "$SETTINGS" "$SETTINGS.bak-$STAMP"
    echo "  기존 settings.json → settings.json.bak-$STAMP 백업"
    cat "$NEW" > "$SETTINGS"   # 덮어쓰기(cat)라 dotfiles 심볼릭 링크도 유지됨
    echo "  ✓ $SETTINGS"
  fi
  rm -f "$NEW"
fi

echo ""
echo "완료! 새 Claude Code 세션에서 /model 로 opusplan 적용을, \"사용할 수 있는 서브에이전트 알려줘\"로 서브에이전트를 확인하세요."
