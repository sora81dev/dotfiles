{ pkgs, ... }:
let
  kotlin-lsp = pkgs.callPackage ./../../build-packages/kotlin-lsp.nix { };
in
{
  home.packages = with pkgs; [
    # Language servers
    astro-language-server # Astro
    gopls # Go Lang
    jdt-language-server # Java
    kotlin-lsp # Kotlin
    lua-language-server # Lua
    rust-analyzer # Rust
    sqls # SQL
    svelte-language-server # Svelte
    nil # Nix
    nixd # Nix
    tailwindcss-language-server # TailwindCSS
    tinymist # Typst
    typescript
    typescript-language-server # TypeScript
    tombi # TOML
    texlab # LaTeX
    vscode-langservers-extracted # HTML, CSS, JSON
    yaml-language-server # YAML
    zls # Zig

    # Formatter
    biome
    stylua

    # Plugin build dependencies
    cmake
    gcc
    inotify-tools
    tree-sitter
    prettier
    ripgrep
    fzf
  ];

  programs.neovim = {
    enable = true;

    defaultEditor = true;

    viAlias = true;
    vimAlias = true;

    withPython3 = true;

    plugins = with pkgs.vimPlugins; [
      lazy-nvim
    ];

    sideloadInitLua = true;

    initLua = ''
      vim.lsp.config('astro', {
        init_options = {
          typescript = {
            -- typescript (7.x) is the native compiler and has no tsserverlibrary.js.
            -- astro-language-server still needs the JS SDK from typescript_5.
            tsdk = "${pkgs.typescript_5}/lib/node_modules/typescript/lib",
          },
        },
        settings = {
          astro = {
            ["auto-import-cache"] = {
              enabled = false,
            },
          },
        },
      })
      vim.lsp.enable('astro')
    '';
  };

  xdg.configFile."nvim".force = true;
  xdg.configFile."nvim".source = ./../../../../nvim;

  xdg.configFile."tree-sitter".force = true;
  xdg.configFile."tree-sitter".source = ./../../../../tree-sitter;
}
