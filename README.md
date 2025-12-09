## `Two \documentclass or \documentstyle commands.` になるパッケージを探す Lua スクリプト

このリポジトリでは以下の 2 つの Lua スクリプトがあります。

- [<samp>find-sty-tex.lua</samp>](find-sty-tex.lua)

    texlive.tlpdb から <samp>.sty</samp> ファイルと同名の <samp>.tex</samp> ファイルを捜索してターミナルに書き出します。

- [<samp>find-sty-input.lua</samp>](find-sty-input.lua)

    <samp>find-sty-tex.lua</samp> で作成されたファイルから 1 つずつ <samp>.sty</samp> ファイルの中身を見て、`\input 〈パッケージ名〉.tex` を捜索してターミナルに書き出します。

2 つの Lua スクリプトは内部で kpsewhich を使用します。

## 使い方

以下のように使用します。

```bash
texlua find-sty-tex.lua (main) > duplicate_filename.txt
```

`main` を与える場合、<samp>texlive.tlpdb.main.〈long-hash〉</samp> を読みます。

```bash
texlua find-sty-input.lua duplicate_filename.txt
```

## License

The MIT License

Copyright (c) 2025 Yarakashi Kikohshi

