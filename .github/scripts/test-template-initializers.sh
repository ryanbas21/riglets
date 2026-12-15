#!/usr/bin/env bash
# Exercise each template initializer in an isolated project with mocked tools.
# This checks real script behavior without contacting package registries.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
tmp_root="$(mktemp -d)"
trap 'rm -rf "$tmp_root"' EXIT

mock_bin="$tmp_root/bin"
mkdir -p "$mock_bin"

cat > "$mock_bin/mock-tool" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
tool="$(basename "$0")"
case "$tool" in
  cabal)
    printf 'name: mock-project\n' > mock-project.cabal
    ;;
  pnpm)
    case "${1:-} ${2:-}" in
      "init --yes")
        printf '{"name":"mock-project"}\n' > package.json
        ;;
      "add -D")
        mkdir -p node_modules/.bin
        printf '#!/usr/bin/env sh\nexit 0\n' > node_modules/.bin/rescript
        chmod +x node_modules/.bin/rescript
        ;;
      "add @rescript/runtime") : ;;
      *) echo "unexpected pnpm arguments: $*" >&2; exit 1 ;;
    esac
    ;;
  opam)
    case "${1:-}" in
      var) test -f "$OPAM_STATE" ;;
      init) touch "$OPAM_STATE" ;;
      switch) mkdir -p _opam ;;
      install) : ;;
      env) : ;;
      *) echo "unexpected opam arguments: $*" >&2; exit 1 ;;
    esac
    ;;
  gleam)
    test "${1:-}" = new
    mkdir -p "$2/src"
    printf 'name = "%s"\n' "$2" > "$2/gleam.toml"
    printf 'pub fn main() { Nil }\n' > "$2/src/main.gleam"
    ;;
  spago)
    test "${1:-}" = init
    printf 'package:\n  name: mock-project\n' > spago.yaml
    ;;
  elm)
    test "${1:-}" = init
    read -r answer
    test "$answer" = y
    printf '{"type":"application"}\n' > elm.json
    ;;
  *) echo "unknown mock tool: $tool" >&2; exit 1 ;;
esac
MOCK
chmod +x "$mock_bin/mock-tool"
for tool in cabal pnpm opam gleam spago elm; do
  ln -s mock-tool "$mock_bin/$tool"
done

export PATH="$mock_bin:$PATH"
export HOME="$tmp_root/home"
mkdir -p "$HOME"
export OPAM_STATE="$tmp_root/opam-root"

# Every template must actually invoke its initializer from the dev-shell hook.
for template in haskell typescript ocaml gleam purescript rescript elm; do
  flake="$repo_root/templates/$template/flake.nix"
  grep -Fq 'bash "$PWD/scripts/riglets-init"' "$flake"
  if [[ "$template" == ocaml ]]; then
    grep -Fq 'opam env --switch=.' "$flake"
  elif grep -Fq 'opam env --switch=.' "$flake"; then
    echo "Unexpected opam activation in $template template" >&2
    exit 1
  fi
done

run_fresh() {
  local template="$1"
  local project="$tmp_root/$template"
  mkdir -p "$project"
  (
    cd "$project"
    bash "$repo_root/templates/$template/scripts/riglets-init"
    case "$template" in
      haskell) test -f mock-project.cabal ;;
      typescript) test -f package.json ;;
      ocaml) test -f _opam/.riglets-init-complete ;;
      gleam) test -f gleam.toml && test -f src/main.gleam ;;
      purescript) test -f spago.yaml ;;
      rescript) test -f package.json && test -f rescript.json && test -x node_modules/.bin/rescript ;;
      elm) test -f elm.json ;;
    esac
    # Snapshot generated files, then prove a second entry is idempotent.
    find . -type f -print0 | sort -z | xargs -0 sha256sum > "$tmp_root/$template.first"
    bash "$repo_root/templates/$template/scripts/riglets-init"
    find . -type f -print0 | sort -z | xargs -0 sha256sum > "$tmp_root/$template.second"
    diff -u "$tmp_root/$template.first" "$tmp_root/$template.second"
  )
  echo "PASS: $template initializes and is idempotent"
}

run_existing() {
  local template="$1"
  local marker="$2"
  local project="$tmp_root/existing-$template"
  mkdir -p "$project"
  printf 'preserve this file\n' > "$project/$marker"
  (
    cd "$project"
    bash "$repo_root/templates/$template/scripts/riglets-init"
    test "$(cat "$marker")" = "preserve this file"
  )
  echo "PASS: $template preserves existing $marker"
}

run_fresh haskell
run_fresh typescript
run_fresh ocaml
run_fresh gleam
run_fresh purescript
run_fresh rescript
run_fresh elm

run_existing haskell existing.cabal
run_existing typescript package.json
run_existing gleam gleam.toml
run_existing purescript spago.yaml
run_existing elm elm.json

# ReScript only creates its package manifest/config when missing; existing
# files must survive even though the local compiler installation is checked.
project="$tmp_root/existing-rescript"
mkdir -p "$project"
printf '{"name":"keep-me"}\n' > "$project/package.json"
printf '{"name":"keep-me"}\n' > "$project/rescript.json"
(
  cd "$project"
  bash "$repo_root/templates/rescript/scripts/riglets-init"
  grep -q 'keep-me' package.json
  grep -q 'keep-me' rescript.json
)
echo "PASS: rescript preserves existing manifests"

# OCaml's root setup is intentionally one-time per user; its project switch
# and local tools marker are created in the project, not the host shell config.
test -f "$OPAM_STATE"
test -f "$tmp_root/ocaml/_opam/.riglets-init-complete"
echo "PASS: OCaml root and project-local switch are isolated"

# Initializers must not modify host shell startup files.
test -z "$(find "$HOME" -type f -print -quit)"
echo "PASS: no host shell startup files modified"
