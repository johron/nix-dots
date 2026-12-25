{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  noArrows = {
    up = "no_op";
    down = "no_op";
    left = "no_op";
    right = "no_op";
  };

  mkWebLang = name: ext: {
    inherit name;
    language-servers = [
      "typescript-language-server"
      "biome"
    ];
    auto-format = true;
    formatter = {
      command = lib.getExe pkgs.biome;
      args = [
        "format"
        "--stdin-file-path=stdin.${ext}"
      ];
    };
  };

  useSteel = false;
in
{
  imports = [
    ./darcula-intellij.nix
    inputs.helix-plugins.homeManagerModules.default
  ];

  home.packages = with pkgs; [
    typescript-language-server
    biome
  ];

  xdg.configFile."helix/init.scm" = lib.mkIf useSteel {
    source = ./steel/init.scm;
  };

  programs.helix = {
    enable = true;
    defaultEditor = true;

    package = if useSteel then pkgs.steelix else pkgs.helix;

    plugins = lib.mkIf useSteel (
      with pkgs.helixPlugins;
      [
        grove-hx
      ]
    );

    extraPackages = with pkgs; [
      lua-language-server
      stylua

      typescript
      typescript-language-server
      biome

      vscode-langservers-extracted

      basedpyright
      ruff

      gopls
      delve

      rust-analyzer

      nil
      nixfmt

      steel-language-server

      prisma-language-server

      tailwindcss-language-server

      prettier

      zls

      (pkgs.callPackage ./kotlin-lsp.nix { })
    ];

    settings = {
      theme = "darcula_intellij";

      editor = {
        default-yank-register = "+";
        line-number = "relative";
        bufferline = "always";
        cursorline = true;

        rainbow-brackets = true; # Helix built from source
        end-of-line-diagnostics = "hint"; # Helix built from source

        lsp = {
          auto-document-highlight = true; # Helix built from source
          display-inlay-hints = true;
        };

        word-completion = {
          # Helix built from source
          enable = true;
          trigger-length = 3;
        };

        inline-diagnostics.cursor-line = "warning";

        file-explorer = {
          # Helix built from source
          flatten-dirs = true;
          git-ignore = true;
        };

        cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };
        auto-save = {
          focus-lost = true;
          after-delay = {
            enable = true;
          };
        };
      };

      keys = {
        insert = {
          "C-h" = "move_char_left";
          "C-j" = "move_line_down";
          "C-k" = "move_line_up";
          "C-l" = "move_char_right";
        };
      };
    };

    languages = {
      language-server = {

        typescript-language-server = {
          command = lib.getExe pkgs.typescript-language-server;
          args = [ "--stdio" ];
          config = {
            hostInfo = "helix";
            disableAutomaticTypingAcquisition = true;
            tsserver = {
              path = "${pkgs.typescript}/lib/node_modules/typescript/lib/tsserver.js";
              logDirectory = "/tmp/tsserver";
            };
          };
        };

        biome = {
          command = lib.getExe pkgs.biome;
          args = [ "lsp-proxy" ];
          required-root-patterns = [ ];
        };

        ruff = {
          command = "ruff";
          args = [ "server" ];
        };

        basedpyright = {
          command = "basedpyright-langserver";
          args = [ "--stdio" ];
        };

        nil = {
          command = "nil";
          config.nil.formatting.command = [ "nixfmt" ];
        };

        rust-analyzer.config.check.command = "clippy";

        steel-language-server = {
          command = "steel-language-server";
          environment = {
            STEEL_HOME = "${config.home.homeDirectory}/.local/share/steel";
          };
        };

        prisma-language-server = {
          command = "prisma-language-server";
          args = [ "--stdio" ];
          config = {
            prisma = {
              enableDiagnostics = true;
            };
          };
        };

        zls = {
          command = lib.getExe pkgs.zls;
          config = {
            zls = {
              enable_build_on_save = true;
            };
          };
        };

        kotlin-lsp = {
          command = "kotlin-lsp";
          args = [ "--stdio" ];
        };
      };

      language = [
        (mkWebLang "javascript" "js")
        (mkWebLang "typescript" "ts")
        (mkWebLang "jsx" "jsx")
        (mkWebLang "tsx" "tsx")

        {
          name = "json";
          language-servers = [
            {
              name = "vscode-json-language-server";
              except-features = [ "format" ];
            }
            "biome"
          ];
          auto-format = true;
        }
        {
          name = "css";
          language-servers = [
            {
              name = "vscode-css-language-server";
              except-features = [ "format" ];
            }
            "biome"
          ];
          auto-format = true;
        }
        {
          name = "html";
          language-servers = [ "vscode-html-language-server" ];
          auto-format = false;
        }
        {
          name = "lua";
          language-servers = [ "lua-language-server" ];
          auto-format = true;
          formatter = {
            command = "stylua";
            args = [ "-" ];
          };
        }
        {
          name = "python";
          language-servers = [
            # "basedpyright"
            "ruff"
          ];
          auto-format = true;
          formatter = {
            command = "ruff";
            args = [
              "format"
              "-"
            ];
          };
        }
        {
          name = "go";
          language-servers = [ "gopls" ];
          auto-format = true;
        }
        {
          name = "rust";
          language-servers = [ "rust-analyzer" ];
          auto-format = true;
        }
        {
          name = "nix";
          language-servers = [ "nil" ];
          auto-format = true;
          formatter.command = lib.getExe pkgs.nixfmt;
        }

        {
          name = "scheme";
          auto-format = true;
          language-servers = [ "steel-language-server" ];
        }
        {
          name = "prisma";
          auto-format = true;
          language-servers = [ "prisma-language-server" ];
        }
        {
          name = "zig";
          language-servers = [ "zls" ];
          auto-format = true;
          formatter = {
            command = "zig";
            args = [
              "fmt"
              "--stdin"
            ];
          };
          roots = [
            "build.zig"
            "build.zig.zon"
          ];
        }
        {
          name = "kotlin";
          language-servers = [ "kotlin-lsp" ];
          auto-format = true;
          roots = [
            "settings.gradle.kts"
            "settings.gradle"
            "build.gradle.kts"
            "build.gradle"
            "pom.xml"
          ];
        }
      ];
    };
  };
}
