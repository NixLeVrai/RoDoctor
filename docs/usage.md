# Working with reports

## Review a change

1. Stop play mode and select the model or service you plan to change.
2. Run **Selection**. Record the scope and skipped count. Open **JSON** and copy the report into a local file.
3. Click **Back**. Start with High, then Review. Search by an ID such as L05 to isolate one rule.
4. Click a result. Studio selects the target and attempts to open its editor at the reported line when one is available.
5. After making your own changes, reselect the original root and scan again. Compare the two reports for the same scope.

## JSON schema v1

Example for a selected Sound with no asset assigned

```json
{
  "version": 1,
  "scope": "Selection",
  "score": 100,
  "total": 1,
  "skipped": 0,
  "findings": [
    {
      "id": "I04",
      "level": "Info",
      "title": "Missing sound ID",
      "fix": "Assign a sound or confirm a script sets it.",
      "path": "Workspace.Sound"
    }
  ]
}
```

Now give the Sound a SoundId, select it again and rescan. You should get something like this:

```json
{
  "version": 1,
  "scope": "Selection",
  "score": 100,
  "total": 1,
  "skipped": 0,
  "findings": []
}
```

The Sound still got scanned (`total` is 1), but the I04 warning is gone. The score is 100 both times because Info findings don't take off any points, so look at the findings too and not just the score.

Keep an eye on `skipped` as well. If something got skipped it wasn't fully checked, so a missing warning doesn't always mean it's fixed. Check skipped objects by hand or scan again before trusting the comparison.

Source matches may also have a one-based numeric `line`. Paths are descriptive and may collide when siblings share a name. The report excludes source text. Editing the JSON box only changes your temporary copy.

## Troubleshooting

- **No toolbar** — Confirm the file ends in .rbxmx and is directly inside the local Plugins folder. Restart Studio. Look for RoDoctor errors in Output.
- **No results** — Check the selected scope, cycle the severity button back to All and clear the search box. Check the skipped count.
- **Skipped objects** — Inspect oversized or inaccessible scripts manually. Retry after edits finish. See [coverage](rules.md#coverage).
- **Wrong location** — A result can become stale after a rename, deletion or source edit. Scan again. If the editor refuses navigation, use the displayed line.
- **Large reports** — Cards load in batches of 50. JSON export is limited to 190,000 bytes. Scan smaller roots separately. Duplicate checks then apply within each root.
- **Unexpected finding** — File a minimal example using the bug template. Remove private names and unpublished game code.
