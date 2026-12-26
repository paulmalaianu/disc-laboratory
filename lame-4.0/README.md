# LAME in Disc Laboratory

Disc Laboratory for macOS makes MP3 files with **LAME 4.0**, the free MP3 encoder by the [LAME project](https://lame.sourceforge.io).

LAME is free software under the GNU Library General Public License, version 2 or (at your option) any later version. Its copyright belongs to its authors, who are named in its source. The app includes it as a separate library, `Contents/Frameworks/libmp3lame.0.dylib`. LAME's source was not changed, and its decoder is not included. Disc Laboratory's own code is not part of LAME and is not under that license.

## Files

| File | What it is |
|---|---|
| `lame-4.0.tar.gz` | LAME's complete source, as published by the LAME project. SHA-256: `3df5124d5ad3a98312ffd7ba6a9b36230e4f8a3e66d3ce0f425e336c32d216eb` |
| `build.sh`, `exports.txt` | how the library in the app is built from that source |
| `COPYING` | LAME's license |
| `replace-lame.sh`, `entitlements.plist` | make a copy of the app that uses your own LAME |

## Using your own LAME

You may change LAME for your own use, use it with Disc Laboratory, and reverse engineer the app to debug such changes. You need Xcode's command line tools (`xcode-select --install`).

1. Build the library. For your own changes, first put your archive in place of `lame-4.0.tar.gz`; it must unpack to a folder named `lame-4.0`.

   ```sh
   zsh build.sh                 # the original source
   SKIP_CHECK=1 zsh build.sh    # your changed source
   ```

2. Make a copy of the app with that library:

   ```sh
   zsh replace-lame.sh "/Applications/Disc Laboratory.app" libmp3lame.0.dylib "$HOME/Applications/Disc Laboratory (my LAME).app"
   ```

The original app is not changed. The copy is signed on your own Mac, so macOS may ask whether it can use the data of the original app. The App Store does not update the copy.

Any library with the same functions, listed in `exports.txt`, can be used.

## Source on request

For at least three years after the last version of Disc Laboratory that includes this library, anyone who has the app can also get these files by [opening an issue](https://github.com/paulmalaianu/disc-laboratory/issues), for no more than the cost of sending them.
