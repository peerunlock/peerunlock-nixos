{
  description = "Optional coding agent for PeerUnlock Nix distribution";

  inputs = {
    project.url = "path:../..";
    nixpkgs.follows = "project/nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";

    jailed-agents = {
      url = "github:andersonjoseph/jailed-agents";
      inputs.llm-agents.follows = "llm-agents";
    };
  };

  outputs = { nixpkgs, jailed-agents, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          jailedCodex =
            jailed-agents.lib.${system}.makeJailedCodex {
              extraPkgs = with pkgs; [
                python3
                binutils
                file
              ];
            };
        in
        {
          default = jailedCodex;
          jailed-codex = jailedCodex;
        });
    };

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };
}

