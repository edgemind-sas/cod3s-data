# User manual

`build.sh` turns the repository's Markdown documentation into a single PDF
manual, laid out with the EdgeMind report template:

```bash
docs/manual/build.sh                   # -> docs/manual/cod3s-data-manual-v<version>.pdf
```

Requirements: pandoc ≥ 3.1 and typst ≥ 0.12.

- The Markdown files remain the only source. To change the manual, edit them —
  or `overview.typ`, the one chapter written for the manual itself.
- The chapter list and order live in `build.sh`. `md2typ.lua` prefixes each
  chapter's anchors, turns links between documents into internal links, and
  points links to anything else in the repository at GitHub, at the release tag.
- `template/` is the EdgeMind report template, its logos and the Open Sans
  fonts (SIL Open Font License, `template/fonts/OFL.txt`), copied unchanged from
  [edgemind-sas/visual-identity](https://github.com/edgemind-sas/visual-identity).
- `build/` and the PDF are not versioned.
