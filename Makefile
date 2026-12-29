export PATH := $(PATH):$(CURDIR)/.tools/bin
.DEFAULT_GOAL := check

.PHONY: setup syntax build test check demo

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
	@lua5.1 tests/planner.lua
	@python3 tests/packages.py

check: test

demo: setup
	@lua5.1 tools/demo.lua
