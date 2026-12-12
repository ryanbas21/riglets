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
    ] ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.bubblewrap;

    meta = {
      description = "opam bootstrap and OCaml conventions; compiler and tools come from the project's opam switch";
      intent = "cookbook";
      status = "experimental";
      version = "0.2.0";
      whenToUse = [
        "Building, testing or formatting an OCaml project"
        "Setting up an opam switch for an OCaml project"
      ];
      keywords = [ "ocaml" "dune" "opam" "switch" ];
    };

    docs = ./docs;
  };
}
