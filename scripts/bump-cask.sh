#!/usr/bin/env bash
# Sync Casks/antibrow.rb with the latest published AntiBrow release.
#
# Source of truth is latest-mac.yml, the electron-builder manifest the app's own
# updater reads. It carries the version and, for each artifact, both a sha512 and a
# sha256, so a bump normally needs no download at all.
#
# Upstream ships one DMG per architecture (AntiBrow-<version>-arm64.dmg and
# -x64.dmg), so the cask carries two hashes and both have to be rewritten together.
#
# If a future manifest ever omits a DMG's sha256, the script falls back to
# downloading that DMG, checking it against the manifest's sha512, and hashing it.
#
# Usage:
#   ./scripts/bump-cask.sh            # check and update
#   ./scripts/bump-cask.sh --check    # check only, do not touch files
#                                     # exit 0 = up to date, 10 = update available
#
# Under GitHub Actions it writes updated / version / previous to $GITHUB_OUTPUT.
# Runs on both macOS and Linux.
set -euo pipefail

DL_BASE="https://download.antibrow.com/desktop"
FEED="${ANTIBROW_FEED:-${DL_BASE}/latest-mac.yml}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CASK="${ROOT}/Casks/antibrow.rb"

check_only=0
[[ "${1:-}" == "--check" ]] && check_only=1

# Must return 0 when run locally (no GITHUB_OUTPUT), otherwise set -e kills us here.
emit() {
  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then printf '%s\n' "$1" >>"${GITHUB_OUTPUT}"; fi
  return 0
}

# Pull one field out of a single DMG's entry in the manifest.
#   $1 = filename suffix identifying the entry (arm64 / x64), $2 = field name
#
# Scoping to that entry matters. The manifest repeats sha512/sha256 at the top level
# for whatever `path:` points at, which is a .zip, and those lines sit after the DMG
# entries in the file. A naive "first sha256 after a dmg url" would silently pick up
# the .zip's hash whenever a DMG entry lacked the field, producing a cask that fails
# to install. Returning nothing is the correct answer there.
dmg_field() {
  awk -v want="-$1.dmg" -v key="$2" '
    /^  - url:/ { indmg = index($0, want) && substr($0, length($0) - length(want) + 1) == want; next }
    /^[^ ]/     { indmg = 0 }
    indmg && $1 == key":" { gsub(/\r/, "", $2); print $2; exit }
  '
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1
  then
    sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

# electron-builder publishes sha512 as base64 of the raw digest, not as hex.
sha512_b64_of() {
  if command -v sha512sum >/dev/null 2>&1
  then
    sha512sum "$1" | cut -d' ' -f1
  else shasum -a 512 "$1" | cut -d' ' -f1; fi | xxd -r -p | base64 | tr -d '\n'
}

feed="$(curl -fsSL --retry 3 --max-time 30 "${FEED}")"
latest="$(printf '%s\n' "${feed}" | awk '$1=="version:"{gsub(/\r/,"",$2); print $2; exit}')"
current="$(awk -F'"' '/^  version /{print $2; exit}' "${CASK}")"

[[ -n "${latest}" ]] || {
  echo "could not parse a version out of the manifest" >&2
  exit 1
}

echo "upstream: ${latest}"
echo "cask:     ${current}"

if [[ "${latest}" == "${current}" ]]
then
  echo "already up to date"
  emit "updated=false"
  exit 0
fi

if ((check_only))
then
  echo "update available: ${current} -> ${latest}"
  emit "updated=true"
  exit 10
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Resolve one architecture's DMG sha256. Progress goes to stderr so the caller can
# capture just the hash.
resolve_sha256() {
  local suffix="$1" sha256 expected512 actual512 url

  sha256="$(printf '%s\n' "${feed}" | dmg_field "${suffix}" sha256)"

  if [[ -n "${sha256}" ]]
  then
    echo "${suffix}: ${sha256} (from the manifest, no download needed)" >&2
    printf '%s\n' "${sha256}"
    return 0
  fi

  echo "manifest has no sha256 for the ${suffix} DMG, falling back to downloading it" >&2
  expected512="$(printf '%s\n' "${feed}" | dmg_field "${suffix}" sha512)"

  url="${DL_BASE}/AntiBrow-${latest}-${suffix}.dmg"
  echo "downloading ${url}" >&2
  curl -fL --retry 3 --no-progress-meter -o "${tmp}/${suffix}.dmg" "${url}"

  if [[ -n "${expected512}" ]]
  then
    actual512="$(sha512_b64_of "${tmp}/${suffix}.dmg")"
    if [[ "${actual512}" != "${expected512}" ]]
    then
      echo "sha512 does not match the manifest, aborting" >&2
      echo "  expected: ${expected512}" >&2
      echo "  actual:   ${actual512}" >&2
      return 1
    fi
    echo "sha512 matches the manifest" >&2
  else
    echo "warning: no ${suffix} DMG sha512 in the manifest either, skipping integrity check" >&2
  fi

  sha256="$(sha256_of "${tmp}/${suffix}.dmg")"
  echo "${suffix}: ${sha256}" >&2
  printf '%s\n' "${sha256}"
}

sha_arm="$(resolve_sha256 arm64)"
sha_intel="$(resolve_sha256 x64)"

# Both stanzas are rewritten together, so a missing hash would otherwise leave one
# of them pointing at the previous release.
if [[ -z "${sha_arm}" || -z "${sha_intel}" ]]
then
  echo "could not resolve a sha256 for both architectures, aborting" >&2
  exit 1
fi

perl -pi \
  -e "s/^  version \"[^\"]*\"\$/  version \"${latest}\"/;" \
  -e "s/^(  sha256 arm:\\s+)\"[^\"]*\"/\${1}\"${sha_arm}\"/;" \
  -e "s/^(\\s+intel:\\s+)\"[^\"]*\"/\${1}\"${sha_intel}\"/;" \
  "${CASK}"

grep -E '^  (version|sha256 arm:)|^         intel: ' "${CASK}"
emit "updated=true"
emit "version=${latest}"
emit "previous=${current}"
