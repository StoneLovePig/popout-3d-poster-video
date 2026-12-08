#!/usr/bin/env bash
# 把「英文 + 中文 + 英文」的一整行大标题按统一字高/字重重排到海报底图上。
# 用于修 AI 生图最常犯的错：中文「和」比英文字母小一号、字重不一致、被画框裁切。
# 前置：底图已把原文字抹掉（纯渐变/场景背景）。依赖 ImageMagick 7（magick）。
#
# 用法：
#   typeset_title.sh --plate 底图.png --out 输出.png \
#     --parts "APING|和|AI" \
#     --cap 258 --baseline 333 --gap 56 \
#     --orange "AI" \
#     --subtitle "一起探索新世界" --sub-y 430
#
set -euo pipefail

PLATE=""; OUT="poster_titled.png"; PARTS="APING|和|AI"
CAP=258; BASELINE=333; GAP=56; ORANGE=""
SUBTITLE=""; SUB_Y=430; SUB_SIZE=44
FONT_LATIN="Helvetica-Neue-Bold"; FONT_CJK=".PingFang-SC-Semibold"
CJK_SCALE="1.06"; CJK_DILATE=12
C1="#ffffff"; C2="#e8f4ff"        # 白 → 冰蓝渐变
SUB_COLOR="#ffffff"              # 副标题颜色
O1="#ffb066"; O2="#f2712a"        # 橘色渐变（与机器人同色）

while [ $# -gt 0 ]; do
  case "$1" in
    --plate) PLATE="$2"; shift 2;;
    --out) OUT="$2"; shift 2;;
    --parts) PARTS="$2"; shift 2;;
    --cap) CAP="$2"; shift 2;;
    --baseline) BASELINE="$2"; shift 2;;
    --gap) GAP="$2"; shift 2;;
    --orange) ORANGE="$2"; shift 2;;
    --subtitle) SUBTITLE="$2"; shift 2;;
    --sub-y) SUB_Y="$2"; shift 2;;
    --sub-size) SUB_SIZE="$2"; shift 2;;
    --font-latin) FONT_LATIN="$2"; shift 2;;
    --font-cjk) FONT_CJK="$2"; shift 2;;
    --cjk-scale) CJK_SCALE="$2"; shift 2;;
    --cjk-dilate) CJK_DILATE="$2"; shift 2;;
    *) echo "unknown arg: $1" >&2; exit 1;;
  esac
done
[ -n "$PLATE" ] || { echo "--plate required" >&2; exit 1; }

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
IFS='|' read -r -a ARR <<< "$PARTS"

fill_through_alpha() {  # $1 in.png  $2 c1  $3 c2  $4 out.png
  local w h
  w=$(magick identify -format %w "$1"); h=$(magick identify -format %h "$1")
  magick "$1" -alpha extract "$TMP/m.png"
  magick -size "${w}x${h}" gradient:"$2-$3" "$TMP/g.png"
  magick "$TMP/g.png" "$TMP/m.png" -alpha off -compose CopyOpacity -composite "$4"
}

i=0
X=0; ROWW=0
declare -a ITEMS
for part in "${ARR[@]}"; do
  part="$(printf '%s' "$part" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  is_cjk=0
  case "$part" in *[!a-zA-Z0-9\ \'-]*) is_cjk=1;; esac

  if [ "$is_cjk" = "1" ]; then
    h=$(awk -v c="$CAP" -v s="$CJK_SCALE" 'BEGIN{printf "%d", c*s+0.5}')
    magick -background none -font "$FONT_CJK" -pointsize 400 label:"$part" \
      -trim +repage -resize "x${h}" -morphology Dilate "Disk:${CJK_DILATE}" "$TMP/raw_$i.png"
  else
    magick -background none -font "$FONT_LATIN" -pointsize 400 -kerning -14 label:"$part" \
      -trim +repage -resize "x${CAP}" "$TMP/raw_$i.png"
  fi

  if [ -n "$ORANGE" ] && [ "$part" = "$ORANGE" ]; then
    fill_through_alpha "$TMP/raw_$i.png" "$O1" "$O2" "$TMP/part_$i.png"
  else
    fill_through_alpha "$TMP/raw_$i.png" "$C1" "$C2" "$TMP/part_$i.png"
  fi
  ITEMS+=("$TMP/part_$i.png")
  w=$(magick identify -format %w "$TMP/part_$i.png")
  ROWW=$((ROWW + w + (i>0 ? GAP : 0)))
  i=$((i+1))
done

# 行内拼接（底部对齐＝基线对齐）
magick -size "${ROWW}x$(magick identify -format %h "${ITEMS[0]}")" xc:none "$TMP/row.png"
x=0
for f in "${ITEMS[@]}"; do
  magick "$TMP/row.png" "$f" -geometry "+${x}+0" -compose Over -composite \
    -colorspace sRGB -type TrueColorAlpha "$TMP/row2.png"   # 防灰度陷阱
  mv "$TMP/row2.png" "$TMP/row.png"
  w=$(magick identify -format %w "$f"); x=$((x + w + GAP))
done

PW=$(magick identify -format %w "$PLATE")
LIMIT=$(( PW * 92 / 100 ))
if [ "$ROWW" -gt "$LIMIT" ]; then                 # 超出安全边距时整体等比缩小，仍保持基线
  magick "$TMP/row.png" -resize "${LIMIT}x" "$TMP/row_fit.png"
  mv "$TMP/row_fit.png" "$TMP/row.png"
  ROWW=$(magick identify -format %w "$TMP/row.png")
fi
ROWH=$(magick identify -format %h "$TMP/row.png")
ROW_X=$(( (PW - ROWW) / 2 )); [ "$ROW_X" -lt 0 ] && ROW_X=0
ROW_Y=$(( BASELINE - ROWH )); [ "$ROW_Y" -lt 0 ] && ROW_Y=0

magick "$PLATE" "$TMP/row.png" -geometry "+${ROW_X}+${ROW_Y}" -compose Over -composite \
  -colorspace sRGB -type TrueColorAlpha "$TMP/stage1.png"

if [ -n "$SUBTITLE" ]; then
  magick -background none -font "$FONT_CJK" -pointsize "$SUB_SIZE" -kerning 18 -fill "$SUB_COLOR" label:"$SUBTITLE" "$TMP/sub_raw.png"
  SW=$(magick identify -format %w "$TMP/sub_raw.png")
  magick "$TMP/stage1.png" "$TMP/sub_raw.png" -geometry "+$(( (PW - SW) / 2 ))+${SUB_Y}" -compose Over -composite \
    -colorspace sRGB -type TrueColorAlpha "$OUT"
else
  cp "$TMP/stage1.png" "$OUT"
fi

echo "done: $OUT (row ${ROWW}x${ROWH} at ${ROW_X},${ROW_Y})"
