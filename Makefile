# ffmpeg_asset_transformer — common development tasks.
#
# Requires: Dart SDK, Flutter SDK (for the example app), FFmpeg on PATH.

PKG := ffmpeg_asset_transformer
EXAMPLE_DIR := example

.PHONY: help setup analyze format test test-example test-all run clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  %-15s %s\n", $$1, $$2}'

setup: ## Install Dart package dependencies (root + example)
	dart pub get --enforce-lockfile
	cd $(EXAMPLE_DIR) && flutter pub get --enforce-lockfile

analyze: ## Static analysis for the package and the example app
	dart analyze
	cd $(EXAMPLE_DIR) && flutter analyze

format: ## Format Dart sources
	dart format lib test bin
	cd $(EXAMPLE_DIR) && dart format lib test

test: ## Run package tests (dart test)
	dart test -r expanded

test-example: ## Run widget tests in the example app (flutter test)
	cd $(EXAMPLE_DIR) && flutter test -r expanded

test-all: test test-example ## Run the full suite: dart test + flutter test

run: ## Run the CLI transformer on a WAV fixture
	dart run bin/$(PKG).dart \
		--input test/fixtures/ffmpeg_test_tone.wav \
		--output output/tone.mp3 \
		--format mp3 \
		--audio-codec libmp3lame \
		--audio-bitrate 128k