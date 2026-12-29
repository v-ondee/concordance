<div align="center">

<img src="media/hero.webp" width="100%" alt="Concordance, set as a book page: a word is typed, with a letter missing, unfinished or in another form, and every place it stands lines up in one column">

**Embedded full-text search for programs written in [Blood](https://github.com/anomalyco/blood).**

[![test](https://github.com/v-ondee/concordance/actions/workflows/test.yml/badge.svg)](https://github.com/v-ondee/concordance/actions/workflows/test.yml)
[![Blood 0.0.26](https://img.shields.io/badge/Blood-0.0.26-ba132b)](https://github.com/anomalyco/blood)
[![License: MIT](https://img.shields.io/badge/license-MIT-1d1a16)](LICENSE)
[![BloodPkg](https://bloodpkg.org/badge/v-ondee/concordance.svg)](https://bloodpkg.org/pkg/v-ondee/concordance/)

[Quick start](#quick-start) · [Example](#try-the-example) · [Packages](#packages) · [Performance](docs/PERFORMANCE.md) · [Documentation](pkg/concordance/README.md)

</div>

# concordance

A concordance is the alphabetical list of every word of a book with the places it occurs: a full-text index made by
hand. This one is made by your program, of your own structs.

The index lives in the memory of your program: no server, no host access (`caps: []`). It can be saved as bytes and
read back.

## What it does

- **Your structs are the documents.** `@derive` reads the fields: those with a weight or `filter: false` are texts to
  search, the rest are filtered, sorted and counted by.
- **Forgiving queries:** ranking by BM25+ with field weights, beginnings of words, typos, phrases, synonyms.
- **Many languages:** any script, and Snowball stemmers for 37 languages.
- **Narrowing:** filters, ranges, facets, ordering by your values.
- **For a search box:** suggestions while typing, snippets and marks, and a query language people can type
  (`old map tag:item year:1600..1700`).
- **Fast enough to ask on every key:** the best ten of 100,000 documents in a few milliseconds
  ([numbers](docs/PERFORMANCE.md)).

It is not a database or a search server: the whole index is held in memory, one program uses it, and it keeps no
texts of your documents.

## Quick start

Needs Blood 0.0.26. Add the dependency:

```blood
Dep { name: "concordance", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v0.2.0", path: "pkg/concordance" } }
```

and index something:

```blood
@derive(concordance.Document)
struct Article {
    @concordance.Document(weight: 3) title: str
    @concordance.Document(filter: false) body: str
    year: u64
}

let index: concordance.Index<u64, Article> = concordance.Index.new(concordance.Analyzer.words())
index.add(1, Article { title: "An old map", body: "Drawn by a cartographer.", year: 1650 })

let query: concordance.Query = .Term { text: "cartogr", how: concordance.How { prefix: true } }
let page = index.search(query, concordance.Options { limit: 20 })
```

The [package README](pkg/concordance/README.md) tells the rest.

## Try the example

[`examples/search`](examples/search/README.md) searches a folder of notes in the terminal while you type:

![The example in a terminal: a word with a typo, a tag with a word completed by Tab, a Russian word found in another form, and a note opened](media/example.gif)

```sh
git clone https://github.com/v-ondee/concordance.git && cd concordance
blood pkg fetch    # once: the example draws its screen with a package from Blood's repository
blood run --release search.main
```

## Packages

| Package | What it is | License |
|---|---|---|
| [`concordance`](pkg/concordance/README.md) | the index, queries, filters, facets, saving to bytes | MIT |
| [`concordance.cql`](pkg/cql/README.md) | a typed line turned into a query and a filter | MIT |
| [`concordance.fs`](pkg/fs/README.md) | the index in a file | MIT |
| [`concordance.stem.*`](pkg/stem/README.md) | a stemmer for each of 37 languages | BSD 3-clause |
| [`concordance.snowball`](pkg/snowball/README.md) | what the stemmers share | BSD 3-clause |

## Working on it

```sh
blood pkg fetch    # once
blood test
blood check && blood lint
```

Besides examples, the tests hold laws checked on generated input, a search compared with a reading of every document,
and models that try every sequence of a few changes (`*_tests.blood`, with Blood's `verify` package as a test
dependency).

- `bench/` - benchmarks on generated collections.
- `tools/snowball/` - makes the stemmers from Snowball's sources: [README](tools/snowball/README.md).
- `media/` - the pictures on this page and how to make them: [README](media/README.md).

## License

[MIT](LICENSE), except the stemmers and what they share, which are under the BSD 3-clause license of their folders.
A program that ships `concordance` also carries the notice of the
[Unicode License v3](pkg/concordance/UNICODE-LICENSE) for its tables of letters.
