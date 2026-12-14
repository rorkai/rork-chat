# Contributing

Thank you for helping. The library is in early development, so open an issue before a large change and describe what you want to change and why. A small fix can go straight to a pull request.

## Set up

You need a Mac with Xcode 27.2 and an iOS 26 or later simulator runtime. CI lints with Xcode 27.2. swift-format ships with Xcode and its output can change between versions, so format with the same Xcode.

The spelling check runs typos, which comes from [mise](https://mise.jdx.dev). `mise.toml` names its version, and `mise.lock` records the checksum of each download. Install mise 2026.11.14 or later. If you change `mise.toml`, run `mise lock` and commit both files.

The checks of commit messages, pull requests, Markdown prose and Rust comments live in the `xtask` crate and run as `cargo xtask <command>`. They need rustup. The first time Cargo runs, rustup installs the toolchain that `rust-toolchain.toml` pins. The checks of Swift comments and documentation live in the Swift package in `ios/CheckSwift`, because they parse Swift with swift-syntax.

Clone the repository, read `mise.toml`, and run `make setup` once. It installs the tools that `mise.toml` lists, then builds the checks and sets Git's `core.hooksPath` to `.githooks`. From then on, every commit lints the files as they are staged, not as they are in the working tree, and checks the commit message. Every push checks the message of each commit it sends, because a message cannot change after the push without a force-push.

| Command | What it does |
| --- | --- |
| `make format` | Formats the Swift sources in place. |
| `make lint` | Runs swift-format, then checks comments and documentation in Swift and Rust, Markdown prose and spelling. |
| `make check-commits` | Checks the message and its spelling for each commit on the branch that is not on `main`. |
| `make test-check-swift` | Runs the tests of the Swift checks in `ios/CheckSwift`. |
| `make check-rust` | Checks the formatting of the `xtask` crate and runs Clippy and its tests. |
| `make build` | Builds the package for the iOS simulator. |
| `make test` | Runs the tests on the newest iPhone simulator, or on the one `DESTINATION` names. |
| `make docs` | Builds the DocC documentation and fails on any warning. |
| `make demo` | Builds the demo app in Release and opens it on the newest iPhone simulator, or on `SIMULATOR`. |
| `make demo-build` | Builds the demo app in Release for the iOS simulator. |
| `make benchmark-build` | Builds the benchmark app in Release for the iOS simulator. |
| `make check` | Runs `lint`, `check-rust`, `test-check-swift`, `test`, `benchmark-build`, `demo-build` and `docs`. CI runs the same steps and also checks the pull request's title, description and commits. |

The Makefile runs Swift through `xcrun`. A standalone toolchain earlier on `PATH`, such as one installed by swiftly, fails to build against Xcode's SDK (2026-12-09).

## Commits

A commit subject follows [Conventional Commits](https://www.conventionalcommits.org). It starts with one of the types `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `style` or `test`, and a scope in parentheses is optional. The subject has at most 72 characters and no full stop at the end.

The subject says what is different after the commit, with the number that measures it when there is one. `perf: loading 100 older rows takes 0.4 ms instead of 3 ms` tells a reader more than `perf: cache row offsets`. The body explains why the change is needed and what you rejected, in plain sentences wrapped at 72 columns, as [docs/Writing.md](docs/Writing.md) describes.

A maintainer merges a pull request with a merge commit, so every commit on the branch lands in `main` as it is. Each one stands on its own, with a subject that follows these rules, a body that explains why, and nothing internal, as [docs/CleanRoom.md](docs/CleanRoom.md#nothing-internal) describes.

The `commit-msg` hook checks the subject and the prose. The `pre-push` hook and CI check every commit of a pull request the same way. Never skip a hook with `--no-verify`. If a hook is wrong, fix it in its own pull request.

## Pull requests

A pull request holds one change that a reviewer can understand in one sitting. A change to agent guidance or tooling does not ride along with a change to the library.

The title follows the commit subject rules, because it becomes the subject of the merge commit on `main`.

The description opens with a summary of one or two plain sentences and at most 40 words that says what the pull request does, with the number that measures it when there is one. The summary has no heading, label or bold, so it stands alone for someone skimming the list of pull requests. Three sections follow under the headings Problem, Solution and Verification, in that order, and an optional Notes section may close the description. It has no other headings and no bold run-in labels.

- Problem says what went wrong or was missing, and for whom. Link where it showed up, and say enough that the text stands without the link.
- Solution says what changed and why it is done this way, starting with what changes for apps that use the library. Name the alternative you rejected when a reviewer needs it to decide.
- Verification says where the change was checked and what was seen, with its numbers, as [docs/Testing.md](docs/Testing.md) describes. It never lists where the change was not checked. Screenshots and recordings go here, and quoted output keeps only the lines that prove the point, in a code block.
- Notes holds follow-up pull requests and the known limits of the change, such as an input it does not handle, in one sentence each. Leave the heading out when there is nothing to note.

The description never asks the reader to act. It holds no request to review or merge and nothing about who decided on the change. A finding you declined in review gets its reason in the review thread, and a gap that a review found in one of the checks goes in an issue that names the check.

Write plain sentences. Use a list only for parallel items, at most three to a section, and a table only for data with columns, such as before and after screenshots or benchmark numbers. Do not fold text away in a `<details>` block. Each section needs text a reader can see, so a section that holds only an HTML comment or an empty code block fails the check. A small change keeps every required section and may give each one a single sentence.

Keep the description to 200 words and its code blocks to 20 lines in total. Code blocks, pictures, table markup and link targets do not count as words. Most descriptions need half that. Leave out the steps you tried along the way, the file-by-file walk through the diff and anything else the reader would not miss. The template in `.github/pull_request_template.md` has this shape.

```md
Loading 100 older rows takes 0.4 ms of library work instead of 3 ms on an iPhone 17 simulator with iOS 26.5.

## Problem

Loading older rows recomputed the position of every row in the transcript, so a load into 10,000 rows took 3 ms and dropped a frame during a fling.

## Solution

A load now shifts the stored positions once instead of computing each one again. Where rows appear on screen does not change.

## Verification

The benchmark loaded 100 rows into 10,000 in five alternating pairs of runs, with a median of 3 ms before and 0.4 ms after. The probe still shows the visible rows moving 0 pt.

## Notes

Removing rows still recomputes every position, and a follow-up pull request shifts them as well.
```

A change to how something looks or scrolls carries screenshots or a recording of each changed state, in light and dark appearance and at a large text size. A performance claim carries before and after numbers from the benchmark.

CI runs the same check on every pull request. A pull request that a bot opens skips the check. Run the check before you push.

```sh
cargo xtask pull-request --title "<title>" --body-file <file>
```

## Review

CI runs on every pull request and every push to `main`. Before a pull request is ready, Codex reviews the branch locally against the [review guidelines](AGENTS.md#review-guidelines) in `AGENTS.md`, as the [pull-request](.agents/skills/pull-request/SKILL.md) skill describes. Every finding gets a fix or a reason, in one or two sentences, and so does every comment a person leaves on the pull request. Fix findings in new commits and push them. Once review starts, never amend, rebase or force-push the branch, so that reviewers can see what changed since they last looked.

Once a pull request goes to final review, its scope is frozen. Only its own CI failures, review findings on its own change and merge conflicts go into it. A better idea or an adjacent bug becomes a separate pull request that lands after it.

A maintainer merges the pull request with a merge commit, which takes the pull request's title and description. The commits on the branch land in `main` unchanged.

## License

By contributing, you agree that your contribution is licensed under the Apache License 2.0, as section 5 of the [license](LICENSE) states.
