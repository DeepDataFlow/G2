# config.sh: edit for your machine
RAW=/path/to/raw          # from make_raw.sh
STRUCT=/path/to/structured/proj   # parent dir of the project copy from make_structured.sh
NOTES=$STRUCT             # optional: a copy that keeps README.md / notes (arm "notes")
PROJ=$STRUCT              # path the structured copy is mounted at (= its own path)
G2_INSTALL=/path/to/g2ce  # dir with G2/ and g2sys/ from the CE install.sh
RUNS=$(dirname $(readlink -f ${BASH_SOURCE[0]}))/runs
CLAUDE_BIN=$(command -v claude)
CLAUDE_CRED=$HOME/.claude/.credentials.json
MODELS="opus sonnet"
ARMS="raw structured"
[ -f $(dirname ${BASH_SOURCE[0]})/config.local.sh ] && source $(dirname ${BASH_SOURCE[0]})/config.local.sh
