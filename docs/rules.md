# Diagnostics reference

A source rule reports its first match in each readable script. The scanner masks comments, quoted strings, long brackets and backtick literals while preserving line numbers. It uses patterns rather than an AST. Multiline expressions, shadowed names, interpolation and nested syntax can produce misses or false positives.

| ID | Level | Trigger | How to investigate |
| --- | --- | --- | --- |
| L01 | Info | No code remains after masking | Check whether this placeholder is generated or populated later. |
| L02 | High | Empty while true do end on one line | Remove it or design a loop with a yield and exit condition. |
| L03 | Review | Bare wait, spawn or delay call | Check timing and return values before migrating to the task library. Local functions can match. |
| L04 | Review | Lowercase :connect call | Use :Connect and review connection ownership. |
| L05 | Review | A standalone dotted signal connection with no :Disconnect call anywhere in the script | Compare signal and subscriber lifetimes. External cleanup libraries can handle this. An unrelated disconnect can hide a match. |
| L06 | Review | GetDescendants on a while line or the first nonblank line after a while header ending in do | Measure traversal frequency. Consider maintaining a smaller collection. |
| I01 | Info | Disabled BaseScript | Check for runtime activation and templates. |
| I02 | Info | Empty Folder or plain Model | Search for code that populates it by name. |
| I03 | Review | Enabled ParticleEmitter with Rate at least 200 | Profile on target hardware. Rate alone cannot predict cost. |
| I04 | Info | Empty SoundId | Check runtime assignment. |
| I05 | Review | Enabled Beam or Trail missing either attachment | Connect both endpoints before enabling the effect. |
| I06 | Info | Fully transparent collidable BasePart | Keep intentional barriers and test movement around unintended ones. |
| I07 | Info | Empty AnimationId | Check runtime assignment. |
| D01 | Review | Byte-identical source of at least 120 bytes, after the first copy | Check whether copies can share a module. Generated code may be intentional. |
| D02 | Info | Sibling Sound, Animation or Decal family instances with identical class, name and nonempty asset string | Compare other properties and runtime use. Reusing an asset ID alone is fine. |

## Coverage

Place scans start at Workspace, ReplicatedFirst, ReplicatedStorage, ServerScriptService, ServerStorage, StarterGui, StarterPack, StarterPlayer, Lighting and SoundService when present. Selection scans start at the selected objects instead. Duplicates are evaluated inside the current scan only.

The traversal yields every 125 queue entries. It retains source strings during duplicate detection and sorts results by severity, rule and path. Large places may benefit from narrower scans. Scripts over 512,000 bytes and inspection failures count as skipped. Changes made during a scan can make results stale.

No rule automatically deletes objects, rewrites code or declares an asset unused.
