import { spawn, type ChildProcess } from "node:child_process";
import { createConnection } from "node:net";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const host = "127.0.0.1";
const port = 8789;
const startupTimeoutMs = 15_000;
const defaultUpstream = "https://api.anthropic.com";

const isListening = (): Promise<boolean> =>
  new Promise((resolve) => {
    const socket = createConnection({ host, port });
    let settled = false;
    const settle = (value: boolean) => {
      if (settled) return;
      settled = true;
      socket.removeAllListeners();
      socket.destroy();
      resolve(value);
    };

    socket.once("connect", () => settle(true));
    socket.once("error", () => settle(false));
    socket.setTimeout(750, () => settle(false));
  });

const waitUntilListening = async (
  child: ChildProcess,
  hasSpawnError: () => boolean,
): Promise<boolean> => {
  const deadline = Date.now() + startupTimeoutMs;

  while (Date.now() < deadline) {
    // Do not spend the full startup timeout waiting for a process that has
    // already failed to spawn or exited.
    if (hasSpawnError() || child.exitCode !== null || child.signalCode !== null) {
      return false;
    }
    if (await isListening()) return true;
    await new Promise((resolve) => setTimeout(resolve, 200));
  }

  return false;
};

export default function headroomProxy(pi: ExtensionAPI) {
  let child: ChildProcess | undefined;
  let ownsProxy = false;

  pi.on("session_start", async (_event, ctx) => {
    const upstream = process.env.PI_HEADROOM_ANTHROPIC_API_URL ?? defaultUpstream;

    if (await isListening()) {
      ctx.ui.setStatus("headroom-proxy", `shared :${port}`);
      return;
    }

    let spawnError = false;
    const process = spawn(
      "headroom",
      [
        "proxy",
        "--host",
        host,
        "--port",
        String(port),
        "--mode",
        "cache",
        "--anthropic-api-url",
        upstream,
        "--memory",
        "--memory-storage",
        "user",
        "--no-subscription-tracking",
      ],
      { stdio: "ignore", detached: false },
    );
    child = process;
    ownsProxy = true;

    // spawn() reports missing executables and other launch failures via an
    // asynchronous error event. Always handle it to avoid an uncaught error.
    process.once("error", () => {
      spawnError = true;
    });

    if (await waitUntilListening(process, () => spawnError)) {
      ctx.ui.setStatus("headroom-proxy", `ready :${port}`);
      return;
    }

    if (process.exitCode === null && process.signalCode === null && !spawnError) {
      process.kill("SIGTERM");
    }
    if (child === process) child = undefined;
    ownsProxy = false;
    ctx.ui.setStatus("headroom-proxy", "failed");
    ctx.ui.notify(
      `Headroom proxy failed to start on ${host}:${port}; verify that headroom is installed and on PATH.`,
      "error",
    );
  });

  pi.on("session_shutdown", async (_event, ctx) => {
    ctx.ui.setStatus("headroom-proxy", undefined);
    const ownedChild = child;
    child = undefined;
    if (!ownsProxy || !ownedChild) return;

    ownsProxy = false;
    if (ownedChild.exitCode === null && ownedChild.signalCode === null) {
      ownedChild.kill("SIGTERM");
    }
  });
}
