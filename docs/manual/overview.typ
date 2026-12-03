// First chapter of the manual: written for it, unlike the others, which are
// generated from the repository's Markdown files.
#let version = sys.inputs.at("version", default: "dev")
#let repo = sys.inputs.at("repo", default: "https://github.com/edgemind-sas/cod3s-data")
#let ref = sys.inputs.at("ref", default: "main")

= Overview <overview>

COD3S Data is an AsyncIO-based publish/subscribe framework for processing
temporal sensor data in real time, built for 3D-printer monitoring and similar
industrial IoT applications. A pipeline is described in YAML (or in Python):

- *sources* read data — files, CSV logs still being written, an MQTT broker — and
  publish it as messages on named channels;
- an in-memory *broker* routes each message to every subscriber of its channel,
  wildcards included;
- *transformations* subscribe to channels and publish what they derive —
  smoothed signals, alarms, aggregates — on others;
- *destinations* consume channels and write to the console, files, InfluxDB or
  MQTT.

An optional web UI, the *Observatory*, shows the pipeline's topology and the
messages crossing it while it runs, and edits its dynamic parameters in place.

== Key features

- *Throughput*: over 10,000 messages per second end to end; the performance
  suite measures 50,000 to 140,000 on a developer machine.
- *Pub/sub routing*: exact channels in O(1), single- and multi-level wildcards
  (`sensors.*`, `sensors.**`).
- *Data sources*: random, sequence, JSON/JSONL, CSV, tailed CSV, directory
  watching, parameter files, MQTT.
- *Signal processing*: sliding-window smoothing, median and deviation filters,
  throttling, tumbling aggregates.
- *Alarms*: fixed thresholds, setpoint deviation, live `[min, max]` bounds and
  event rates — all emitting transitions, not states.
- *Dynamic parameters*: setpoints and tolerances read from a channel and
  editable while the pipeline runs.
- *Storage and forwarding*: InfluxDB 2.x and MQTT destinations.
- *Extensibility*: custom sources, transformations and destinations, loaded as
  plugins and named in YAML like the built-ins.
- *Observability*: structured logging with structlog; metrics published as
  ordinary messages.

== Architecture

#align(center, block(width: 85%, breakable: false)[
```
┌──────────────┐      ┌──────────┐      ┌──────────────┐
│   Sources    │─────>│  Broker  │─────>│ Destinations │
│              │      │(In-Mem)  │      │              │
│ -Random      │      │          │      │ -Console     │
│ -Sequence    │      │ Pub/Sub  │      │ -File        │
│ -File / CSV  │      │ Channels │      │ -InMemory    │
│ -Watchers    │      │ Wildcards│      │ -InfluxDB    │
│ -ParamFile   │      │          │      │ -MQTT        │
│ -MQTT        │      └────┬─────┘      └──────────────┘
└──────────────┘           │
                  ┌────────▼────────┐        ┌─────────────┐
                  │Transformations  │<───────│ Observatory │
                  │                 │  params│  (Web UI)   │
                  │ -Stateless      │───────>│             │
                  │ -Stateful       │  events└─────────────┘
                  └─────────────────┘
```
])

== About this release

#table(
  columns: (auto, 1fr),
  [*Version*], [#version],
  [*Source code*], [#link(repo + "/tree/" + ref)[#repo] (tag #raw(ref))],
  [*License*], [MIT],
  [*Python*], [3.12 or later],
  [*Optional extras*], [`observatory` (web UI), `influxdb` (InfluxDB destination), `mqtt` (MQTT source and destination), `dev` (tests and tooling)],
  [*Distribution*], [from the GitHub repository or a source archive — not published on PyPI],
)

== How this manual is organised

- @installation[Chapter] installs the framework and its optional extras.
- @quickstart[Chapter] builds a first pipeline; @recipes[chapter] solves
  common tasks one at a time.
- @glossary[Chapter] defines the vocabulary used everywhere else.
- @reference[Chapter] is the reference for every component, the configuration
  file and plugins.
- @observatory[Chapter] documents the web UI and its APIs.
- @examples[Chapter] walks through the runnable examples shipped with the code.
- @architecture[Chapter] records why the framework is shaped the way it is.
