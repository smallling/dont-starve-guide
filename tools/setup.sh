#!/bin/sh
# Prefer an existing Lua 5.1, otherwise build an interpreter locally without sudo.
set -eu
cd "$(dirname "$0")/.."
for tool in make python3; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done
python3 -c 'import sys, zipfile; assert sys.version_info >= (3, 8), "Python 3.8+ required"'
if command -v lua5.1 >/dev/null && command -v luac5.1 >/dev/null; then
    lua5.1 -v
    exit 0
fi
if [ -x .tools/bin/lua5.1 ] && [ -x .tools/bin/luac5.1 ]; then
    .tools/bin/lua5.1 -v
    exit 0
fi
for tool in curl cc ar tar sha256sum; do
    command -v "$tool" >/dev/null || { echo "Install Lua 5.1 or provide $tool" >&2; exit 1; }
done
mkdir -p .tools/bin
build=$(mktemp -d "$PWD/.tools/lua.XXXXXX")
trap 'rm -rf "$build"' EXIT
(
    cd "$build"
    curl -fsSL --retry 3 --max-time 90 --proto '=https' \
        https://www.lua.org/ftp/lua-5.1.5.tar.gz -o lua.tar.gz
    echo '2640fc56a795f29d28ef15e13c34a47e223960b0240e8cb0a82d9b0738695333  lua.tar.gz' | sha256sum -c -
    tar -xzf lua.tar.gz
    make -s -C lua-5.1.5/src all CC=cc 'MYCFLAGS=-DLUA_USE_POSIX'
    install -m 755 lua-5.1.5/src/lua ../bin/lua5.1
    install -m 755 lua-5.1.5/src/luac ../bin/luac5.1
)
.tools/bin/lua5.1 -v
