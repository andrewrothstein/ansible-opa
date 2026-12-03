#!/usr/bin/env sh
set -e
MIRROR=https://github.com/open-policy-agent/opa/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local os="$2"
    local arch="$3"
    local suffix="${4:-}"
    local platform="${os}_${arch}"
    local file="opa_${os}_${arch}${suffix}"
    local url="$MIRROR/$ver/$file.sha256"
    local lfile="$DIR/$ver-$file.sha256"
    local sum

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(awk 'NR==1 {print $1}' "$lfile")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: no valid sha256 for $file in $url" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver="$1"
    printf "  %s:\n" "$ver"
    dl "$ver" linux amd64
    dl "$ver" linux amd64_static
    dl "$ver" linux arm64_static
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64_static
    dl "$ver" windows amd64 .exe
}

for v in "${@:-v1.23.0}"; do
    dl_ver "$v"
done
