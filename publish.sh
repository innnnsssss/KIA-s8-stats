#!/bin/sh
# kia-s8-stats 배포 스크립트 (저장소가 이미 존재할 때 실행)
# 1) push  2) GitHub Pages 활성화(main / root)  3) https://innnnsssss.github.io/kia-s8-stats/ 200 확인
set -u
REPO="innnnsssss/kia-s8-stats"
SITE="https://innnnsssss.github.io/kia-s8-stats/"
cd "$(dirname "$0")" || exit 1

echo "== 0) 저장소 접근 확인 =="
gh api "repos/$REPO" -q '.full_name, .private' 2>&1 | head -3

echo "== 1) 푸시 =="
git remote remove origin 2>/dev/null
git remote add origin "https://github.com/$REPO.git"
git push -u origin main 2>&1 | tail -5

echo "== 2) Pages 활성화 (main / root) =="
gh api -X POST "repos/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' 2>&1 | head -5

echo "== 3) 상태 =="
gh api "repos/$REPO/pages" -q '.status, .html_url, .source.branch, .source.path' 2>&1 | head -5

echo "== 4) HTTP 확인 (최대 10회 x 20초) =="
i=1
while [ "$i" -le 10 ]; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$SITE")
  echo "  try $i: $code"
  if [ "$code" = "200" ]; then
    echo "OK $SITE"
    curl -s --max-time 20 "$SITE" | head -c 400
    exit 0
  fi
  i=$((i+1))
  sleep 20
done
echo "FAIL 아직 200 아님"
exit 1
