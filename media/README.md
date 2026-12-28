# media

- `hero.webp` - the film at the top of the [README](../README.md).
- `social.png` - the picture for the repository's social preview.
- `example.gif` - a recording of [`examples/search`](../examples/search/README.md).
- `concordance_hero.blood` - the film itself, for [Bloodshot](https://github.com/anomalyco/bloodshot). The places it
  shows are what the example finds in its sample notes, the lines around them trimmed. It is set in the New York
  font of macOS.
- `example.tape` - the script of the recording, for [VHS](https://github.com/charmbracelet/vhs).

To render the film and the still, in a checkout of Bloodshot. The film is frames 0 to 791; the cover of the still
stands after them.

```sh
cp <concordance>/media/concordance_hero.blood src/examples/flagship/
./scripts/bloodshot verify concordance_hero
./target/concordance_hero --stills target/hero --at "$(seq -f 'f%g' -s, 0 791 | sed 's/,$//')"
(cd target/hero && img2webp -loop 0 -lossy -q 82 -d 17 $(ls *.png | sort -V) -o <concordance>/media/hero.webp)
./target/concordance_hero --stills target/cover --at 13400
ffmpeg -i target/cover/f804.png -vf "crop=1920:960:0:60,scale=1280:640" <concordance>/media/social.png
```

The frames are 1920 wide; scale them to 1440 first for a file of the size of the one here.

To record the example, from the root of this repository:

```sh
blood build search.main --release -o /tmp/concordance-search && vhs media/example.tape
```
