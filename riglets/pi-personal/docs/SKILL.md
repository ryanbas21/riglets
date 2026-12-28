---
name: pi-personal
summary: Personal Pi preferences, extension set, model-router configuration, and automatic Headroom proxy support.
---

# Pi Personal

This riglet supplies personal Pi defaults and extensions. It replaces `context-mode` with `pi-blackhole` for deterministic compaction and session-aware memory.

## Automatic Headroom proxy

`config/.pi/agent/extensions/headroom-proxy.ts` starts a local Headroom cache-mode proxy when Pi starts and stops only the child it created when Pi shuts down or reloads.

To route an Anthropic-compatible Pi provider through it:

1. Ensure `headroom` is available on `PATH` (install with `uv tool install headroom` if absent).
2. Set the target provider's Pi `baseUrl` to `http://127.0.0.1:8789`.
3. For an Anthropic-compatible gateway rather than the Anthropic API, export `PI_HEADROOM_ANTHROPIC_API_URL` with its upstream URL.
4. Restart Pi or run `/reload`.

Without `PI_HEADROOM_ANTHROPIC_API_URL`, the proxy uses `https://api.anthropic.com`. The proxy enables Headroom user-scoped persistent memory. Pi Blackhole retains responsibility for session compaction and session-aware observational memory.

Do not add a second Headroom Pi tool-output extension: it duplicates proxy processing and can conflict with other context hooks.
