#!/usr/bin/env bash
# 수정사항을 GitHub에 반영(commit + push). 이 폴더에서:  bash push.sh
cd "$(dirname "$0")"
git add -A
git commit -m "update $(date '+%Y-%m-%d %H:%M')" || { echo "변경사항 없음"; exit 0; }
git push
echo "→ https://hanq-moreh.github.io/deployment-doc-builder/"
