# Token test: an AI agent reading raw EDA reports vs structured results

Measure how many tokens, how much money and how much time an AI coding agent
(Claude Code) spends on one everyday chip-implementation task, with and without
results that the flow extracted for it, and check how many of the numbers in its
answer are right.

The task: compare two implementation runs of the same block (synthesis + APR,
every stage) and write a one-page HTML report saying which run is better.

No design data, reports or answer key are included: you run it on your own runs.

## Arms

| Arm | What the agent sees |
|---|---|
| `raw` | `log/` and `rpt/` of every stage, as the tools wrote them |
| `structured` | the same runs inside a G2 project: per stage a small file with the values the flow extracted (QoR, error count, checklist results), a one-line-per-step flow log, and an `AGENTS.md` that says where things are. Files people wrote (`README.md`, notes) are removed |
| `notes` | optional: `structured` with the people-written files kept |

Each run is a fresh `claude -p` session in its own Docker container: the
container mounts only that arm's data, a fresh HOME (only the login file) and an
empty work dir; `/usr` comes read-only from the host for `python3`, `zcat`,
`grep`.

## Files

| File | Use |
|---|---|
| `prompt-raw.txt`, `prompt-structured.txt` | the task; identical except the line that says where the data is |
| `make_raw.sh` | copy `log/` + `rpt/` of each stage, rewrite the project path to `/data/runs` |
| `make_structured.sh` | copy a G2 project, remove `README.md` files and notes |
| `config.sh` | paths and models; put your values in `config.local.sh` |
| `run_one.sh <arm> <model> <tag>` | one run; writes `runs/<arm>-<model>-<tag>/` |
| `run_all.sh [prefix]` | 3 runs of every model x arm, 3 at a time |
| `truth.py` | answer key from the values the flow extracted |
| `score.py <truth.json> <runs> [prefix]` | tokens, cost, wall time, turns, numbers found |
| `summary.py` | means per model and arm, cost range, every run's score |

## Steps

```sh
STAGES="genus innovus" ./make_raw.sh /proj/impl/myblock /data/tt/raw v1 v2
./make_structured.sh /proj /data/tt/structured
cp config.sh config.local.sh        # edit the paths
./run_one.sh raw sonnet t1          # one trial first
./run_all.sh r
./truth.py /proj/impl/myblock v1 v2 > truth.json
./score.py truth.json runs r | ./summary.py
```

Edit the version names and the stage list in the two prompts and in `truth.py`
to match your runs. Docker must be usable by your user (`docker run` without
sudo; or wrap the calls in `sg docker -c`).

Login: the container uses `ANTHROPIC_API_KEY` if it is set, else mounts your
`~/.claude/.credentials.json`.

## Pitfalls we hit

- **Isolation.** In our first trial the `raw` agent found the full project's
  absolute path in a log and went to read the project's notes. Run every arm in
  its own container, rewrite absolute paths in the copied logs, and keep the
  transcripts (`runs/*/home/.claude/projects/`) to check what each run opened.
- **Page files in raw copies.** Tool `log/` and `rpt/` dirs inside a G2 project
  hold G2's own page files; `make_raw.sh` removes them so the raw arm has only
  tool output.
- **Multi-line notes.** Notes can span lines; remove the whole value, not the
  first line.
- **Number spellings.** `1,059,705` / `1.06M`, and the Unicode minus `−`: our
  first scorer marked a fully correct report as 42 values wrong because of the
  minus sign.
- **Definitions.** Runtime from a tool's own log and from an outside timer
  differ; a synthesis tool's own WNS and an STA run on its netlist differ. Score
  only values with one definition, and say which.
- **Variance.** With 3 runs per group our token saving for one model moved from
  62 % to 34 % between two rounds. Report ranges, not one average.

## What the score cannot tell you

It counts answer-key values that appear in the report. It does not catch extra
wrong numbers or a wrong conclusion: read a few reports yourself.

## License

MIT, see [LICENSE](LICENSE). It covers the files in this folder only; G2 itself has its own license.
