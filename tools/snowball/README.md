# tools/snowball

Makes the packages under `pkg/stem` from the `.sbl` sources of
[snowballstem/snowball](https://github.com/snowballstem/snowball). Not part of the library.

```sh
tools/snowball/regenerate.sh ../snowball                 # the stemmers, their manifests, READMEs and licenses
tools/snowball/check.sh ../snowball ../snowball-data     # compare with every vocabulary, write the tests
```

Run both after changing the generator or taking a new version of Snowball, then `blood test`. The packages were made
from commit `3cc18577c85a` of Snowball, and each matched the whole of its vocabulary in `snowball-data`.

The languages are those of libstemmer, listed in `regenerate.sh`; `porter`, `dutch_porter` and `lovins`, older
algorithms for languages already there, are left out.

The maker reads what these algorithms use of the Snowball language and stops at what they do not (`reverse`, a command
on a string variable). What a stemmer runs on is `pkg/snowball`.

Test words come from a vocabulary only when it is under the BSD license of `snowball-data`. Other vocabularies there
are under CC BY-SA, GPL and more: the tests of those languages use words put together from the algorithm.
