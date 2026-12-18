#!/bin/bash
# run_one.sh <arm raw|structured|notes> <model> <tag>
# One headless Claude Code run in a fresh Docker container. The container sees
# only the data of its arm, a fresh HOME (only the login file) and a work dir;
# /usr comes read-only from the host (python3, zcat, grep, ...).
# Settings come from env (see config.sh): RAW STRUCT NOTES G2_INSTALL RUNS
#   CLAUDE_BIN (the claude executable) CLAUDE_CRED (~/.claude/.credentials.json)
#   or ANTHROPIC_API_KEY.
K=$(dirname $(readlink -f $0)); source $K/config.sh
arm=$1; model=$2; tag=$3
R=$RUNS/$arm-$model-$tag; rm -rf $R; mkdir -p $R/work $R/home/.claude
B=(-v /usr:/usr:ro -v /etc/ssl:/etc/ssl:ro -v /etc/ca-certificates:/etc/ca-certificates:ro
   -v $R/home:/home/agent -v $(readlink -f $CLAUDE_BIN):/opt/claude/claude:ro -v $R/work:/work -w /work)
ENV=(HOME=/home/agent LANG=C.UTF-8 TERM=dumb PATH=/opt/claude:/usr/bin:/bin)
if [ -n "$ANTHROPIC_API_KEY" ]; then ENV+=(ANTHROPIC_API_KEY=$ANTHROPIC_API_KEY)
else touch $R/home/.claude/.credentials.json; B+=(-v $CLAUDE_CRED:/home/agent/.claude/.credentials.json); fi
case $arm in
  raw) B+=(-v $RAW:/data/runs:ro); prompt=$K/prompt-raw.txt ;;
  structured|notes)
    src=$STRUCT; [ $arm = notes ] && src=$NOTES
    # the G2 CE install, mounted at its own path; AGENTS.md + skills from the install
    G=$G2_INSTALL/G2/g2
    B+=(-v $G2_INSTALL/G2:$G2_INSTALL/G2:ro -v $G2_INSTALL/g2sys:/g2sys -v $src:$PROJ -v $G/aiagent:/g2agent:ro)
    printf '@/g2agent/AGENTS.md\n' > $R/work/CLAUDE.md; ln -s /g2agent/AGENTS.md $R/work/AGENTS.md
    mkdir -p $R/work/.claude; ln -s /g2agent/skills $R/work/.claude/skills
    ENV+=(G2_ROOT=$G G2_USER=$G2_INSTALL/G2/g2_user G2_SYS=/g2sys G2_FREE=$G2_INSTALL/G2/free G2_PDK=$G2_INSTALL/G2/pdk
          G2_TCLSH=$G/tcl/bin/tclsh8.6 TCL_LIBRARY=$G/tcl/lib/tcl8.6 TCLLIBPATH=$G/tcllib LD_LIBRARY_PATH=$G/tcl/lib
          PATH=/opt/claude:$G/bin:/usr/bin:/bin)
    prompt=$K/prompt-structured.txt ;;
  *) echo "arm: raw | structured | notes"; exit 1 ;;
esac
EA=(); for e in "${ENV[@]}"; do EA+=(-e "$e"); done
start=$(date +%s)
docker run --rm -i --user $(id -u):$(id -g) "${EA[@]}" "${B[@]}" ubuntu:24.04 \
  claude -p "$(sed "s|@PROJ@|$PROJ|" $prompt)" --model $model --output-format json \
  --permission-mode acceptEdits --allowedTools "Read Glob Grep Write Bash" \
  --disallowedTools "Bash(*run.csh*) Bash(innovus*) Bash(genus*) Bash(tempus*)" \
  > $R/result.json 2> $R/stderr.log < /dev/null
echo "wall $(( $(date +%s) - start ))" > $R/wall.txt
