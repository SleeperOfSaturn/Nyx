# home/lazyvim.nix
#
# LazyVim configuration:
# gruvbox-dark-harder (self-contained), Blink completion, C/C++ and Nix tooling.

{ config, pkgs, lib, ... }:

{
  programs.lazyvim = {
    enable = true;

    extras = {
      lang.nix.enable = true;
    };
  };

  # Colorscheme file: loaded by :colorscheme from ~/.config/nvim/colors/
  xdg.configFile."nvim/colors/gruvbox-dark-harder.lua".source =
    ../nixos/assets/gruvbox-dark-harder/nvim.lua;

  # Set LazyVim's colorscheme through its own spec options, and disable the
  # default tokyonight so it can't be applied.
  xdg.configFile."nvim/lua/plugins/theme.lua".text = ''
    return {
      { "folke/tokyonight.nvim", enabled = false },
      {
        "LazyVim/LazyVim",
        opts = {
          colorscheme = "gruvbox-dark-harder",
        },
      },
    }
  '';

  xdg.configFile."nvim/lua/plugins/completion.lua".text = ''
    return {
      {
        "saghen/blink.cmp",
        version = "*",
        dependencies = {
          "rafamadriz/friendly-snippets",
        },
        opts = {
          keymap = {
            preset = "default",
          },
          completion = {
            documentation = {
              auto_show = true,
              auto_show_delay_ms = 250,
            },
            ghost_text = {
              enabled = true,
            },
            menu = {
              border = "rounded",
            },
          },
          sources = {
            default = {
              "lsp",
              "path",
              "snippets",
              "buffer",
            },
          },
        },
      },
    }
  '';

  xdg.configFile."nvim/lua/plugins/lsp.lua".text = ''
    return {
      {
        "neovim/nvim-lspconfig",
        opts = {
          servers = {
            clangd = {},
            nixd = {},
          },
        },
      },
    }
  '';

  home.packages = with pkgs; [
    gcc
    gdb
    clang-tools
    nixd
    nixfmt
    ripgrep
    fd
  ];
}
