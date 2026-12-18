#!/bin/bash
# make_structured.sh <G2 project dir> <out dir>
# Copies a G2 project and removes what people wrote (README.md files, vars(notes)),
# so the agent sees only what the flow extracted by itself. Absolute paths to the
# project are kept: the run script mounts the copy at its own path, since G2 data
# links (DDM symlinks) are absolute.
set -e
src=$(readlink -f $1); out=$2; name=$(basename $src)
mkdir -p $out && cp -a $src $out/
find $out/$name -name README.md -delete
grep -rlI --null --include=.vars.tcl '^set vars(notes)' $out/$name | xargs -0 -r perl -0pi -e 's/^set vars\(notes\)\s+"(?:[^"\\]|\\.)*"/set vars(notes) ""/msg'
echo "structured data in $out/$name"
