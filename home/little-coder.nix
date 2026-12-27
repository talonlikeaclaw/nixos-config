{ lib, pkgs, ... }:

let
  little-coder = pkgs.buildNpmPackage {
    pname = "little-coder";
    version = "1.21.0";

    src = pkgs.fetchFromGitHub {
      owner = "itayinbarr";
      repo = "little-coder";
      rev = "v1.21.0";
      hash = "sha256-3UV54BaieqIFEGcqa/Kjrlx+81FIysW/QX3Y039iDJY=";
    };

    dontNpmBuild = true;
    npmDepsFetcherVersion = 2;
    npmDepsHash = "sha256-xWf7Mp5PcDQ84ORStllpmKgJPDQUcq70RlIfl75Jcc4=";

    installPhase = ''
      runHook preInstall
      # Installing from a packed tarball drops the package-local
      # node-domexception file override, so ship the source tree with its
      # prefetched node_modules instead.
      mkdir -p "$out/lib/node_modules/little-coder" "$out/bin"
      cp -a . "$out/lib/node_modules/little-coder/"
      ln -s "$out/lib/node_modules/little-coder/bin/little-coder.mjs" "$out/bin/little-coder"
      runHook postInstall
    '';
  };
in
{
  home.packages = [ little-coder ];

  xdg.configFile."little-coder/models.json".text = builtins.toJSON {
    default = "unsloth/mudler/KAT-Coder-V2.5-Dev-APEX-GGUF";
    providers.unsloth = {
      name = "Unsloth Studio";
      api = "openai-completions";
      baseUrl = "http://192.168.0.30:8888/v1";
      apiKey = "$UNSLOTH_STUDIO_AUTH_TOKEN";
      models = [
        {
          id = "mudler/KAT-Coder-V2.5-Dev-APEX-GGUF";
          name = "KAT-Coder V2.5 Dev APEX";
          reasoning = false;
          input = [ "text" ];
          contextWindow = 262144;
          maxTokens = 4096;
          cost = {
            input = 0;
            output = 0;
            cacheRead = 0;
            cacheWrite = 0;
          };
        }
        {
          id = "unsloth/Qwen3.8-27B-GGUF";
          name = "Qwen3.8 27B";
          reasoning = true;
          input = [ "text" "image" ];
          contextWindow = 64256;
          maxTokens = 4096;
          compat.thinkingFormat = "qwen";
        }
        {
          id = "unsloth/Laguna-S-2.1-GGUF";
          name = "Laguna S 2.1";
          reasoning = true;
          input = [ "text" ];
          contextWindow = 64256;
          maxTokens = 4096;
          compat.thinkingFormat = "qwen-chat-template";
        }
      ];
    };
  };
}
