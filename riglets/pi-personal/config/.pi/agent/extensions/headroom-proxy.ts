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
    const settle = (value: boolean) => {
      socket.removeAllListeners();
      socket.destroy();
      resolve(value);
    };

    socket.once("connect", () => settle(true));
    socket.once("error", () => settle(false));
    socket.setTimeout(750, () => settle(false));
  });

const waitUntilListening = async (): Promise<boolean> => {
  const deadline = Date.now() + startupTimeoutMs;

  while (Date.now() < deadline) {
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

    child = spawn(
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
    ownsProxy = true;

    if (await waitUntilListening()) {
      ctx.ui.setStatus("headroom-proxy", `ready :${port}`);
      return;
    }

    child.kill("SIGTERM");
    child = undefined;
    ownsProxy = false;
    ctx.ui.setStatus("headroom-proxy", "failed");
    ctx.ui.notify(
      `Headroom proxy did not start on ${host}:${port}; check that headroom is on PATH.`,
      "error",
    );
  });

  pi.on("session_shutdown", async (_event, ctx) => {
    ctx.ui.setStatus("headroom-proxy", undefined);
    if (!ownsProxy || !child || child.exitCode !== null) return;

    child.kill("SIGTERM");
    child = undefined;
    ownsProxy = false;
  });
}
