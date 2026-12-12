_:
{ pkgs, lib, ... }:
{
  config.riglets.ocaml = {
    tools = [
      pkgs.opam
      pkgs.gnumake
      pkgs.gcc
      pkgs.git
      pkgs.curl
      pkgs.unzip
      pkgs.bzip2
      pkgs.gnupatch
      pkgs.rsync
      pkgs.m4
      pkgs.pkg-config
      pkgs.nodejs_24
    ] ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.bubblewrap;

    meta = {
      description = "opam, OCaml and Melange conventions, with project-local compiler and build tools";
      intent = "cookbook";
      status = "experimental";
      version = "0.3.0";
      whenToUse = [
        "Building, testing or formatting an OCaml project"
        "Setting up an opam switch for an OCaml project"
        "Compiling OCaml to JavaScript with Melange"
        "Developing full-stack OCaml applications with a JavaScript frontend"
      ];
      keywords = [ "ocaml" "melange" "javascript" "dune" "opam" "switch" ];
    };

    docs = ./docs;
  };
}
