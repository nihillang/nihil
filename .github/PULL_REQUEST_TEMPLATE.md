<!-- Anything beyond a small fix: open an issue first, so the design is discussed before the code. -->

## What and why

<!-- What changes, and the reason. Link the issue: "Closes #…" -->

## Checklist

- [ ] Every commit is signed off (`git commit -s`): see "Developer Certificate of Origin" in CONTRIBUTING.md
- [ ] `make test test1 test1-O0 compare fixedpoint floatcheck` passes (CI runs it, and the macOS checks)
- [ ] A test in `tests/stage1/` for the new feature or the fixed bug
- [ ] SPEC.md updated if the language changes, with a line in its version history
- [ ] A line under "Unreleased" in CHANGELOG.md, if users would notice the change
