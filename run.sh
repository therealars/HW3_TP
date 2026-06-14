#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$PROJECT_DIR/data"
LOCAL_DATA_DIR="$PROJECT_DIR/local_data"
GENERATOR_IMAGE="nike-shoes-generator:latest"
REPORTER_IMAGE="nike-shoes-reporter:latest"

cd "$PROJECT_DIR"

usage() {
  cat <<USAGE
Usage: ./run.sh <command>

Commands:
  build_generator    Build Docker image for the Python data generator
  run_generator      Generate data/data.csv through the generator container
  create_local_data  Generate local_data/data.csv without Docker
  build_reporter     Build Docker image for the Node.js HTML reporter
  run_reporter       Generate data/report.html through the reporter container
  structure          Print project file and directory structure
  clear_data         Delete generated .csv and .html files from data/
  inside_generator   Show mounted /data directory from inside generator container
  inside_reporter    Show mounted /data directory from inside reporter container
USAGE
}

ensure_data_dir() {
  mkdir -p "$DATA_DIR"
}

case "${1:-}" in
  build_generator)
    docker build -f Dockerfile.generator -t "$GENERATOR_IMAGE" .
    ;;

  run_generator)
    ensure_data_dir
    docker run --rm -v "$DATA_DIR:/data" "$GENERATOR_IMAGE"
    ;;

  create_local_data)
    mkdir -p "$LOCAL_DATA_DIR"
    python3 generate.py "$LOCAL_DATA_DIR"
    echo "Created $LOCAL_DATA_DIR/data.csv"
    ;;

  build_reporter)
    docker build -f Dockerfile.reporter -t "$REPORTER_IMAGE" .
    ;;

  run_reporter)
    ensure_data_dir
    if [ ! -f "$DATA_DIR/data.csv" ]; then
      echo "Missing $DATA_DIR/data.csv. Run ./run.sh run_generator first."
      exit 1
    fi
    docker run --rm -v "$DATA_DIR:/data" "$REPORTER_IMAGE"
    ;;

  structure)
    find . -print | sort
    ;;

  clear_data)
    ensure_data_dir
    find "$DATA_DIR" -maxdepth 1 -type f \( -name "*.csv" -o -name "*.html" \) -delete
    echo "Data directory cleared: $DATA_DIR"
    ;;

  inside_generator)
    ensure_data_dir
    docker run --rm -v "$DATA_DIR:/data" "$GENERATOR_IMAGE" sh -c 'python /app/generate.py /data >/dev/null && echo "Files in /data:" && ls -la /data && echo && echo "CSV preview:" && sed -n "1,6p" /data/data.csv'
    ;;

  inside_reporter)
    ensure_data_dir
    docker run --rm -v "$DATA_DIR:/data" "$REPORTER_IMAGE" sh -c 'echo "Files in /data:" && ls -la /data && if [ -f /data/data.csv ]; then echo; echo "CSV preview:"; sed -n "1,6p" /data/data.csv; fi'
    ;;

  ""|-h|--help|help)
    usage
    ;;

  *)
    echo "Unknown command: $1"
    usage
    exit 1
    ;;
esac
