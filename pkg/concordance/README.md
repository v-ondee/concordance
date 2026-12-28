# concordance

An index of your structs: ranked by a query over their texts, narrowed by filters over their values, sorted by them
and counted by facets.

```blood
@derive(concordance.Document)
struct Article {
    @concordance.Document(weight: 3) title: str
    @concordance.Document(filter: false) body: str
    tags: Vec<str>
    year: u64
}

let index: concordance.Index<u64, Article> = concordance.Index.new(concordance.Analyzer.words())
index.add(1, Article { title: "An old map", body: "Drawn by a cartographer.", tags: ["area/map"], year: 1650 })

let query: concordance.Query = .Term { text: "cartogr", how: concordance.How { prefix: true } }
let filter: concordance.Filter = .Under { field: Article.Field.tags.as_str(), path: "area" }
let page = index.search(query, concordance.Options { filter, limit: 20 })
let hits = index.find(query, .All([]))       // every hit, not a page
let all = index.matching(filter)                      // no query: every document that passes
let years = index.facets(all, "year", 10)
index.remove(1)
```

## Documents

`concordance.Index<Id, T>` holds documents of your struct `T`, with ids of type `Id`. `@derive(concordance.Document)`
reads the struct when the program is compiled; a field of a type it cannot index does not compile.

| A field of type | gives |
|---|---|
| `str` | a value to filter and count by; with `filter: false` or a `weight`, a text to search |
| a number, `bool` | a value to filter and sort by |
| `std.time.Date`, `std.time.Timestamp` | a value to filter and sort by, written `2026-12-28` and `2026-12-28T10:00:00` |
| `Vec`, `Option` of these | each of what they hold |
| `Vec<(str, str)>` | dynamic fields: a field for each name in it |

- A field is filtered unless it says otherwise. `@concordance.Document(..)` takes `weight` (how much a word in it
  counts, 1 unless written), `filter` and `flatten`. A field with a `weight` is searched; `weight` beside
  `filter: true` does not compile. A number, a `bool` or a date is a value whatever it says.
- The names of dynamic fields are prefixed by the struct field's: `("status", "draft")` in `props` is the field
  `props.status`. With `flatten: true` it is `status`. The other attributes apply to all of them.
- `Article.Field.title.as_str()` is the name of a declared field, so a misspelled one does not compile. A query or a
  filter takes any name; one that no document has finds nothing.
- `field_names()` lists the names the documents have, dynamic ones included.
- `field_kind(name)` says whether a field holds texts or values, `words_in(text)` gives the words of a text as the
  index reads them, and `is_stop(word)` says which of them are stop words.
- For a type of your own, such as an `enum`, implement `concordance.Cell` by handing what it holds to the `Cell` of a
  `str` or a number:

```blood
impl concordance.Cell for Status {
    fn put(x: Status, field: concordance.Declared, mut out: concordance.Sheet) {
        let name: str = match x {
            .Open => "open",
            .Closed => "closed",
        }
        concordance.Cell.put(name, field, mut out)
    }
}
```

- An index has at most 65536 different text fields at once.
- The analyzer (how text is read) is set once, so documents and queries are read alike: see [Languages](#languages).
- `add` with the same id replaces the document. `remove` leaves no trace: the index remembers each document's words.
  It does not keep the documents themselves.

## Keeping the index

`to_bytes` writes the whole index, `from_bytes` reads it back, much faster than the documents are added again. The
package does no I/O; [`concordance.fs`](../fs/README.md) writes the bytes to a file.

```blood
let bytes = index.to_bytes()
let back = concordance.Index.from_bytes<u64, Article>(bytes.view_of(), concordance.Analyzer.words())?
```

- Ids have to be `std.Json`: numbers, `str`, or a type that derives it.
- What is read back answers as what was written, ties included, and goes on doing so as both are changed.
- `from_bytes` fails with `concordance.Unreadable`: `NotAnIndex`, `OtherVersion` (of the format), `Damaged` or
  `OtherAnalyzer`. Damaged or made-up bytes never trap. After any of them, add the documents again.
- The analyzer is known by its name: change it when your analyzer comes to give other words.
- Fields, weights and values are those the documents were added with. After changing the struct or an attribute,
  add the documents again.
- The index does not know which of your documents changed since it was saved: that is for your program to tell.

## Results

- `search(query, options)` returns `hits`, a page of them, and `total`, how many there are. `Options` has `filter`
  (`.All([])` unless written), `limit` (10), `offset` (0) and `order`.
- `find(query, filter)` returns every hit, best first. With many answers `search` is much faster: it neither sorts nor
  explains what it does not return.

## Order

`Options.order` is a list of `Rule`s, each asked only where those before it are equal. When they all are, the better
score comes first, then the document added first; an empty list is the score alone.

| Rule | What comes first |
|---|---|
| `.Score` | the better score |
| `.Words` | more of the words and phrases of the query answered |
| `.Exactness` | more of them answered as written: not longer, misspelled, in another form or a synonym |
| `.Ascending("year")` | the smaller value; of several, the document's smallest |
| `.Descending("year")` | the greater value; of several, the document's greatest |

```blood
let newest = index.search(.Every, concordance.Options { order: [.Descending("year")] })
let close = index.search(query, concordance.Options { order: [.Words, .Exactness, .Descending("year")] })
```

A document without the field comes last, going either way. The hits keep their scores whatever the order.

## Ranking

The score is BM25+ times the weight written on the field; beginnings, typos, other forms and synonyms weigh less than
the word itself. Its numbers are `Ranking`'s, set at any time and not saved with the index:

```blood
index.set_ranking(concordance.Ranking { b: 0.3, typo: 0.2 })
```

| Field | Unless set | What it is |
|---|---:|---|
| `k1` | 1.2 | how much a word repeated in a field goes on adding |
| `b` | 0.7 | how much a long field counts against a word in it, 0 to 1 |
| `delta` | 0.5 | what a word adds however long its field is |
| `prefix` | 0.375 | the weight of a longer word found by its beginning, less the longer it is |
| `typo` | 0.45 | the weight of a misspelled word, less the more edits |
| `form` | 0.6 | the weight of another form |
| `synonym` | 0.5 | the weight of a synonym; a form of a synonym weighs `synonym × form` |

A number below zero counts as zero. With several parts in `Any`, the score is also multiplied by how many of them
a document answers.

## Marks and passages

```blood
for hit in page.hits {
    let body: str = my_articles.get(hit.id)?.body.clone()
    let cut = index.snippet(query, Article.Field.body.as_str(), body, 30)
    // `cut.span` is the passage, `cut.marks` what to mark in it: byte ranges of `body`.
}
let marks = index.highlight(query, "title", title)     // every place in a whole text
```

- The index keeps no texts, so you hand over the text to mark, and the field it is from. It is read again with the
  analyzer.
- A word is marked as `find` would find it: whole, begun or misspelled, as the query allows. A phrase is one mark.
  What a query excludes, or looks for in another field, is not marked. Marks do not overlap.
- `snippet(query, field, text, size)` is at most `size` words: the passage with the most different words of the
  query, then the most of them, with what was found in its middle. When the text has none, it is the beginning.

## Suggestions while typing

`suggest(typed, limit, filter)` answers with what the person may be typing: `Suggestion { text, count }`, the most documents
first.

- `"ma"` gives the words that begin so: `map`, `mill`.
- After other words, the words the documents have next: `"old ma"` gives `old map`, and `"old "` whatever follows
  `old`. The words before the last have to be words of the documents, in a row.
- `text` is as the index keeps words: folded, joined by spaces. `count` is how many of the documents that pass the
  filter have them in a row.
- Only the documents that pass `filter` count, and a word none of them has is not offered: pass what limits what a
  person may see, or `.All([])` for no limit. Fields are not told apart.
- What may follow a very common word is found by reading every document that has it: 24 ms in 100,000.
- With a filter, a word being begun is counted by reading where it stands: two letters, with one document in ten
  passing, take 21 ms in a million.

## Queries

- `Query` is a tree: `Term` (word beginnings and typos, as `How` says), `Phrase`, `In` (one field), `All` with
  exclusions in `without`, `Any`, and `Every`, every document with a score of nothing: to page and sort without a
  word, or to leave some out of all. Inside `In`, `Every` is the documents that have that text field.
- `How.expansions` bounds how many longer words `prefix` looks for, those that most documents have; all of them unless
  written. It is for a search box over a large collection: in a million documents, a single letter is answered in
  25 ms with `expansions: 100` and in 43 ms without, the bounded one finding 5% fewer documents.
- `Fuzzy` is the typos allowed: `Off`, `Edits(n)`, `Ratio(share)` of the word's length, or `ByLength`: one in a word
  of 4 characters or more, two from 8.
- Typos are counted in characters.
- A `Hit` names the words and fields that matched.

## Filters and facets

- `Filter` is a tree beside `Query`: `Is` (the field has the value), `Under` (the value or one under it, as `area`
  holds `area/map`), `Range`, `All`, `Any`, `Not`. `.All([])` lets every document through.
- The ends of a `Range` are `Bound`s: `.Including(value)`, `.Excluding(value)` or `.Open`. With both open it is every
  document that has the field:

```blood
let filter: concordance.Filter = .Range { field: "year", from: .Including("1600"), to: .Excluding("1700") }
```
- A filter narrows the results and does not change their scores. `matching(filter)` gives the ids that pass, in the
  order ties are broken in.
- `facets(ids, field, limit)` counts how many of those documents have each value of a field: the most common first,
  then in the order of values, at most `limit`.
- Field names and values are compared without regard to case. A facet shows its value as the first of the documents
  wrote it.

### The order of values

Ranges, sorting and facets compare values the same way:

- A value that begins with a number is compared by that number, then by the rest of it: `9` comes before `10`, and
  `2026-12-28` after `2026` and before `2027`. Write a date year first and padded, `2026-03-05`.
- Other values are compared as folded text, and come after those with a number.
- A `Range` holds a value only between ends of its kind: with a number, or without one.

## Languages

```blood
let analyzer = concordance.Analyzer.words()
analyzer.stems = [concordance.stem.russian.stemmer(), concordance.stem.english.stemmer()]
                                                    // `карта` finds `картой`, `map` finds `maps`
analyzer.yo = true                                  // `елка` finds `ёлка`
analyzer.stop = ["и", "в", "the", "a"]
analyzer.synonyms = [["машина", "автомобиль"]]
let index: concordance.Index<u64, Article> = concordance.Index.new(analyzer)
```

- `stems`: a word of a query also finds the words with its stem, scored below the word as
  written. A rarer form does not get ahead of the word by being rare. A `Phrase` is taken as written.
  The package knows no language: a stemmer is a `Stemmer`, a name and a `fn(str) -> str`. The Snowball ones are
  packages of their own, [one for each language](../stem/README.md); a program may write its own. Words are forms of each other
  when some stemmer gives them one stem, so languages of one script do not hide each other's forms, and a stemmer may
  also join words of the other language.
- `yo`: `ё` is read as `е`, in documents and queries. Off, they are different letters.
- `stop`: words a term of several words does not require. A term of stop words alone asks for them, and a phrase keeps
  them. A stop word is no form of another word: the stem of `ии` is `и`.
- `synonyms`: groups of single words that answer for each other, in all their forms, below the word typed. An entry
  of several words is passed over.
- `stems`, `stop` and `synonyms` act on queries only: change them without adding the documents again. `yo` and `split`
  decide what is indexed, and `from_bytes` refuses an index saved with others.
- `split`, a `fn(str) -> Vec<concordance.Token>`, is the place for reading words your own way: call
  `concordance.tokens` in it and change what it gives, and give the analyzer a `name` of your own.

## Text

- `concordance.fold(text)` is text for comparing without regard to case, with the accents of Latin and Cyrillic letters
  composed, so canonically equal spellings are equal. `ё` and `е` stay different.
- `concordance.words(text)` is its words: runs of letters and digits of any script, with their combining marks.
- In Chinese, Japanese, Thai, Lao, Khmer and Burmese, written without spaces, each letter is a word. Letters of a term
  that stand together are looked for in a row, so `地図` is found inside a sentence and `図地` is not. `prefix` and
  `fuzzy` do nothing to them.
- `concordance.tokens(text)` is the same words, each with its bytes in `text`.

## Third-party parts

A program that ships this package ships this too, and has to pass its notice on:

- The tables of letters and marks are generated from the Unicode character database, under the
  [Unicode License v3](UNICODE-LICENSE).
