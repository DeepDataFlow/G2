# G2 — Chip Design Platform

G2 is a web-based workspace for running and tracking chip design flows,
from RTL to signoff. It runs locally on your Linux machine. You work in a
browser, and G2 manages projects, blocks, libraries, design data and tool
runs for you: every run, every version and every result of a block in one
place, one click away.

![G2 version page of the CVA6 block at the IR stage](snapshot/g2_versions_ir.webp)

*The version page of a CVA6 block at the IR stage: nine versions in a
tree, and for each routed version its floorplan, static IR drop, power,
VDD IR map and the row of steps it ran, from genus to clp.*

This is the **Community Edition** (CE). It needs no license key. The
current release is **[1.2.0](https://github.com/DeepDataFlow/G2/releases/tag/v1.2.0)**.

## What you can do with it

- **Open-source flow**: Yosys → OpenROAD → OpenRCX → OpenSTA, with the
  tools prebuilt for you.
- **Cadence flow for one block, with your own Cadence licenses**: Genus
  (with physical synthesis), DFT with compression, Modus ATPG (stuck-at and
  at-speed), Innovus, Quantus, Tempus, Voltus static IR, Conformal LEC and
  CLP, and UPF low power through every stage. G2 ships no commercial tool.
- **block-chain**: one command runs a block through all its flows; after
  a fix, it continues from the flow that stopped.
- **Compare and read results**: all versions of a block side by side,
  version Tree, A/B comparison (also across tools), timing paths drawn on
  the layout, and three viewers in the browser: PhyView (layout), LibView
  (libraries), NetView (netlists).
- **Catch false passes**: a QA checklist on every stage, and checks for a
  killed tool, black boxes, wrong libraries, route overflow and
  combinational loops.
- **Work with an AI coding agent**: G2 ships instructions and skills so an
  agent can create projects, run flows and check results the same way you
  do in the browser.

## Download

A release has three parts. Download them from the release pages into one
directory:

| Part | Release | Contents |
|---|---|---|
| G2 | [G2 v1.2.0](https://github.com/DeepDataFlow/G2/releases/tag/v1.2.0) | `G2-ce-1.2.0.tar.gz`, `install.sh`, `INSTALL.txt`, `SHA256SUMS` |
| G2-FreeEDA | [v2026.11.1](https://github.com/DeepDataFlow/G2-FreeEDA/releases/tag/v2026.11.1) | `G2-FreeEDA-2026.11.1.tar.gz`: OpenROAD, OpenSTA, Yosys, Verilator, Magic, Netgen |
| G2-PDK | [v2026.11.2](https://github.com/DeepDataFlow/G2-PDK/releases/tag/v2026.11.2) | one tarball per PDK: `sky130`, `nangate45`, `asap7`. Take only the ones you use |

## Requirements

| | G2 and the Cadence flow | Open-source flow (G2-FreeEDA) |
|---|---|---|
| Linux x86-64 | glibc 2.28 or newer: RHEL / Rocky / Alma 8 or 9, Ubuntu 20.04+ | Yosys and Verilator need glibc 2.35: Ubuntu 22.04+, RHEL 10. OpenROAD and OpenSTA run from 2.28 |

Check with `ldd --version`. Also needed: `/usr/bin/tclsh`, `/bin/tcsh`, `/usr/bin/time` (GNU time),
`xterm` and an X display, `python3`, and a current Chrome, Firefox or
Edge. KLayout is needed only for the open flow's GDS stream-out. On Ubuntu:

```bash
sudo apt-get install -y tcl tcsh time xterm python3 vim-gtk3 klayout
```

On RHEL / Rocky / Alma (KLayout: [klayout.de](https://www.klayout.de/build.html)):

```bash
sudo dnf install -y tcl tcsh time xterm python3 gvim
```

## Install

```bash
cd ~/g2_download          # the directory with the downloaded files
bash install.sh /tools/g2    # any directory you can write
```

`install.sh` checks the host and the checksums, unpacks everything into
`/tools/g2/G2`, and creates the G2 system directory `/tools/g2/g2sys` (your
settings and projects go there). Option: `-port <n>` for the web port
(default: the first free one from 6003). Details, and how to install by
hand: `INSTALL.txt`.

## Start G2

From a desktop shell:

```bash
source /tools/g2/g2sys/g2.rc
g2
```

The server opens in an xterm and prints a login URL. Open it in the
browser. The server listens on `127.0.0.1` only; from another machine use
an SSH tunnel (`ssh -L 6003:localhost:6003 <host>`).

**Cadence tools** (only for the Cadence flow): tell G2 how your site
starts each tool in `/tools/g2/g2sys/tools.cfg` (the file has examples),
then check them:

```bash
sd -e tool-check
```

## First project

Open-source flow (sky130 gcd, no Cadence tools):

```bash
cd $G2_SYS; bash $G2_ROOT/demo_case/sky130/build.sh
cd projs/sky130/impl/gcd
sd -e 'block-chain v01'
```

Cadence flow (NanGate45 gcd, about 15 minutes):

```bash
cd $G2_SYS; bash $G2_ROOT/demo_case/nangate45/build.sh
cd projs/nangate45/impl/gcd
sd -e 'block-chain v01 -flows {syn dft apr rcx sta lec clp atpg ir} -syn genus -apr innovus -rcx quantus -sta tempus'
```

Refresh the G2 home page to see the project. The NanGate45 example also
contains a larger design, cva6 (a RISC-V core with memories).

## Documentation

After installing:

- User Manual: `/tools/g2/G2/g2/docs/manual/index.html` (getting started,
  every page and flow, the Cadence flow, bringing your own PDK, reading
  Innovus results, working with an AI agent)
- Admin Guide: `/tools/g2/G2/g2/docs/admin/index.html` (install, tools,
  platforms, compute)

## Video tutorials

The [Getting Started series](https://www.youtube.com/playlist?list=PLZvKK6r2180A)
on YouTube was recorded with G2 1.0. The install steps have changed (see
above); the pages, the flow and the ideas are the same.

| # | Video | Length |
|---|---|---|
| 0 | [Trailer: G2 in one minute](https://www.youtube.com/watch?v=DGXHipKGuOU) | 1:13 |
| 1 | [Install and launch](https://www.youtube.com/watch?v=2w3J3l5PeSk) (1.0 install) | 3:07 |
| 2 | [Build a Nangate45 demo project in one command](https://www.youtube.com/watch?v=iwAAUrzuFE8) | 3:55 |
| 3 | [RTL to GDS with Yosys, OpenROAD and OpenSTA](https://www.youtube.com/watch?v=saEB3l4aPWk) | 6:16 |
| 4 | [Design Data Management (DDM)](https://www.youtube.com/watch?v=GpVTZVLqKcw) | 2:26 |
| 5 | [Compare implementation runs side by side](https://www.youtube.com/watch?v=99AJz-IdMXw) | 4:15 |
| 6 | [Debug timing paths with tpath](https://www.youtube.com/watch?v=8SoFOXsoSHk) | 2:19 |
| 7 | [AI assistant for chip design flows](https://www.youtube.com/watch?v=EVPl3y4S0I8) | 3:09 |

## Troubleshooting

| Symptom | Fix |
|---|---|
| `install.sh`: checksum mismatch | A file is damaged; download it again. Files you did not download (unused PDKs) are fine. |
| `g2: command not found` | Run `source /tools/g2/g2sys/g2.rc` first. |
| No window appears after `g2` | Install `xterm` and make sure `$DISPLAY` is set. |
| The browser shows "Access denied" | Use the full `?token=...` URL printed in the G2 xterm. |
| ``version `GLIBC_2.35' not found`` | The host is too old for Yosys / Verilator: use Ubuntu 22.04+ or RHEL 10 for the open flow. |
| A Cadence tool is not found | Check `tools.cfg` with `sd -e tool-check`. |

## Questions and problems

- Questions, ideas, how do I ...: [Discussions](https://github.com/DeepDataFlow/G2/discussions).
- A problem in G2: run `sd -e g2-errors` in the G2 environment and put its
  output in an [issue](https://github.com/DeepDataFlow/G2/issues), with the
  page URL or directory and what you did.

Both are free. Help with your own project's design work is a paid
service: support@deepdataflow.com.

## License

G2 Community Edition is free to use under its own license (`LICENSE` in
the G2 package): for learning and teaching, personal projects, evaluation
by any company, academic research and open-source hardware. It is not
open-source software. A commercial product tape-out needs G2 Pro. The
tools in G2-FreeEDA and the PDKs in G2-PDK keep their own open-source
licenses.
