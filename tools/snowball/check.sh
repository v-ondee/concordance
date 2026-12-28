#!/bin/sh
# Compares every stemmer under pkg/stem with the whole vocabulary of snowballstem/snowball-data, and
# writes their tests:
#   tools/snowball/check.sh ../snowball ../snowball-data
#
# Pairs from a vocabulary go into a test only when it is under the BSD license of the repository: a
# folder with a COPYING file of its own says otherwise. The other tests use words made from the
# algorithm.
set -eu

source=$(cd "$1" && pwd)
data=$(cd "$2" && pwd)
cd "$(dirname "$0")/../.."
root=$(pwd)

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/maker" "$work/all" "$work/voc"
cp tools/snowball/*.blood tools/snowball/package.blood "$work/maker"
(cd "$work/maker" && blood build snowball.main -o maker >/dev/null)
maker=$work/maker/maker

# A copy of the workspace with a program that calls every stemmer.
cp -R workspace.blood package.lock pkg bench tools "$work/all"
mkdir "$work/all/verifystems"
sed 's|"bench"|"bench", "verifystems"|' workspace.blood >"$work/all/workspace.blood"
languages=$(cd pkg/stem && ls -d -- */ | tr -d /)
{
    echo 'Package {'
    echo '    name: "verifystems"'
    echo '    src: "."'
    echo '    caps: [.Env, .Fs, .Stdio]'
    echo '    deps: ['
    echo '        Dep { name: "concordance", caps: [] }'
    for l in $languages; do echo "        Dep { name: \"concordance.stem.$l\", caps: [] }"; done
    echo '    ]'
    echo '}'
} >"$work/all/verifystems/package.blood"
{
    cat <<'END'
namespace verifystems

// `LANGUAGE FILE` prints each word of the file with its stem.
pub fn main() fails { std.sys.IoError, std.Malformed, std.NotFound } {
    provide { std.sys.Host } {
        let args = std.os.args()
        let language = args.get(0)?
        let out: str = ""
        for word in std.sys.Fs.read_text(args.get(1)?)?.lines() {
            out.push("$word\t${stem_in(language, word)}\n")
        }
        std.sys.Stdio.write_out(out)?
    }
}

priv fn stem_in(language: str, word: str) -> str {
    match language {
END
    for l in $languages; do echo "        \"$l\" => concordance.stem.$l.stem(word),"; done
    echo '        _ => "",'
    echo '    }'
    echo '}'
} >"$work/all/verifystems/main.blood"
(cd "$work/all" && blood build verifystems.main -o stems >/dev/null)
stems=$work/all/stems

failed=0
for l in $languages; do
    for f in voc output; do
        if [ -f "$data/$l/$f.txt.gz" ]; then
            gunzip -c "$data/$l/$f.txt.gz" >"$work/voc/$f.txt"
        else
            cp "$data/$l/$f.txt" "$work/voc/$f.txt"
        fi
    done
    paste "$work/voc/voc.txt" "$work/voc/output.txt" >"$work/expected.tsv"
    "$stems" "$l" "$work/voc/voc.txt" >"$work/got.tsv"
    words=$(wc -l <"$work/voc/voc.txt" | tr -d ' ')
    if cmp -s "$work/expected.tsv" "$work/got.tsv"; then
        echo "$l: $words words, as Snowball"
    else
        echo "$l: DIFFERS"
        diff "$work/expected.tsv" "$work/got.tsv" | head -6
        failed=1
    fi

    if [ -f "$data/$l/COPYING" ]; then
        "$maker" words "$source/algorithms/$l.sbl" >"$work/made.txt"
        "$stems" "$l" "$work/made.txt" >"$work/pairs.tsv"
        origin="// The words are put together from the strings the algorithm looks for, and their stems are what it
// gave after it matched its whole vocabulary."
    else
        step=$((words / 400 + 1))
        awk -v step="$step" 'NR % step == 1' "$work/expected.tsv" >"$work/pairs.tsv"
        origin="// Every few hundredth word of the vocabulary of snowballstem/snowball-data with its stem,
// Copyright (c) 2001 Dr Martin Porter and 2004, 2005 Richard Boulton, under the BSD 3-clause license
// in LICENSE beside this file."
    fi
    "$maker" pins "$l" "$origin" "$work/pairs.tsv" "$root/pkg/stem/$l/${l}_tests.blood"
done
exit $failed
