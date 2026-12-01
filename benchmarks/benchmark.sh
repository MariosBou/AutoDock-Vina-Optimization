#!/usr/bin/env bash
# Usage: benchmark.sh <input_folder> <results_folder> <baseline_exe> [<other_exe>...]
# Executables must be named vina_<version>.
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "usage: $0 <input_folder> <results_folder> <baseline_exe> [<other_exe>...]" >&2
  exit 1
fi

input=$(realpath "$1")
mkdir -p "$2"
results=$(realpath "$2")
shift 2
exes=()
for exe in "$@"; do exes+=("$(realpath -e "$exe")"); done

# On WSL the "perf" wrapper does not match the kernel, so use the installed binary
PERF=$(ls /usr/lib/linux-tools/*/perf 2>/dev/null | tail -1 || true)
PERF=${PERF:-perf}

ARGS="--receptor receptor.pdbqt --ligand 1iep_ligand.pdbqt --config receptor.box.txt --seed 125 --exhaustiveness 32"
CORE=task-clock,cycles,instructions,branches,branch-misses
CACHE=task-clock,L1-dcache-loads,L1-dcache-load-misses,cache-references,cache-misses

cd "$input"
echo "Creating the reference output with $(basename "${exes[0]}")"
"${exes[0]}" $ARGS --out "$results/reference.pdbqt" > /dev/null

run() {  # group round events exe
  local version=${4##*/vina_}
  sleep 30
  "$PERF" stat -o "$results/$1_${version}_$2.txt" -e "$3" -- "$4" $ARGS --out "$results/bench.pdbqt" > /dev/null
  if cmp -s "$results/reference.pdbqt" "$results/bench.pdbqt"; then
    echo "$1 $version $2: identical"
  else
    echo "$1 $version $2: DIFFERENT"
  fi
}

# Rotate the order so that no version always runs first
round() {  # group round events
  local n=${#exes[@]} k
  for ((k = 0; k < n; k++)); do
    run "$1" "$2" "$3" "${exes[(k + $2 - 1) % n]}"
  done
}

for i in 1 2 3 4 5; do round core "$i" "$CORE"; done
for i in 1 2 3; do round cache "$i" "$CACHE"; done
