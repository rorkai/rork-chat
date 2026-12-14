<div align="center">

# rork-chat

<p><strong>A native chat transcript for streaming AI replies.</strong><br>
For apps whose replies grow a few characters at a time.</p>

[![CI](https://img.shields.io/github/actions/workflow/status/rorkai/rork-chat/ci.yml?branch=main&label=CI&style=flat)](https://github.com/rorkai/rork-chat/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat)](LICENSE)
[![iOS](https://img.shields.io/badge/iOS-26%2B-000000?style=flat)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-6-F05138?style=flat)](Package.swift)

[Overview](#overview) · [Status](#status) · [Goals](#what-its-built-for) · [Requirements](#requirements) · [Contributing](#contributing)

</div>

## Overview

An AI chat shows replies that grow many times a second and mix text with tool steps, plans, images and cards of the app's own. The transcript that holds them has to open at the newest message and follow a reply while the reader is at the bottom. While the reader is scrolled up, it has to keep everything still, even when rows above change height or older messages load at the top.

rork-chat is that transcript, written from scratch for iOS, with Android planned. It is a `UICollectionView` with its own layout and its own sizing, under a SwiftUI API and a UIKit API. Rows come from the app as SwiftUI or UIKit views, and Markdown rows can use [rork-markdown](https://github.com/rorkai/rork-markdown).

## Status

The library is in early development, and nothing is released yet. The repository holds its rules, checks and CI, and an empty package.

## What it's built for

These are the goals the design works toward. None of them ships yet.

- **Opens at the newest message.** The first frame shows the newest row in its final place, however long the history is.
- **Keeps the reader's place.** Older messages that load at the top and rows above that change height never move what the reader sees.
- **Follows a streaming reply.** While the reader is at the bottom, the transcript stays at the bottom as the reply grows.
- **Any kind of row.** Markdown, images, tool steps, plans and any SwiftUI or UIKit view the app supplies.
- **Smooth at 120 Hz.** Long transcripts with rows many screens tall scroll without dropped frames.
- **Native behavior.** VoiceOver, Dynamic Type, right-to-left layout and the keyboard work as they do in the system's own apps.

## Requirements

- iOS 26 or later
- Xcode 26 or later

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you open an issue or a pull request.

## Security

Report a security problem privately, as [SECURITY.md](SECURITY.md) explains.

## License

rork-chat is available under the Apache License 2.0. See [LICENSE](LICENSE) for the full text.
