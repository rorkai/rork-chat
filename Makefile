SWIFT := xcrun swift
SWIFT_FORMAT := xcrun swift-format
CHECK_SWIFT_PACKAGE ?= ios/CheckSwift
CHECK_SWIFT_BUILD ?= $(CHECK_SWIFT_PACKAGE)/.build
CHECK_SWIFT = $(SWIFT) run --quiet --package-path "$(CHECK_SWIFT_PACKAGE)" --scratch-path "$(CHECK_SWIFT_BUILD)" check-swift
SWIFT_SOURCES := Package.swift ios
SCHEME := rork-chat
DERIVED_DATA := .build/xcode
WARNINGS_AS_ERRORS := SWIFT_TREAT_WARNINGS_AS_ERRORS=YES
NEWEST_IPHONE = $(shell xcrun simctl list devices available iPhone | grep -Eo '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}' | tail -1)
DESTINATION ?= platform=iOS Simulator,id=$(NEWEST_IPHONE)
ROOT ?= .
REVISIONS ?= origin/main..HEAD
CARGO := cargo
XTASK_MANIFEST ?= Cargo.toml
XTASK = $(CARGO) run --quiet --locked --manifest-path "$(XTASK_MANIFEST)" --package xtask --

.PHONY: setup format lint check-message check-commits test-check-swift build test docs check-rust check

setup:
	$(SWIFT) build --package-path "$(CHECK_SWIFT_PACKAGE)"
	$(CARGO) build --locked --package xtask
	git config core.hooksPath .githooks

format:
	$(SWIFT_FORMAT) format --in-place --recursive --parallel $(SWIFT_SOURCES)

lint:
	cd "$(ROOT)" && $(SWIFT_FORMAT) lint --strict --recursive --parallel $(SWIFT_SOURCES)
	@documentation=$$(mktemp) && trap 'rm -f "$$documentation"' EXIT; \
	$(CHECK_SWIFT) --root "$(ROOT)" --documentation "$$documentation"; swift=$$?; \
	$(XTASK) doc-comments "$$documentation" && exit $$swift
	$(XTASK) rust-source --root "$(ROOT)"
	$(XTASK) markdown --root "$(ROOT)"

check-message:
	$(XTASK) commit-message "$(MESSAGE)"

check-commits:
	$(XTASK) commits $(REVISIONS)

test-check-swift:
	$(SWIFT) test --package-path "$(CHECK_SWIFT_PACKAGE)"

build:
	xcodebuild build -quiet -scheme $(SCHEME) -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_DATA) $(WARNINGS_AS_ERRORS)

test:
	xcodebuild test -quiet -scheme $(SCHEME) -destination '$(DESTINATION)' -derivedDataPath $(DERIVED_DATA) $(WARNINGS_AS_ERRORS)

docs:
	xcodebuild docbuild -quiet -scheme $(SCHEME) -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_DATA) $(WARNINGS_AS_ERRORS) OTHER_DOCC_FLAGS=--warnings-as-errors

check-rust:
	$(CARGO) fmt --all --check
	$(CARGO) clippy --workspace --all-targets --locked -- -D warnings
	$(CARGO) test --workspace --locked

check: lint check-rust test-check-swift test docs
