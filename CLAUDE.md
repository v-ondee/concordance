# CLAUDE.md

`concordance` is an embedded full-text search library in pure Blood, pinned to toolchain 0.0.30.
Everything written in the repository is in English: documentation, code, comments and commit messages.

## Commands

```sh
blood test
blood check && blood lint      # before finishing
bandage                        # before finishing: no errors, and `bandage audit` for what the change made worse
```

## Rules

- The package (`pkg/concordance/`) knows nothing about any application: no app names, file formats or UI words; what
  varies comes from the caller. It has `caps: []`: it returns data and does no I/O.
- Applications depend on a tag of this repository. A change of the `pub` API needs a new version and tag.
- Keep the READMEs true to the code.
