# RoDoctor

**A read-only project inspector for Roblox Studio.** Find suspicious Luau patterns, incomplete effects and duplicate assets before a playtest. Select a finding to inspect the object or jump to its source line.

[Download RoDoctor.rbxmx](https://raw.githubusercontent.com/NixLeVrai/RoDoctor/main/RoDoctor.rbxmx) · [Rule reference](docs/rules.md) · [Contributing](CONTRIBUTING.md) · [MIT](LICENSE)

## Install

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

## Project status

**0.1.0 · Preview** — 14 checks. The rules have CLI tests and the scanner has been exercised against temporary Studio instances. Full toolbar and docking behavior still needs a local installation check. See the [Studio checklist](CONTRIBUTING.md#studio-checklist).
