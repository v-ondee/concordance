# concordance.stem.lithuanian

The Snowball stemmer of Lithuanian for [`concordance`](../../concordance/README.md): with it, a word of a query finds
its other forms.

```blood
let analyzer = concordance.Analyzer.words()
analyzer.stems = [concordance.stem.lithuanian.stemmer()]
```

`concordance.stem.lithuanian.stem(word)` is the stem of a folded word.

A program names the packages with one tag:

```blood
Dep { name: "concordance", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v0.2.0", path: "pkg/concordance" } }
Dep { name: "concordance.stem.lithuanian", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v0.2.0", path: "pkg/stem/lithuanian" } }
```

## License

This package is under the [BSD 3-clause license](LICENSE). The stemmer is made from
[Snowball](https://snowballstem.org)'s `lithuanian.sbl`: a program that ships it has to pass the notice on.
