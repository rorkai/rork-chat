# Security

rork-chat shows messages that often come from people or language models that the host app does not control, so it treats every row's content and every update as untrusted input.

## Reporting a vulnerability

Report a vulnerability privately through GitHub. Open the Security tab of the repository and choose "Report a vulnerability". Do not open a public issue.

Include the smallest scenario that shows the problem, the iOS version and device, and what happens. The maintainers reply in the advisory, agree on a fix and a disclosure date with you there, and credit you unless you ask them not to.

## What counts as a vulnerability

- A sequence of updates that crashes or hangs the app, or makes time or memory grow much faster than the number of rows.
- Anything that the library opens, loads or sends anywhere without the host app's decision.
- Content from one row or transcript that shows up in another.

If a transcript looks or scrolls wrong, that is a bug, not a vulnerability. Report it as an issue.

## Supported versions

The library has no release yet. Fixes land on `main`.
