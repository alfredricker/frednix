{ config, pkgs, ... }:

let
  # Editor colors follow the penumbra theme. On every theme change Noctalia
  # renders two templates (user templates below) and the tiny extension here
  # serves them as the "Penumbra" color theme:
  #   base.json         UI colors, from the community "vscode" template
  #   color-theme.json  syntax colors, from templates/vscode.json in
  #                     brittfred-themes; it includes base.json
  # `_watch` makes VS Code reload the theme as soon as it changes.
  # The UI font (explorer, tabs) is the theme's font, through GTK.
  themeDir = "${config.xdg.stateHome}/penumbra/vscode";
  themesRepo = toString config.programs.penumbra.sources.brittfred.path;

  communityTemplates = pkgs.fetchFromGitHub {
    owner = "noctalia-dev";
    repo = "community-templates";
    rev = "a86865816f37812fd2838dea73a7b859d2b34832";
    hash = "sha256-Wc5LnxAbM6Mk4tmAsotbnnuJ9JsXchkyF72T8AVvNaY=";
  };

  # The upstream template always says "type": "dark"; follow the theme's mode.
  vscodeTemplate = pkgs.runCommand "noctalia-vscode-template.json" { } ''
    substitute ${communityTemplates}/vscode/vscode.json $out \
      --replace-fail '"type": "dark"' '"type": "{{ mode }}"'
  '';

  penumbraTheme = pkgs.vscode-utils.buildVscodeExtension {
    pname = "penumbra-theme";
    version = "1.0.0";
    vscodeExtPublisher = "penumbra";
    vscodeExtName = "penumbra-theme";
    vscodeExtUniqueId = "penumbra.penumbra-theme";
    dontUnpack = true;
    installPhase = ''
      dir="$out/$installPrefix"
      mkdir -p "$dir/themes"
      ln -s ${themeDir}/color-theme.json "$dir/themes/penumbra.json"
      ln -s ${themeDir}/base.json "$dir/themes/base.json"
      cat > "$dir/package.json" <<'JSON'
      {
        "name": "penumbra-theme",
        "displayName": "Penumbra",
        "publisher": "penumbra",
        "version": "1.0.0",
        "engines": { "vscode": "^1.70.0" },
        "categories": ["Themes"],
        "contributes": {
          "themes": [
            { "label": "Penumbra Dark", "uiTheme": "vs-dark", "path": "./themes/penumbra.json", "_watch": true },
            { "label": "Penumbra Light", "uiTheme": "vs", "path": "./themes/penumbra.json", "_watch": true }
          ]
        }
      }
      JSON
    '';
  };

  playwrightMcpRelay = pkgs.vscode-utils.extensionFromVscodeMarketplace {
    name = "playwright-mcp-relay";
    publisher = "vijaynirmal";
    version = "1.0.0";
    sha256 = "sha256-CB3RFKm/3EIQ2ObCg+lllOi9EM+LCc75s2+EFcHOpEQ=";
  };
in
{
  home.packages = [ pkgs.mononoki ];

  programs.vscode = {
    enable = true;
    package = pkgs.vscode;

    profiles.default.extensions = with pkgs.vscode-extensions; [
      # Python
      ms-python.python
      ms-python.debugpy

      # Rust
      rust-lang.rust-analyzer

      # TypeScript/React tooling (TS support is built into VS Code)
      dbaeumer.vscode-eslint
      esbenp.prettier-vscode

      # Next.js / Tailwind
      bradlc.vscode-tailwindcss

      # Go
      golang.go

      # Svelte
      svelte.svelte-vscode

      # nix
      jnoortheen.nix-ide

      # Theme
      penumbraTheme

      # rainbow csv
      mechatroner.rainbow-csv
    ];

    profiles.default.userSettings = {
      "chat.disableAIFeatures" = true; # disable built-in Copilot/chat
      # Pick Penumbra Dark or Light from the desktop's dark/light setting,
      # which the penumbra theme's mode sets.
      "window.autoDetectColorScheme" = true;
      "workbench.preferredDarkColorTheme" = "Penumbra Dark";
      "workbench.preferredLightColorTheme" = "Penumbra Light";
      "workbench.colorTheme" = "Penumbra Dark";
      "editor.fontFamily" = "'mononoki', monospace";
      "editor.fontSize" = 14;
      "editor.formatOnSave" = false;
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
      "[python]"."editor.defaultFormatter" = "ms-python.python";
      "[rust]"."editor.defaultFormatter" = "rust-lang.rust-analyzer";
      "[go]"."editor.defaultFormatter" = "golang.go";
      "[svelte]"."editor.defaultFormatter" = "svelte.svelte-vscode";
      "rust-analyzer.check.command" = "clippy";
      # Lighter rust-analyzer: don't index every crate up front (it indexes
      # on demand instead, so the first lookups are slower), and cap its
      # worker threads (24 cores here).
      "rust-analyzer.cachePriming.enable" = false;
      "rust-analyzer.numThreads" = 8;
    };
  };

  programs.noctalia.settings.theme.templates.user = {
    vscode_base = {
      input_path = "${vscodeTemplate}";
      output_path = "${themeDir}/base.json";
    };
    # After base.json: VS Code reloads when this one changes.
    vscode = {
      input_path = "${themesRepo}/templates/vscode.json";
      output_path = "${themeDir}/color-theme.json";
      index = 1;
    };
  };

  # Noctalia writes the theme files atomically, so their folder must exist.
  home.activation.penumbraVscodeDir = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${themeDir}
  '';
}
