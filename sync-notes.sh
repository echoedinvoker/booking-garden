#!/bin/bash
set -e

ZETTEL="$HOME/zettelkasten"
GARDEN="$HOME/Documents/booking-garden"
CONTENT="$GARDEN/content"

rm -rf "$CONTENT"/*

# === INDEX ===
cp "$ZETTEL/4-project/遊戲化預約系統專案.md" "$CONTENT/index.md"

# === PERMANENT NOTES ===
PERMANENT_NOTES=(
  "八角框架（Octalysis）"
  "八角框架策略儀表板"
  "八角框架與遊戲化 MOC"
  "SAPS 框架"
  "阿爾弗雷德效應"
  "過度辯護效應"
  "玩家旅程的四個階段"
  "以人為本的設計"
  "動機能量"
  "磁性上限"
  "遊戲迴圈與行為迴圈"
  "白帽與黑帽遊戲化"
  "沙漠綠洲設計"
  "柏油坑陷阱型創業題目"
  "專案筆記"
  # MOC second-level
  "數據迷思"
  "錨定並置"
  "社會規範推力"
  "品牌可信度的犧牲行為"
)
for note in "${PERMANENT_NOTES[@]}"; do
  src="$ZETTEL/3-permanent/$note.md"
  [ -f "$src" ] && cp "$src" "$CONTENT/$note.md"
done

# === PROJECT NOTES ===
PROJECT_NOTES=(
  "預約系統作品集專案"
  "WriteAhead Web 八角框架遊戲化分析"
  "LTutor Web 八角框架遊戲化分析"
)
for note in "${PROJECT_NOTES[@]}"; do
  src="$ZETTEL/4-project/$note.md"
  [ -f "$src" ] && cp "$src" "$CONTENT/$note.md"
done

# === LITERATURE NOTES (PressPlay 八角框架課程) ===
for f in "$ZETTEL/2-literature/PressPlay Course: 周郁凱八角框架商業攻略"*.md; do
  [ -f "$f" ] && cp "$f" "$CONTENT/$(basename "$f")"
done

# === Strip broken wikilinks ===
VALID_TARGETS=()
for f in "$CONTENT"/*.md; do
  name="$(basename "$f" .md)"
  VALID_TARGETS+=("$name")
done

for f in "$CONTENT"/*.md; do
  perl -pi -e '
    my @valid = split /\n/, q{'"$(printf '%s\n' "${VALID_TARGETS[@]}")"'};
    my %ok = map { $_ => 1 } @valid;
    # [[target|alias]] form
    s/\[\[([^\]|]+)\|([^\]]+)\]\]/exists $ok{$1} ? "[[$1|$2]]" : "$2"/ge;
    # [[target]] form
    s/\[\[([^\]|]+)\]\]/exists $ok{$1} ? "[[$1]]" : "$1"/ge;
  ' "$f"
done

echo "Synced and cleaned: $(ls "$CONTENT"/*.md | wc -l) files"
