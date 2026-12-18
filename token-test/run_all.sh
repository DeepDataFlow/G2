#!/bin/bash
# run_all.sh <tag prefix>: 3 runs of every model x arm, 3 at a time
K=$(dirname $(readlink -f $0)); source $K/config.sh
p=${1:-r}
for n in 1 2 3; do
  for m in $MODELS; do for a in $ARMS; do echo "$a $m $p$n"; done; done
done | xargs -P 3 -L 1 $K/run_one.sh
echo done $(date)
