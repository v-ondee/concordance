# concordance.cql

CQL, the Concordance Query Language: what a person types, as a `Query` and a `Filter` of
[`concordance`](../concordance/README.md). `caps: []`.

```blood
let options = concordance.cql.Options { aliases: [("tag", "tags")] }
let parsed = concordance.cql.parse("old map tag:item year:1600..1700", index, options)
let page = index.search(parsed.query, concordance.Options { filter: parsed.filter })
```

## The language

| Typed | Asks |
|---|---|
| `old map` | both words |
| `"old map"` | the phrase |
| `title:"old map"` | the phrase in one field |
| `year:1650` | the value |
| `year:>5`, `>=`, `<`, `<=` | a range with one end |
| `year:1600..1700`, `1600..`, `..1700` | a range, its ends included |
| `tag:item` | the value or one under it, as for any value |
| `tag:map,plan` | either value |
| `-draft`, `-tag:old` | without the word, not the value |
| `"ship class":"5\" gun"` | any name and value: in quotes, `\"` is a quote and `\\` a backslash |

- There is no `OR` and there are no brackets: words and values are asked of the index separately, so `OR` could not
  join a word and a value.
- Every word and every filter has to hold.
- A quote is special only where a word, a name or a value begins: `5" pipe` is two words.
- In quotes `,`, `..`, `>` and `-` mean themselves.

## Fields

A line names the fields the documents of the index have, without regard to case, dynamic ones included. A field with
texts is searched; a field with values is asked for a value, one under it (`/` separating the steps) or a range.
`Options.aliases` gives other names: `("tag", "tags")` lets `tag:` ask `tags`. A name that is no field's is ordinary
text, so `12:30` and addresses are searched for as they are. A field no document has yet, or has only as `None` or an
empty list, is no field.

## While it is typed

`parse` reads every line. What is not finished hides nothing, and is told in `issues` with its bytes:

| `IssueKind` | When | What is asked |
|---|---|---|
| `Unfinished` | `tag:`, `year:>`, `year:..` | nothing |
| `Unclosed` | `"old ma` | each word, as a phrase takes whole words only; a value or an exclusion is left out |
| `UnknownField` | `colour:red` | the words |

- The last word, when nothing stands after it, is looked for as `Options.last` says (by its beginning, unless written),
  the others as `Options.words` says (as written). Typos are asked for there:
  `words: concordance.How { fuzzy: .ByLength }`.
- What is excluded is looked for as written.
- Words are read as the index reads them: what has none (`—`) is left out, and its stop words are not asked for beside
  others.

## Coloring and completion

`parsed.parts` are the pieces of the line in order: `Word`, `Phrase`, `Name`, `Operator` and `Value`, each with its
bytes, its text without quotes, the field of the index it belongs to, and whether it stands after a `-`. For the part
under the cursor, `facets(ids, part.field, n)` gives values to offer and `suggest(part.text, n, filter)` words.

`concordance.cql.write(name, value)` is the line that asks a value field for `value`, quoted as it has to be:
what a click on a facet adds.

```blood
Dep { name: "concordance.cql", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v0.2.0", path: "pkg/cql" } }
```
