# Engineering

This document holds the standards that every change meets. It records what is settled. How the library is built from these parts is a design decision that lives in the code and its pull requests.

## Language and platform

- The Swift package uses the Swift 6 language mode with complete strict concurrency checking, and every warning is an error. The Makefile makes warnings errors with a build setting, not in `Package.swift`, because Xcode 26.6 suppresses the warnings of a package that an app depends on and fails when the package also makes them errors (2026-12-12). `Package.swift` turns on `ExistentialAny`, `MemberImportVisibility` and `InternalImportsByDefault`.
- iOS 26 is the minimum. Code needs no availability checks for older systems.
- Swift Package Manager builds the package from the `Package.swift` at the root. The library ships no Xcode project. The demo app in `ios/Demo` and the benchmark app in `ios/Benchmark` each have one, because they run as apps on a simulator or a device.
- The repository contains no C, C++ or Objective-C of its own.

## Safety

- Force unwraps, `try!` and implicitly unwrapped optionals are not allowed, and swift-format rejects them. State an invariant with `guard` and handle the failure. Use `preconditionFailure` only for a programming error inside the library, with a message that names the broken assumption.
- No input crashes or hangs the library. Time and memory grow in proportion to the number of rows, however tall each row is. [SECURITY.md](../SECURITY.md) lists what counts as a vulnerability.
- The Rust in `xtask` starts with `#![forbid(unsafe_code)]`.

## Concurrency

- Types that touch UIKit or SwiftUI views are isolated to the main actor. Values that cross between actors are `Sendable`.
- `@unchecked Sendable`, `nonisolated(unsafe)` and `assumeIsolated` need a doc comment on the declaration that states the invariant that makes them safe. They never exist only to silence a diagnostic.
- Work is never ordered with fixed delays such as `Task.sleep` or `asyncAfter`. An order that depends on timing breaks on a busy device, and tests cannot control it. Inject the clock or the queue instead.
- A height measured for an older version of a row never replaces the height of a newer one.

## Layout

The transcript is a `UICollectionView` with a layout of its own. The layout keeps every row's height in its own cache. Its SwiftUI API sits on top of its UIKit API. These rules hold for every change.

- No SwiftUI lazy stack. A `LazyVStack` estimates the heights of rows it has not built and corrects its content offset as the estimates change. Take four rows of 60, 3,000, 60 and 120 pt in a `ScrollView` that starts at the bottom. In a `LazyVStack` they opened on a blank screen on iOS 26.5 and iOS 27 simulators. In an eager `VStack` they opened at the last row (2026-12-13). An eager stack builds every row, so it does not scale to long transcripts either.
- No list flipped upside down. A flipped list reads to VoiceOver from the newest row to the oldest and turns every inset and scroll position upside down.
- No automatic cell self-sizing. On iOS 26.5 and 27.2 simulators, a SwiftUI row in a self-sizing collection view grew by a line every 80 ms. After each of its 40 growths, it showed at its old height for one or two run-loop turns. A layout that took the height from the row's own report in the same turn showed the row at its new height after all 40 (2026-12-13).
- A row reports its height when its content changes, and the layout applies the report in the same run-loop turn. No committed frame shows a row at a height other than its content's.
- If the reader did not cause a change, it never moves what the reader sees. That covers older rows loading at the top, rows above the visible area changing height, a new width or text size, the keyboard and rows removed above.

## Dependencies

Each dependency costs supply chain risk, an API that can break, build time in every app that uses the library, and a license obligation. The library therefore has few, and each one earns its place.

- A new dependency arrives in its own pull request. The description says what it does, why the platform or a small amount of our own code cannot do it, its license, and how it changes build time and binary size.
- Its license is compatible with Apache 2.0, such as MIT, BSD or Apache 2.0. A dependency that only tests use never ships in the library, so it may also use a weak copyleft license such as the Eclipse Public License 2.0.
- Public API never exposes a dependency's types. `InternalImportsByDefault` makes each import internal unless it is marked otherwise.
- The library depends on other packages through a semantic version range, so apps can resolve them next to their own dependencies.
- Tools that only maintainers run live in the `xtask` crate and the `ios/CheckSwift` package, and their lockfiles pin exact versions.
- Command-line tools that the checks run, such as typos, are pinned in `mise.toml`, and `mise.lock` records the checksum of each download. A new tool or version changes both files in one pull request, because CI installs in locked mode and fails on a tool or platform that the lockfile lacks. Rust comes from `rust-toolchain.toml` and Swift from Xcode instead.

`RorkChat` has no dependencies. Support for showing Markdown through rork-markdown belongs in a second product of this package, not in `RorkChat`, so apps that do not show Markdown never fetch it. The checks parse what they read with maintained parsers. The `xtask` crate depends on comrak for Markdown and on the lexer of the Rust compiler, which ra-ap-rustc_lexer publishes, for Rust. The `ios/CheckSwift` package depends on swift-syntax for Swift. None of them ship to apps that use the library.

## Public API

- Names follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/). A call site reads as plain English, and argument labels make the role of each argument clear.
- The public surface stays small. `package` access shares code between modules of this package without making it public.
- The UIKit API can do everything the SwiftUI API can, so an app that uses either gets the same transcript.
- Every public declaration is documented, as [Writing.md](Writing.md#doc-comments) describes.
- Before 1.0, a breaking change is allowed and the pull request says so. From 1.0 on, a breaking change waits for a major version, and each release is compared with the previous one for breaking changes.

## Performance

Language models stream about 300 to 530 characters per second, in updates about 80 ms apart (measured 2026-12). The transcript keeps up on the main thread while the reader scrolls. These budgets apply on an iPhone 17 Pro at 120 Hz in a Release build unless a line says otherwise.

Frames have these budgets.

- No main-thread stall lasts longer than one 8.3 ms frame while rows stream, scroll, load older rows or change height.
- The library's own work in a frame takes at most 0.5 ms at the median and 1.5 ms at the 99th percentile in a transcript of 10,000 rows. That work is taking in an update, comparing row ids, updating row positions and keeping the reader's place. The work of row content, such as evaluating a SwiftUI body or laying out Markdown, is measured separately and reported for each kind of row.
- Hitch time stays under 1 ms per second in every benchmark scenario. No frame takes longer than twice the frame duration while a reply streams at 500 characters per second.
- Measuring rows that are off screen takes at most 2 ms per frame.

The reader's place has these budgets.

- While the reader is scrolled up, the row that anchors their place moves at most one physical pixel between any two committed frames that the reader did not cause. At 3x, a pixel is 0.33 pt. That covers older rows loading in any number, rows above changing height, Dynamic Type and Bold Text changes, the keyboard and rows removed above.
- Older rows that load during a fling leave the fling running. From one frame to the next, the anchor row's step changes by no more than ordinary deceleration changes it. On an iOS 26.5 simulator at 60 Hz, that change was at most 1.67 pt (2026-12-13).
- While the transcript follows a streaming reply without animation, the newest row's bottom sits at the bottom of the visible area within one physical pixel in every committed frame. With an animated follow it arrives within 150 ms of the last growth.
- No committed frame shows a row at a height other than its content's height.
- A transcript opens with the newest row at its final position in its first committed frame, with nothing settling afterwards.

Cost and memory have these budgets.

- Opening a transcript of 10,000 rows costs at most 5 ms of library work beyond measuring the rows of the first screen and one screen more.
- Inserting 100 older rows costs at most 1 ms of library work.
- The library uses at most 100 bytes per row, or 1 MB for 10,000 rows, not counting row content.
- After scrolling through 10,000 rows down and back up twice, the app's physical footprint is within 1 MB of where it started.
- Time and memory grow linearly with the number of rows. Ten times the rows take about ten times as long.
- The `RorkChat` module adds at most 300 KB to a stripped arm64 app.

A pull request that claims a speedup, or touches code that runs for every streamed update or scrolled frame, shows before and after numbers, measured as [Testing.md](Testing.md#benchmarks) describes.

## Accessibility

Every feature works with these settings, and a pull request that changes the transcript says which of them it checked.

- Dynamic Type at every size, from the smallest to the largest accessibility size. Rows measure again and the reader's place holds.
- VoiceOver. Rows read from the oldest to the newest, a streaming reply never moves the element being read, and scrolling with three fingers loads older rows.
- Bold Text, Increase Contrast and Reduce Motion. Scrolls that the library animates, such as following a reply, stop animating when Reduce Motion is on.
- Light and dark appearance, switched while the transcript is on screen.
- Right-to-left layout, with leading and trailing insets and row alignment mirrored.
- Full Keyboard Access and hardware keyboards. The arrow and page keys scroll the transcript.
