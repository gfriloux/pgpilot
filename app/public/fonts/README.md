# Bundled fonts

The UI fonts are shipped with the app and declared with `@font-face` in
`app/src/styles/theme.css`. Nothing is fetched from a font CDN at runtime.

All four families are under the SIL Open Font License 1.1; each licence text
sits next to the files.

| File | Family, weight | Upstream source | Version |
|------|----------------|-----------------|---------|
| `Inter-Regular.woff2` | Inter 400 | `web/Inter-Regular.woff2` in [`Inter-4.1.zip`](https://github.com/rsms/inter/releases/tag/v4.1) | 4.1 |
| `Inter-Medium.woff2` | Inter 500 | `web/Inter-Medium.woff2`, same archive | 4.1 |
| `Inter-SemiBold.woff2` | Inter 600 | `web/Inter-SemiBold.woff2`, same archive | 4.1 |
| `JetBrainsMono-Regular.woff2` | JetBrains Mono 400 | `fonts/webfonts/JetBrainsMono-Regular.woff2` in [`JetBrainsMono-2.304.zip`](https://github.com/JetBrains/JetBrainsMono/releases/tag/v2.304) | 2.304 |
| `JetBrainsMono-Medium.woff2` | JetBrains Mono 500 | `fonts/webfonts/JetBrainsMono-Medium.woff2`, same archive | 2.304 |
| `BebasNeue-Regular.woff2` | Bebas Neue 400 | `ofl/bebasneue/BebasNeue-Regular.ttf` in [google/fonts](https://github.com/google/fonts/tree/d50d12f162efc7bde4ce60f64b03949c56c9f317/ofl/bebasneue) at commit `d50d12f` | 2.000 |
| `RussoOne-Regular.woff2` | Russo One 400 | `ofl/russoone/RussoOne-Regular.ttf` in [google/fonts](https://github.com/google/fonts/tree/d50d12f162efc7bde4ce60f64b03949c56c9f317/ofl/russoone) at commit `d50d12f` | 1.001 |

The Inter and JetBrains Mono files are the upstream `.woff2` files, unchanged.
Upstream ships Bebas Neue and Russo One as TTF only: the two `.woff2` files
were produced with `woff2_compress` (nixpkgs `woff2`), a lossless repacking:
glyphs, metrics and names are those of the TTF.

SHA-256 of the upstream files used:

```
9883fdd4a49d4fb66bd8177ba6625ef9a64aa45899767dde3d36aa425756b11e  Inter-4.1.zip
6f6376c6ed2960ea8a963cd7387ec9d76e3f629125bc33d1fdcd7eb7012f7bbf  JetBrainsMono-2.304.zip
08e4623805102d819f58601e46e345648846075e363b2ceb23313c2d1c83ec73  BebasNeue-Regular.ttf
bc0abcc660bd8b7ad3000ecb2898a27c58a29a50f7ec81652fa12e75148d09df  RussoOne-Regular.ttf
```

Licence texts: `Inter-OFL.txt` (`LICENSE.txt` of the Inter archive),
`JetBrainsMono-OFL.txt` (`OFL.txt` of the JetBrains Mono archive),
`BebasNeue-OFL.txt` and `RussoOne-OFL.txt` (`OFL.txt` of each google/fonts
directory, same commit).
