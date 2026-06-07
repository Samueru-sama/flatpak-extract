# flatpak-extract

POSIX shell implementation of [flatpak-extract](https://github.com/faveoled/flatpak-extract).

```sh
  USAGE: flatpak-extract </path/to/.flatpak>

  OPTIONS:
    -h, -H, --help   Show this help message and exit.
    --outdir OUTDIR  Directory to output content (default: exists).
    --tmpdir TMPDIR  Temp directory for OSTree output (default: exists).
```

Dependencies:

* `ostree`
* `/bin/sh`
* `find`
* `rm`

