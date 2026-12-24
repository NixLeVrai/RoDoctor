# RoDoctor

**A read-only project inspector for Roblox Studio.** Find suspicious Luau patterns, incomplete effects and duplicate assets before a playtest. Select a finding to inspect the object or jump to its source line.

**[Install free on the Roblox Creator Store](https://create.roblox.com/store/asset/78411524645377/RoDoctor)** · [Download RoDoctor.rbxmx](https://raw.githubusercontent.com/NixLeVrai/RoDoctor/main/RoDoctor.rbxmx) · [Rule reference](docs/rules.md) · [Contributing](CONTRIBUTING.md) · [MIT](LICENSE)

## Install

Open the [Creator Store listing](https://create.roblox.com/store/asset/78411524645377/RoDoctor) and choose **Install**. If you already have a local copy, keep only one installation to avoid duplicate toolbars.

### Manual installation

1. Download the raw [plugin file](RoDoctor.rbxmx). If your browser displays XML, save the page as **RoDoctor.rbxmx** without a .txt extension.
2. Open Studio's **Plugins Folder** from the Plugins tools. On Windows the default folder is `%LOCALAPPDATA%\Roblox\Plugins`.
3. Close Studio, put the file in that folder and reopen Studio. Choose **RoDoctor** in Plugins.

Local plugins run with Studio privileges. Review [the source](src) before installing. To update, replace the file while Studio is closed. To uninstall, remove it and restart Studio. Keep only one copy.

## Try it in a minute

In an empty place, add a Folder to Workspace and a Sound inside it. Leave SoundId blank. Select the folder and click **Selection**. Expect **I04 · Missing sound ID**. Click the card to select the Sound. Set its ID, select the folder again and rescan.

| Control | What it does |
| --- | --- |
| Scan place | Checks ten common service trees in edit mode |
| Selection | Checks selected objects and their descendants once, even with overlapping roots |
| All | Cycles through High, Review and Info |
| Search | Matches a literal substring in a rule ID, title or object path |
| JSON | Select all and copy the full report, including filtered-out findings |
| Cancel | Stops at the next checkpoint and keeps the previous results |

The score starts at 100. Each High finding costs 12 points and each Review costs 3. Info costs nothing. Scores stop at zero. Compare the same scope before and after a change. A score of 100 can include Info items and skipped scripts.

## What stays local

RoDoctor reads edit-time source and instance properties on demand. It never runs project scripts, changes project content or makes network requests. Clicking a result changes your selection and can open a script. Reports contain names and paths. Review those before sharing.

Static checks cannot prove a memory leak, determine whether a disabled script runs later, or measure frame time. Use Studio profiling tools for runtime evidence. See [coverage and limitations](docs/rules.md) and [troubleshooting](docs/usage.md).

## Build from source

Use [Rojo 7.7.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1) and the [Luau 0.751 CLI](https://github.com/luau-lang/luau/releases/tag/0.751). From the repository root run

```sh
luau-compile --null src
luau tests/run.luau
rojo build -o RoDoctor.rbxmx
```

The packaged XML is tracked for one-file installation. [Check](.github/workflows/check.yml) runs the tests and compares a fresh build with the committed file.

## Contribute

[Browse good first issues](https://github.com/NixLeVrai/RoDoctor/issues?q=is%3Aissue%20is%3Aopen%20label%3A%22good%20first%20issue%22) for small tasks in documentation, tests, diagnostics and the Studio panel. Read [the contributor guide](CONTRIBUTING.md) and comment on the issue before starting.

## 0.1.1 · Creator Store version 2

- L02 no longer treats identifiers such as `end_meeting` as a loop terminator.
- L03 skips named function declarations such as `local function wait()` while still checking calls on the same line.
- L06 ignores methods such as `CustomGetDescendants`.
- L05 checks for disconnections once per script instead of rescanning the source for every listener.

The 37 automated checks pass in Luau and Studio. Studio checks also covered overlapping selections, source navigation, deleted targets, search, result limits, cancellation and JSON export. See the [manual checklist](CONTRIBUTING.md#studio-checklist) for future releases.
