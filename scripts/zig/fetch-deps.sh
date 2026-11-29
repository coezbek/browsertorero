#!/usr/bin/env bash
# Downloads the third-party sources for the Zig build into out/zig/deps, at the versions the
# vcpkg baseline in vcpkg-configuration.json resolves to, so both builds compile the same code.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
deps="$root/out/zig/deps"
mkdir -p "$deps"
cd "$deps"

fetch() {   # name url [strip-components]
    local name=$1 url=$2 strip=${3:-1}
    [ -d "$name" ] && return
    echo "fetching $name"
    mkdir -p "$name.tmp"
    curl -fsSL "$url" | tar xz -C "$name.tmp" --strip-components="$strip"
    mv "$name.tmp" "$name"
}

fetch nlohmann-json https://github.com/nlohmann/json/archive/refs/tags/v3.12.0.tar.gz
fetch simpleini     https://github.com/brofield/simpleini/archive/refs/tags/v4.26.tar.gz
fetch fkyaml        https://github.com/fktn-k/fkYAML/archive/refs/tags/v0.4.3.tar.gz
fetch magic-enum    https://github.com/Neargye/magic_enum/archive/refs/tags/v0.9.8.tar.gz
fetch csv2          https://github.com/p-ranav/csv2/archive/a20992f7a1b75215609037c4cc66f690e8691aab.tar.gz
fetch tinyxml2      https://github.com/leethomason/tinyxml2/archive/refs/tags/11.0.0.tar.gz
fetch lua           https://www.lua.org/ftp/lua-5.5.0.tar.gz
fetch sqlite3       https://sqlite.org/2026/sqlite-autoconf-3530400.tar.gz
fetch gtest         https://github.com/google/googletest/archive/refs/tags/v1.17.0.tar.gz
echo "deps ready in $deps"
