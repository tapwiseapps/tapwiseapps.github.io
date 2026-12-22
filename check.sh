#!/bin/zsh
# Checks the Tapwise Apps site (served free by GitHub Pages at tapwiseapps.github.io).
#   site/check.sh          local: no SUPPORT_EMAIL placeholder left, every relative link and image exists
#   site/check.sh --live   also fetches every page from the live site and expects HTTP 200
set -u
cd "${0:A:h}"
BASE=https://tapwiseapps.github.io
fail=0
if grep -rl SUPPORT_EMAIL --include='*.html' .; then echo "  ^ still have the SUPPORT_EMAIL placeholder"; fail=1; fi
for f in **/*.html; do
  for ref in $(grep -oE '(href|src)="[^"#:]+"' $f | cut -d'"' -f2); do
    target="${f:h}/$ref"; [[ $ref == */ ]] && target="${target}index.html"
    [[ -e $target ]] || { echo "$f: broken link $ref"; fail=1; }
  done
done
if [[ ${1:-} == --live ]]; then
  for f in **/index.html; do
    url="$BASE/${f%index.html}"
    code=$(curl -s -o /dev/null -w '%{http_code}' "$url")
    echo "$code $url"; [[ $code == 200 ]] || fail=1
  done
fi
(( fail )) && echo "site: NOT ready" || echo "site: ready"
exit $fail
