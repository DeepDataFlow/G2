#!/bin/bash
# make_raw.sh <project impl/<block> dir> <out dir> <ver>...
# STAGES="genus innovus" (env) limits the copy to those stage dirs (default: all).
# Copies <ver>/<stage>/{log,rpt} only (no extracted results, no notes) and
# rewrites the project's absolute path to /data/runs, so the logs point inside
# the container and the agent cannot follow them back to the full project.
set -e
src=$(readlink -f $1); out=$2; shift 2
for v in "$@"; do
  for d in $(cd $src/$v && find ${STAGES:-.} -maxdepth 3 -type d \( -name log -o -name rpt \)); do
    mkdir -p $out/$v/$d && cp -a $src/$v/$d/. $out/$v/$d/
  done
done
# G2 page files (.vars.tcl, at.tcl) are not raw tool output
find $out \( -name .vars.tcl -o -name at.tcl \) -delete
grep -rlI --null "$src" $out | xargs -0 -r sed -i "s|$src|/data/runs|g"
proj=$(dirname $(dirname $src))
grep -rlI --null "$proj" $out | xargs -0 -r sed -i "s|$proj|/data/proj|g"
echo "raw data in $out; check: grep -rI '$proj' $out should print nothing"
