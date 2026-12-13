# Testing

## Prove the change on its real surface

A change is proven by running it where people meet it, before its pull request opens. Unit tests you wrote are not that run.

- A change to how something looks or behaves runs in the demo app on a simulator. The pull request shows a screenshot or a recording of each changed state.
- A change to scrolling, sizing or keeping the reader's place runs the probe. [The probe](#the-probe) checks every committed frame.
- A change that claims a speedup, or touches code that runs for every streamed update or scrolled frame, runs the benchmark before and after.
- A change to tooling, configuration or documentation is proven by running it. A new or changed check adds a sample it rejects and a sample it accepts to its tests, which `make check-rust` runs for the `xtask` crate and `make test-check-swift` runs for `ios/CheckSwift`, so the pull request does not need to paste their output.

The demo app, the probe and the benchmark are built along with the library. Until a surface exists, the pull request says what stood in for it.

Run on iOS 26, the oldest supported version, and on the newest version that CI tests. Scrolling and layout differ between iOS releases, and a fix verified on one can fail on the other.

## When a test earns its place

Add a test when it fails without your change, such as a regression test for a bug you fixed, or when it covers logic with branches or state that nobody can check by reading it. Do not add a test for coverage, to mirror a neighboring file, or because a review bot asked for one. A test that cannot fail for a reason someone could ship costs time on every run and protects nothing.

Swift tests use Swift Testing. Every test is deterministic. A test never waits for a fixed time. Inject the clock or the queue that the code uses instead. A test's name states the behavior it protects, such as `@Test("Loading older rows keeps the top visible row at the same screen position")`.

## Test categories

A change that touches one of the areas below adds to the tests of its category, on the surface named for it.

| Category | What the test does | Surface |
| --- | --- | --- |
| Row positions | Checks each row's position and the shift that each insert, removal and height change reports | Unit test |
| Following and reading | Replays scripted drags, flings, loads, growth and returns to the bottom on an injected clock, and checks the state and the content offset after each step | Unit test |
| Updates | Sorts changes into loads at the top, appends and general changes, and checks that each lands as one batch update | Unit test |
| Steadiness | Records the anchor row's screen position in every committed frame while rows load, grow and change height | Probe |
| Sizing | Compares each visible cell's height with its content's height in every committed frame while rows stream | Probe |
| Keyboard | Shows, hides and interactively dismisses the keyboard while following and while reading | Probe and recording |
| Scrolling | Scrolls through 10,000 rows and measures hitches and the main thread's busy time | Benchmark |
| Memory | Scrolls through 10,000 rows twice and compares the footprint before and after | Benchmark |
| Accessibility | Runs the accessibility audit and checks VoiceOver order and focus while rows stream and load, at the largest text size and in right to left | Simulator test and recording |

Fixtures live in a `Fixtures` directory next to the tests that read them. Fixtures that tests in more than one language read, such as scripted scrolling scenarios, live in `fixtures/` at the root. Git stores everything under either kind of directory byte for byte, and the prose check skips those files because they are input, not prose.

## The demo app

The demo app in `ios/Demo` shows the transcript the way an app uses the package. `make demo` builds it in Release and opens it on the newest iPhone simulator or on `SIMULATOR`. Each kind of chat that the library supports gets a scenario in it. Its sample messages are invented, and their links point only to example.com.

## The probe

Whether the reader's place holds is checked frame by frame, not by timing. The probe runs scenarios inside the benchmark app. After each Core Animation commit, it records the anchor row's screen position, each visible cell's height next to its content's height, the gap at the bottom while following, and the scroll view's state. It checks the budgets in [Engineering.md](Engineering.md#performance) that concern the reader's place. Its checks are invariants such as "moved zero pixels" and "still decelerating", so they hold wherever a fling happens to land and do not flake. Gesture scenarios use XCUITest swipes with a velocity in CI.

## Benchmarks

Performance numbers in a pull request come from a benchmark, measured this way.

- Build in the Release configuration, and run on the same named device or simulator and iOS version before and after the change.
- Alternate the before and after builds instead of running one after the other. Run at least five pairs and report the median and the range.
- Measure on an otherwise idle machine, and say so in the pull request when the machine was busy.

A timing from a simulator compares two versions of the code. It says nothing about how fast a phone is, so name the hardware with every number. A simulator runs at 60 Hz, so only a device checks the 120 Hz budgets. The benchmark app's `Info.plist` sets `CADisableMinimumFrameDurationOnPhone`. Xcode drops that key when it comes from a build setting, and the display link on a device then stays at 60 Hz (2026-12-12).

The benchmark app in `ios/Benchmark` compiles the library's sources into a module of its own with the same package name. It can therefore call declarations with `package` access, which apps cannot reach. Each result gives the hitch time in milliseconds per second of the run, the longest gap between two frames, and the longest time the main thread stayed busy before its run loop slept again, as wall time and as the CPU time of the main thread. It also gives the library's own CPU time per frame and the app's physical footprint. A frame counts as a hitch when it arrives more than one and a half frame durations after the one before it.
