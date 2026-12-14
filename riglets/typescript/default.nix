self:
{ pkgs, ... }:
let
  # pi-lsp-tools cannot send initializationOptions to tls. This stdio
  # proxy injects the Effect language-service plugin when the current
  # workspace has @effect/language-service installed.
  elsTlsShim = pkgs.writeText "els-tls-shim.mjs" ''
    import { spawn } from "node:child_process";
    import { existsSync } from "node:fs";
    import path from "node:path";

    const elsDir = path.join(process.cwd(), "node_modules", "@effect", "language-service");
    const hasEls = existsSync(path.join(elsDir, "package.json"));
    const server = process.env.TYPESCRIPT_LANGUAGE_SERVER;
    if (!server) throw new Error("TYPESCRIPT_LANGUAGE_SERVER is not set");

    const child = spawn(server, process.argv.slice(2), {
      stdio: ["pipe", "pipe", "pipe"],
    });
    child.stdout.pipe(process.stdout);
    child.stderr.pipe(process.stderr);
    child.on("exit", (code) => process.exit(code ?? 1));

    let pending = Buffer.alloc(0);
    let injected = false;
    const frame = (body) => "Content-Length: " + Buffer.byteLength(body) + "\r\n\r\n" + body;

    process.stdin.on("data", (chunk) => {
      pending = Buffer.concat([pending, chunk]);
      for (;;) {
        const sep = pending.indexOf("\r\n\r\n");
        if (sep < 0) return;
        const header = pending.subarray(0, sep).toString("latin1");
        const m = header.match(/Content-Length:\s*(\d+)/i);
        if (!m) { pending = pending.subarray(sep + 4); continue; }
        const len = Number(m[1]);
        const start = sep + 4;
        if (pending.length < start + len) return;
        let body = pending.subarray(start, start + len).toString("utf8");
        pending = pending.subarray(start + len);
        if (!injected && hasEls) {
          try {
            const msg = JSON.parse(body);
            if (msg.method === "initialize") {
              injected = true;
              const io = msg.params?.initializationOptions ?? {};
              io.plugins = [
                ...(io.plugins ?? []),
                {
                  name: "@effect/language-service",
                  location: elsDir,
                  enableForWorkspaceTypeOperation: true,
                },
              ];
              msg.params = { ...(msg.params ?? {}), initializationOptions: io };
              body = JSON.stringify(msg);
            }
          } catch { /* malformed frame: pass through untouched */ }
        }
        child.stdin.write(frame(body));
      }
    });
    process.stdin.on("end", () => child.stdin.end());
  '';

  typescriptLanguageServer = pkgs.writeShellScriptBin "typescript-language-server" ''
    export TYPESCRIPT_LANGUAGE_SERVER="${pkgs.typescript-language-server}/bin/typescript-language-server"
    exec ${pkgs.nodejs_24}/bin/node ${elsTlsShim} "$@"
  '';
in
{
  config.riglets.typescript = {
    tools = [
      pkgs.nodejs_24
      pkgs.pnpm
      pkgs.typescript
      typescriptLanguageServer
    ];
    meta = {
      description = "Node 24, pnpm and TypeScript tooling, plus conventions for TypeScript work";
      intent = "cookbook";
      disclosure = "lazy";
      status = "experimental";
      version = "0.2.0";
      whenToUse = [
        "Building, testing or type-checking a TypeScript/Node project"
        "Managing dependencies in a pnpm workspace"
      ];
      keywords = [ "typescript" "node" "pnpm" "monorepo" "effect" ];
    };
    docs = ./docs;
  };
}
