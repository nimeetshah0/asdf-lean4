#!/usr/bin/env bash

set -euo pipefail

GH_REPO="https://github.com/leanprover/lean4"
TOOL_NAME="lean4"

fail() {
  echo -e "asdf-${TOOL_NAME}: $*" >&2
  exit 1
}

curl_opts=(-fsSL)

if [ -n "${GITHUB_API_TOKEN:-}" ]; then
  curl_opts+=(-H "Authorization: token ${GITHUB_API_TOKEN}")
elif [ -n "${GITHUB_TOKEN:-}" ]; then
  curl_opts+=(-H "Authorization: token ${GITHUB_TOKEN}")
fi

sort_versions() {
  awk '{
    v = $0
    if (v ~ /-rc[0-9]+$/) {
      k = v
      sub(/-rc/, ".0.", k)
    } else {
      k = v ".1.0"
    }
    print k, v
  }' | LC_ALL=C sort -t. -k 1,1n -k 2,2n -k 3,3n -k 4,4n -k 5,5n | awk '{print $2}'
}

list_github_tags() {
  git ls-remote --tags --refs "$GH_REPO" |
    awk -F'refs/tags/' 'NF == 2 && $2 ~ /^v4\.[0-9]+\.[0-9]+(-rc[0-9]+)?$/ { sub(/^v/, "", $2); print $2 }'
}

list_all_versions() {
  list_github_tags | sort_versions
}

get_platform() {
  local os arch
  os="$(uname -s)"
  arch="$(uname -m)"

  case "${os}:${arch}" in
    Darwin:arm64 | Darwin:aarch64)
      printf 'darwin_aarch64\n'
      ;;
    Darwin:x86_64 | Darwin:amd64)
      printf 'darwin\n'
      ;;
    Linux:x86_64 | Linux:amd64)
      printf 'linux\n'
      ;;
    Linux:aarch64 | Linux:arm64)
      printf 'linux_aarch64\n'
      ;;
    *)
      fail "Unsupported platform: ${os}/${arch}"
      ;;
  esac
}

download_release() {
  local version="$1"
  local download_path="$2"

  command -v curl >/dev/null 2>&1 || fail "curl is required to download ${TOOL_NAME}"
  command -v unzip >/dev/null 2>&1 || fail "unzip is required to extract ${TOOL_NAME}"

  local platform url archive_file extract_dir extracted_root
  platform="$(get_platform)"
  url="${GH_REPO}/releases/download/v${version}/lean-${version}-${platform}.zip"
  archive_file="${download_path}/lean-${version}-${platform}.zip"
  extract_dir="${download_path}/._extract"

  mkdir -p "$download_path"

  echo "* Downloading ${TOOL_NAME} release ${version} (${platform})..."
  curl "${curl_opts[@]}" -o "$archive_file" "$url" || fail "Could not download ${url}"

  rm -rf "$extract_dir"
  mkdir -p "$extract_dir"
  unzip -q "$archive_file" -d "$extract_dir" || fail "Could not extract ${archive_file}"

  if [ -x "${extract_dir}/lean-${version}-${platform}/bin/lean" ]; then
    extracted_root="${extract_dir}/lean-${version}-${platform}"
  else
    local lean_bin
    lean_bin="$(find "$extract_dir" -maxdepth 3 -type f -name lean -path '*/bin/lean' | head -n 1)"
    [ -n "$lean_bin" ] || fail "Could not locate bin/lean inside ${archive_file}"
    extracted_root="$(cd "$(dirname "$lean_bin")/.." && pwd)"
  fi

  cp -a "${extracted_root}/." "$download_path"
  rm -rf "$extract_dir" "$archive_file"
}

install_version() {
  local install_type="$1"
  local version="$2"
  local install_path="$3"

  if [ "$install_type" != "version" ]; then
    fail "asdf-${TOOL_NAME} supports release installs only"
  fi

  local download_path="${ASDF_DOWNLOAD_PATH:-}"
  local tmp_download_dir=""

  if [ -z "$download_path" ] || [ ! -x "${download_path}/bin/lean" ]; then
    tmp_download_dir="$(mktemp -d)"
    download_path="$tmp_download_dir"
    download_release "$version" "$download_path"
  fi

  (
    mkdir -p "$install_path"
    cp -a "${download_path}/." "$install_path"

    test -x "${install_path}/bin/lean" || fail "Expected executable ${install_path}/bin/lean not found."
    test -x "${install_path}/bin/lake" || fail "Expected executable ${install_path}/bin/lake not found."

    echo "${TOOL_NAME} ${version} installation was successful!"
  ) || {
    local status=$?
    rm -rf "$install_path"
    if [ -n "$tmp_download_dir" ]; then
      rm -rf "$tmp_download_dir"
    fi
    fail "An error occurred while installing ${TOOL_NAME} ${version}."
    exit "$status"
  }

  if [ -n "$tmp_download_dir" ]; then
    rm -rf "$tmp_download_dir"
  fi
}
