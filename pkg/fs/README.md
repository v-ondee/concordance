# concordance.fs

A [`concordance`](../concordance/README.md) index saved to a file and loaded from one. It needs the file system
(`caps: [.Fs]`); the index itself needs nothing.

```blood
concordance.fs.save(index, "articles.index")?

let index = concordance.fs.load<u64, Article>("articles.index", concordance.Analyzer.words())?
```

- `save` replaces the file at once: a reader finds the old index or the new one, never a part.
- `load` fails with `std.sys.IoError` when the file cannot be read, a missing one too, and with
  `concordance.Unreadable` when what it holds is not an index this program can use.

A program names both packages, with one tag:

```blood
Dep { name: "concordance", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v0.2.0", path: "pkg/concordance" } }
Dep { name: "concordance.fs", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v0.2.0", path: "pkg/fs" }, caps: [.Fs] }
```
