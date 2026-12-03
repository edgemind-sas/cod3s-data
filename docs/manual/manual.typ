// COD3S Data — user manual.
//
// Build it with ./build.sh, not by compiling this file directly: the chapters
// are generated from the repository's Markdown docs into build/, and the
// version comes from pyproject.toml.
#import "template/edgemind-report.typ": edgemind-report, em-logo-blue, em-logo-orange, em-grey

#let version = sys.inputs.at("version", default: "dev")
#let repo = sys.inputs.at("repo", default: "https://github.com/edgemind-sas/cod3s-data")
#let ref = sys.inputs.at("ref", default: "main")

// The template's cover page is written in French; this manual is not. The
// template is kept as published upstream, so its labels are translated here.
#show "Auteur(s) :": "Author(s):"
#show "Vérificateur :": "Reviewer:"
#show "Référence EdgeMind :": "EdgeMind reference:"
#show "Résumé": "Abstract"
#show "Date :": "Date:"
#show "Version :": "Version:"

#show: edgemind-report.with(
  title: "COD3S Data Framework",
  subtitle: "User manual",
  author: "EdgeMind",
  version: version,
  ref-edgemind: "—",
  abstract: [
    COD3S Data is a lightweight framework for processing temporal sensor data
    in real time: sources publish messages on the channels of an in-memory
    broker, transformations derive new streams from them, destinations store
    or forward the results, and an optional web UI shows the pipeline at work.
    This manual covers installation, first steps, every built-in component,
    the Observatory and the design decisions behind the framework.
  ],
  logo-left: "/template/logos/logo_edgemind_original.png",
  logo-footer: "/template/logos/logo_edgemind_hz.png",
)

#set text(lang: "en")
#set outline(title: [Contents])
// The template's 2em between paragraphs suits a report; a manual made of short
// paragraphs, lists and code needs it tighter.
#set par(spacing: 1.1em)
#set list(spacing: 0.8em)
#set table(stroke: 0.5pt + luma(170), inset: 5pt)
#show table: set text(size: 9pt)
#show table: set par(justify: false)
#show raw.where(block: true): set text(size: 8.2pt)
#show raw.where(block: true): it => block(
  width: 100%, fill: luma(246), stroke: 0.5pt + luma(220), inset: 7pt, radius: 2pt, it,
)
#show raw.where(block: false): it => box(
  fill: luma(240), inset: (x: 2pt), outset: (y: 2pt), radius: 1.5pt, it,
)
#show link: it => if type(it.dest) == str { text(fill: em-logo-blue, it) } else { it }
#show quote.where(block: true): it => block(
  width: 100%, inset: (left: 10pt, y: 4pt), stroke: (left: 2pt + em-grey), it.body,
)

#outline()

#include "overview.typ"
#include "build/chapters.typ"
