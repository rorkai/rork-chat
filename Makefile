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
TYPOS := mise exec -- typos
BENCHMARK_PROJECT := ios/Benchmark/Benchmark.xcodeproj
BENCHMARK_DATA := .build/benchmark
DEMO_PROJECT := ios/Demo/Demo.xcodeproj
DEMO_DATA := .build/demo
DEMO_APP := $(DEMO_DATA)/Build/Products/Release-iphonesimulator/RorkChatDemo.app
SIMULATOR ?= $(NEWEST_IPHONE)

.PHONY: setup format lint check-message check-commits test-check-swift build test docs check-rust check benchmark-build demo-build demo

setup:
	mise install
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
	$(TYPOS) --config "$(ROOT)/.typos.toml" "$(ROOT)"

check-message:
	$(XTASK) commit-message "$(MESSAGE)"
	sed '/^# -\{24\} >8 -\{24\}$$/,$$d' "$(MESSAGE)" | git stripspace --strip-comments | $(TYPOS) --config .typos.toml -

check-commits:
	$(XTASK) commits $(REVISIONS)
	git log --format=%B $(REVISIONS) | $(TYPOS) --config .typos.toml -

test-check-swift:
	$(SWIFT) test --package-path "$(CHECK_SWIFT_PACKAGE)"

build:
	xcodebuild build -quiet -scheme $(SCHEME) -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_DATA) $(WARNINGS_AS_ERRORS)

test:
	xcodebuild test -quiet -scheme $(SCHEME) -destination '$(DESTINATION)' -derivedDataPath $(DERIVED_DATA) $(WARNINGS_AS_ERRORS)

benchmark-build:
	xcodebuild build -quiet -project $(BENCHMARK_PROJECT) -scheme RorkChatBenchmark -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath $(BENCHMARK_DATA)

demo-build:
	xcodebuild build -quiet -project $(DEMO_PROJECT) -scheme RorkChatDemo -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DEMO_DATA)

demo: demo-build
	xcrun simctl bootstatus $(SIMULATOR) -b
	xcrun simctl install $(SIMULATOR) $(DEMO_APP)
	xcrun simctl launch --terminate-running-process $(SIMULATOR) com.example.RorkChatDemo

docs:
	xcodebuild docbuild -quiet -scheme $(SCHEME) -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_DATA) $(WARNINGS_AS_ERRORS) OTHER_DOCC_FLAGS=--warnings-as-errors

check-rust:
	$(CARGO) fmt --all --check
	$(CARGO) clippy --workspace --all-targets --locked -- -D warnings
	$(CARGO) test --workspace --locked

check: lint check-rust test-check-swift test benchmark-build demo-build docs
