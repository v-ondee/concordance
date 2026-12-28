# search

An example of `concordance`: the notes of a folder (`.md` and `.txt`), searched in the terminal while you type.

```sh
blood run --release search.main                              # the notes of sample/
blood run --release search.main -- ~/notes --index notes.index
blood run --release search.main -- ~/notes 'tag:soup свекла'   # print what answers and leave
```

| Key | Does |
|---|---|
| type | searches by the last word's beginning, with typos in longer words |
| Tab | completes the last word |
| ↑ ↓, Enter | chooses a note and opens it with every match marked |
| Esc | back, then clears the line, then quits |

The line is [CQL](../../pkg/cql/README.md): words, `"a phrase"`, `-word`, `tag:soup`, `folder:kitchen`, `words:>30`.
A line `Tags: a, b` in a note gives its tags.

What it shows of the library:

- `notes.blood` - a derived document, an analyzer with stemmers and stop words, the index kept in a file with
  [`concordance.fs`](../../pkg/fs/README.md) (`--index`) until a note changes.
- `ask.blood` - one line answered: CQL, a page of results, facets and completion.
- `view.blood` - snippets and marks, drawn with Blood's `tui`.
