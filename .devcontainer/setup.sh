#!/usr/bin/env bash

show_help() {
  echo "Usage: $0 [--what/-w all|r|python|julia] [--force/-f] [--help/-h]"
  echo "  --what/-w: Specify what to initialise (default: all)."
  echo "    all: Initialise R (rig), Python (uv), and Julia (project)."
  echo "    r: Initialise R (rig)."
  echo "    python: Initialise Python (uv)."
  echo "    julia: Initialise Julia (project)."
  echo "  --force/-f: Force initialisation regardless of existing files."
  echo "  --help/-h: Show this help message."
}

initialise_r() {
  rig proj sync --locked
}

initialise_python() {
  if [ "$FORCE" = true ] || [ ! -f "requirements.txt" ]; then
    python3 -m venv .venv
    source .venv/bin/activate
    python3 -m pip install jupyter papermill
    python3 -m pip freeze > requirements.txt
  fi
}

initialise_uv() {
  if [ "$FORCE" = true ] || [ ! -f "uv.lock" ]; then
    uv init --no-package --vcs none --bare --no-readme --author-from none
    uv venv
    source .venv/bin/activate
    uv add jupyter papermill
    uv sync
  fi
}

initialise_julia() {
  if [ "$FORCE" = true ] || [ ! -f "Project.toml" ]; then
    julia -e 'using Pkg; Pkg.activate("."); Pkg.instantiate()'
    julia --project=. -e 'using Pkg; Pkg.add("IJulia")'
  fi
}

WHAT="all"
FORCE=false

while [[ "$#" -gt 0 ]]; do
  case $1 in
    --what|-w)
      WHAT="$2"
      shift
      ;;
    --force|-f)
      FORCE=true
      ;;
    --help|-h)
      show_help
      exit 0
      ;;
    *)
      echo "Unknown parameter passed: $1"
      show_help
      exit 1
      ;;
  esac
  shift
done

case $WHAT in
  all)
    initialise_r
    initialise_uv
    initialise_julia
    ;;
  r)
    initialise_r
    ;;
  python)
    initialise_uv
    ;;
  julia)
    initialise_julia
    ;;
  *)
    echo "Unknown option for --what: $WHAT"
    show_help
    exit 1
    ;;
esac
