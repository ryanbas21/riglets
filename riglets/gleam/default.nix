_:
{ pkgs, ... }:
{
  config.riglets.gleam = {
    tools = [
      pkgs.gleam
      pkgs.erlang
      pkgs.nodejs_24
    ];

    meta = {
      description = "Gleam compiler, Erlang/OTP and Node.js, plus conventions for Gleam development";
      intent = "cookbook";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Building, testing, formatting or running a Gleam project"
        "Developing Gleam applications for the Erlang virtual machine"
        "Compiling Gleam projects to JavaScript"
      ];
      keywords = [ "gleam" "erlang" "beam" "javascript" "node" ];
    };

    docs = ./docs;
  };
}
