export PATH := $(PATH):$(CURDIR)/.tools/bin
.DEFAULT_GOAL := check

.PHONY: setup syntax build test check demo icon stress replay

# Optional maintainer step. Normal builds use the checked-in texture.
icon:
	@magick art/guide.png -resize 128x128 -flip -alpha set -define dds:compression=dxt5 -define dds:mipmaps=7 DXT5:- | python3 tools/ktex.py

setup:
	@sh tools/setup.sh

syntax: setup
	@find src tests tools -type f -name '*.lua' -exec luac5.1 -p {} +

build: syntax
	@python3 tools/package.py

test: build
	@lua5.1 tests/guide.lua
	@lua5.1 tests/opening.lua
	@lua5.1 tests/nearby.lua
	@lua5.1 tests/kitchen.lua
	@lua5.1 tests/craft.lua
	@lua5.1 tests/production.lua
	@lua5.1 tests/catalog.lua
	@lua5.1 tests/navigator.lua
	@lua5.1 tests/planner.lua
	@lua5.1 tests/layout.lua
	@python3 tests/packages.py

check: test

stress: setup
	@lua5.1 tests/layout.lua 160

replay: setup
	@python3 tools/replay.py
	@if command -v node >/dev/null 2>&1; then node tests/browser.cjs; fi

demo: setup
	@lua5.1 tools/demo.lua
