#!/usr/bin/env bash
# Hindsight API server, kept alive by ai.hoon.hindsight.plist.
# Reuses the `hermes` embedded profile on purpose: same pg0 database, same
# port 9177, so pi's MCP endpoint (/mcp/pi) and the hermes agent share one
# server process instead of fighting over the port.
set -euo pipefail

set -a
. "$HOME/.hindsight/profiles/hermes.env"
set +a

# The profile's ONNX embedding block is an unused experiment: it downloads a
# model from HF (blocked on this host) and its vectors would not match the
# bge-small vectors already stored in the hermes bank. Drop it so the daemon
# keeps its default local provider and one vector space serves both banks.
unset HINDSIGHT_API_EMBEDDINGS_PROVIDER HINDSIGHT_API_EMBEDDINGS_ONNX_MODEL_ID \
	HINDSIGHT_API_EMBEDDINGS_ONNX_DIMENSIONS HINDSIGHT_API_EMBEDDINGS_ONNX_MAX_TOKENS \
	HINDSIGHT_API_EMBEDDINGS_ONNX_POOLING HINDSIGHT_API_EMBEDDINGS_ONNX_NORMALIZE

# Points at the pg0 instance the hermes agent already populated; without it
# the daemon creates a fresh empty database named "hindsight".
export HINDSIGHT_API_DATABASE_URL=pg0://hindsight-embed-hermes

# The embedding + reranker models are already in the HF cache and this host
# cannot reach the Hub, which makes startup hang until its 300s timeout.
export HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1

# Version pinned to match the installed `hindsight` CLI; bump both together.
exec /opt/homebrew/bin/uvx hindsight-api@0.10.3 --port "${HINDSIGHT_API_PORT:-9177}"
