#!@bash@
# Runs VODKA's linux/@script@ with ~/.config/vodka/linux.env loaded. Variables
# already in the environment win over the file, e.g. `LARP_RT=off vodka game`.
set -euo pipefail

export PATH="@runtimePath@${PATH:+:$PATH}"

cfg=${VODKA_LINUX_ENV:-${XDG_CONFIG_HOME:-$HOME/.config}/vodka/linux.env}
if [[ -f $cfg ]]; then
  caller=$(export -p | grep -v '^declare -[a-zA-Z]*r')
  set -a
  # shellcheck source=/dev/null
  source "$cfg"
  set +a
  eval "$caller"
fi

exec @bash@ @share@/linux/@script@ "$@"
