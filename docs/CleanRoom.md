# Clean room and privacy

## The code is ours

rork-chat is written from scratch. Its source, tests, fixtures and documentation are original work, licensed under the Apache License 2.0.

You may study other projects to learn how a chat transcript should behave, which cases break one and how fast one can be. That includes ChatLayout, MessageKit and exyte/Chat, which are under the MIT license (2026-12-13). It also includes Apple's frameworks and their documentation, and the way chat apps behave on a device. Running another transcript through the same scenario and comparing what each shows is a good way to check behavior.

You may not copy, port or translate another project's source into this repository, in whole or in pieces, except through the dedicated pull request described below. Renaming identifiers or reordering lines does not make copied code original. The same holds for comments, documentation and test fixtures. When you learned a behavior from another project, write the code from the behavior, and say in the pull request where the behavior came from.

The maintainers' own open-source projects are not another project in this sense. The repository checks in `xtask` and `ios/CheckSwift` are shared with rork-markdown, which the same maintainers publish under the same license. A fix to the checks in one repository goes to the other as well.

A dependency is used through its public API, never copied. [Engineering.md](Engineering.md#dependencies) says which dependencies are allowed.

## Source you must not read

Some projects publish their source under a license that forbids using it to build a library like this one. Stream's chat SDKs for iOS and Android are such projects. Their Source Code License Agreement is not an open-source license. It forbids using the software, or information derived from it, to build a complete or partial functional alternative to Stream's products, and that includes writing its specifications or documentation (2026-12-13). Do not open the source, samples or pull requests of those SDKs while you work on this library, and do not take behavior, test cases or ideas from them. Before you study any other project, check that its license allows that.

## Adapting code under its license

The only exception to writing from scratch is a dedicated pull request that a maintainer approves before the work starts. It adapts the code under its license and holds nothing else. Its description says what was adapted and why writing it from scratch was worse. Source files carry no license headers, so the project's copyright and license notice go into a `NOTICE` file at the repository root, with the project's name, link and version and the files that hold the adapted code.

Data has licenses too. Sample text, images and other content copied into the repository keep their license and need a `NOTICE` entry, so prefer writing your own.

## Nothing internal

The repository is public, and so is everything attached to it. Code, tests, examples, fixtures, documentation, the demo app, commit messages, pull requests, issues and review replies never contain any of these.

- The names or descriptions of the maintainers' internal products, services, vendors, infrastructure, stack or tools.
- The names of people, customers or companies who reported or ran into a problem.
- Private conversations, thread IDs, tickets, dashboards or analytics, or links to them.
- User data of any kind, including chat transcripts, model replies and documents, even with names removed.
- Local paths, machine names, regions, credentials or tokens.
- The maintainers' history, such as earlier projects, incidents and decisions.

The maintainers' own closed-source code counts as internal too, so none of it is copied here, even where the same people wrote it. The company that maintains the library appears only as part of the package name.

Describe a bug through the library. Give the scenario that triggers it, the iOS version, the device, the text size and the layout direction, and leave out the app where it showed up. "With the keyboard up, loading 50 older rows moves the visible text by 12 pt on an iPhone 17 simulator with iOS 26.5" is a complete bug report.

Fixtures and demo content are neutral. Write them yourself, or use text that is in the public domain or under a license recorded in `NOTICE`. When a bug came from a real conversation, write a synthetic one with the same structure, row heights and scripts. Keep samples free of politics, religion, brands and anything a reader could take as a statement by the maintainers. Examples and test data use invented names such as `example.com` and Acme in place of a real product, service or company, and never draw on the maintainers' history.

No tool checks for internal content. Authors keep it out and search what they are about to publish before every push, and the [review guidelines](../AGENTS.md#review-guidelines) ask every review to flag it as a P1.
