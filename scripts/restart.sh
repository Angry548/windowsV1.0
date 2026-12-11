#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

bash "$ROOT_DIR/scripts/stop.sh"
bash "$ROOT_DIR/scripts/start.sh"
