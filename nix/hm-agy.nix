{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.jv.agy;

  # agy updates itself in the background. Under Nix the flake input owns the
  # version, and the store path is read-only.
  wrapAgy =
    pkgs.runCommand "agy" { nativeBuildInputs = [ pkgs.makeBinaryWrapper ]; }
      ''
        mkdir -p $out/bin
        makeBinaryWrapper ${lib.getExe cfg.package} $out/bin/agy \
          --set AGY_CLI_DISABLE_AUTO_UPDATE true
      '';
in
{
  options.jv.agy = {
    enable = lib.mkEnableOption "the Antigravity CLI";
    package = lib.mkOption {
      type = lib.types.package;
    };
    agentsMd = lib.mkOption {
      type = lib.types.path;
      description = "Linked as ~/.gemini/AGENTS.md.";
    };
  };

  # NOTE: one home, ~/.gemini, shared with the Antigravity app and IDE, so
  #       work and personal are not separate here as they are for Claude
  #       Code and Codex. This is accepted, and nothing works around it. agy
  #       has no variable like CLAUDE_CONFIG_DIR or CODEX_HOME (GEMINI_HOME
  #       is read only by its legacy conversation import). A fake $HOME
  #       would move its state, but not the Keychain sign-in, and the tools
  #       it spawns would see the fake $HOME too.
  config = lib.mkIf cfg.enable {
    home.packages = [ wrapAgy ];

    # Skills need no link here: agy reads ~/.agents/skills, which
    # hm-agents.nix fills.
    home.file.".gemini/AGENTS.md".source = cfg.agentsMd;
  };
}
