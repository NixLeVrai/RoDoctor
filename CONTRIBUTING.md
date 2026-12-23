# Contributing to RoDoctor

Start with the [build commands](README.md#build-from-source). A useful first contribution is a small reproducible false positive, a missing negative test, or a clearer fix suggestion.

## Add a rule

1. Describe the pattern, a true positive and a realistic counterexample in an issue. Explain what a creator should do after seeing it.
2. Add source or property checks to `src/Rules.luau`. Use `src/Scan.luau` for state shared across instances. Keep findings read-only. Never execute inspected source.
3. Choose an unused stable ID. Use Info for context, Review for a plausible problem and High for a clear severe fault. Call `emit(id, level, title, fix, line)` with an optional one-based line. Inside the source loop use `once` to avoid repeated findings.
4. Add positive and negative examples to `tests/run.luau`. For cross-object checks, document a Studio reproduction.
5. Update [the reference](docs/rules.md), rebuild the XML and submit a focused pull request with test results.

## Studio checklist

Use a disposable place. Never include a private place file in a pull request.

- Open and close the widget twice. Resize it and check the smallest width.
- Run the README example. Select parent and child together and verify the child is counted once.
- Create two identical scripts longer than 120 bytes containing a bare wait call. Expect two L03 results and one D01. Check source navigation.
- Duplicate a named Sound with a nonempty ID under the same parent. Expect one D02. Rename the copy and repeat.
- Check empty selection, filters, JSON copy, cancellation on a large tree and rescanning after deletion.
- Verify that scanning creates no place changes and refuses play mode.

## Reporting problems

Include Studio version, OS, scan scope and minimal reproduction. Share only code you can publish. For sensitive reports use GitHub private vulnerability reporting if available or contact the maintainer privately. Do not post secrets in issues.
