#!/usr/bin/env bash
set -euo pipefail

BIN="$1"
out="$("$BIN" version)"
echo "$out"
echo "$out" | grep -q "Consul v1.16.6"
