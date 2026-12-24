#!/bin/bash
# update.sh VERSION: point the formula at a release of zesty-fault-proxy, and check it in a throwaway Homebrew.
set -euo pipefail
cd "$(dirname "$0")"
version="${1:-}" version="${version#v}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "usage: ./update.sh 0.6.0" >&2; exit 2; }
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp:?}"' EXIT

cp Formula/zesty-fault-proxy.rb "$tmp/new.rb"
for target in aarch64-apple-darwin x86_64-unknown-linux-gnu; do
  file="zesty-fault-proxy-v$version-$target.tar.gz"
  url="https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v$version/$file"
  read -r sum name < <(curl -fsSL --retry 2 "$url.sha256") || { echo "no $url.sha256" >&2; exit 1; }
  [[ "$sum" =~ ^[0-9a-f]{64}$ && "$name" == "$file" ]] || { echo "$url.sha256 is not the sum of $file" >&2; exit 1; }
  # The sum stands on the line after its address.
  sed -E -e "/-$target\\.tar\\.gz\"/{" -e "s#url \".*\"#url \"$url\"#" -e n -e "s#sha256 \".*\"#sha256 \"$sum\"#" -e '}' "$tmp/new.rb" > "$tmp/next.rb"
  [[ "$(<"$tmp/next.rb")" == *"url \"$url\""$'\n'"      sha256 \"$sum\""* ]] || { echo "the formula has no place for $target" >&2; exit 1; }
  mv "$tmp/next.rb" "$tmp/new.rb"
done

# A Homebrew of its own, with its own home and cache: yours is neither read nor changed.
git clone -q --depth 1 https://github.com/Homebrew/brew "$tmp/brew"
tap="$tmp/brew/Library/Taps/spicy-walrus/homebrew-tap"
mkdir -p "$tap/Formula" "$tmp/home"
cp "$tmp/new.rb" "$tap/Formula/zesty-fault-proxy.rb"
cp formula_renames.json "$tap/"
git -C "$tap" init -q
own_brew() {
  env -i HOME="$tmp/home" PATH=/usr/bin:/bin:/usr/sbin:/sbin TMPDIR="$tmp" HOMEBREW_CACHE="$tmp/cache" HOMEBREW_LOGS="$tmp/logs" HOMEBREW_TEMP="$tmp" \
    HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1 "$tmp/brew/bin/brew" "$@"
}
own_brew trust --formula spicy-walrus/tap/zesty-fault-proxy # its own list of trusted taps, in its own home
own_brew style spicy-walrus/tap/zesty-fault-proxy
own_brew audit --strict --online spicy-walrus/tap/zesty-fault-proxy

cp "$tmp/new.rb" Formula/zesty-fault-proxy.rb
echo "Formula/zesty-fault-proxy.rb is at $version. Look at it with: git diff"
