#!/bin/sh
# Makes every package under pkg/stem from a checkout of snowballstem/snowball:
#   tools/snowball/regenerate.sh ../snowball
set -eu

source=$(cd "$1" && pwd)
cd "$(dirname "$0")/../.."
root=$(pwd)
version=$(sed -n 's/.*version: "\(.*\)"/\1/p' pkg/concordance/package.blood)

# The languages of libstemmer: each algorithm but the older ones kept for compatibility and `lovins`.
languages="
arabic:Arabic armenian:Armenian azerbaijani:Azerbaijani basque:Basque catalan:Catalan czech:Czech
danish:Danish dutch:Dutch earlymodernenglish:Early_Modern_English english:English esperanto:Esperanto
estonian:Estonian finnish:Finnish french:French german:German greek:Greek hindi:Hindi
hungarian:Hungarian indonesian:Indonesian irish:Irish italian:Italian lithuanian:Lithuanian
nepali:Nepali norwegian:Norwegian persian:Persian polish:Polish portuguese:Portuguese
romanian:Romanian russian:Russian serbian:Serbian sesotho:Sesotho spanish:Spanish swedish:Swedish
tamil:Tamil turkish:Turkish ukrainian:Ukrainian yiddish:Yiddish
"

# Built apart from the workspace, which does not load while packages of it are being made.
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cp tools/snowball/*.blood "$build"
(cd "$build" && blood build snowball.main -o maker >/dev/null)

for entry in $languages; do
    name=${entry%%:*}
    title=$(echo "${entry#*:}" | tr _ ' ')
    to=pkg/stem/$name
    mkdir -p "$to"
    "$build/maker" "$source/algorithms/$name.sbl" "$root/$to/$name.blood" "$name" "$title"
    cp pkg/snowball/LICENSE "$to/LICENSE"
    cat > "$to/package.blood" <<END
/// \`concordance.stem.$name\`: the Snowball stemmer of $title for \`concordance\`.
Package {
    name: "concordance.stem.$name"
    version: "$version"
    src: "."
    caps: []
    deps: [Dep { name: "concordance", caps: [] }, Dep { name: "concordance.snowball", caps: [] }]
    test_deps: []
}
END
    cat > "$to/README.md" <<END
# concordance.stem.$name

The Snowball stemmer of $title for [\`concordance\`](../../concordance/README.md): with it, a word of a query finds
its other forms.

\`\`\`blood
let analyzer = concordance.Analyzer.words()
analyzer.stems = [concordance.stem.$name.stemmer()]
\`\`\`

\`concordance.stem.$name.stem(word)\` is the stem of a folded word.

A program names the packages with one tag:

\`\`\`blood
Dep { name: "concordance", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v$version", path: "pkg/concordance" } }
Dep { name: "concordance.stem.$name", source: .Git { url: "https://github.com/v-ondee/concordance.git", tag: "v$version", path: "pkg/stem/$name" } }
\`\`\`

## License

This package is under the [BSD 3-clause license](LICENSE). The stemmer is made from
[Snowball](https://snowballstem.org)'s \`$name.sbl\`: a program that ships it has to pass the notice on.
END
done
