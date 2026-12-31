# Agent guide (dotfiles)

Personal NixOS + Home Manager flake for user `sora81dev`. Desktop: **Niri** on Wayland (not GNOME/KDE).

## Apply changes

| Target | Command |
|--------|---------|
| NixOS + home (this machine) | `sudo nixos-rebuild switch --flake /home/sora81dev/dotfiles#hp-notebook` |
| Home only (non-NixOS) | `home-manager switch --flake /home/sora81dev/dotfiles#sora81dev` |
| Preferred wrapper | `nh os switch` / `nh home switch` (`programs.nh` → flake at `/home/sora81dev/dotfiles`) |

After editing **system** modules under `nixos/modules/` or `nixos/machines/`, use **nixos-rebuild**. After **home** programs/packages only, rebuild still goes through the same flake on NixOS (home-manager is embedded in the NixOS config).

## Repository layout

```
flake.nix                 # hp-notebook + homeConfigurations.sora81dev
nixos/
  modules/                # NixOS system modules: core/ hardware/ desktop/ network/ programs/
  machines/hp-notebook/   # Host entry (default.nix: hostname, stateVersion, imports modules/) + hardware-configuration.nix
  home/
    shared.nix            # Entry: nixos.nix vs home-manager.nix by isNixOS
    nixos.nix             # Home on NixOS (packages, udiskie, imports programs/)
    programs/             # One dir per app that has config / custom wrapper (home-manager options, xdg files)
    packages/             # Plain home.packages lists; packages/nixos/ = NixOS-only lists
    build-packages/       # Custom derivations (callPackage from programs/packages)
niri/                     # Niri KDL → ~/.config/niri (via home programs/niri)
nvim/                     # Neovim lua → ~/.config/nvim
fcitx5/                   # IME config → ~/.config/fcitx5
ghostty/                  # Extra ghostty assets (main config in home-manager)
commands/                 # User shell helpers (not auto-installed; reference only)
archive/                  # Old configs; do not wire without asking
```

**Split rule:** system services and hardware → `nixos/modules/`; host-only settings → `nixos/machines/<host>/`. User apps, dotfiles, CLI → `nixos/home/`.

**Plain-tree dotfiles** (`niri/`, `nvim/`, `fcitx5/`) are deployed with `xdg.configFile.*.source` from Nix; edit the tree in-repo, then rebuild.

## Where to change what

| Topic | Look here |
|-------|-----------|
| PipeWire / audio | `nixos/modules/hardware/audio.nix` |
| Bluetooth | `nixos/modules/hardware/bluetooth.nix` |
| Niri / portal / waybar | `nixos/modules/desktop/niri.nix`, `nixos/modules/desktop/common.nix` |
| Keyboard (system) | `nixos/modules/hardware/keyboard.nix` |
| Keymaps (Niri) | `niri/keymap.kdl`, `niri/config.kdl` |
| Discord | `nixos/home/programs/discord/` |
| GUI apps (package only) | `nixos/home/packages/nixos/apps.nix` |
| Fcitx5 / Mozc | `nixos/home/programs/fcitx5/`, `fcitx5/` |
| Ghostty | `nixos/home/programs/ghostty/default.nix` |
| Neovim | `nvim/`, `nixos/home/programs/nvim/default.nix` |

## Environment notes (troubleshooting)

- **Audio:** PulseAudio disabled; **PipeWire** + `wireplumber`. Tools: `wpctl`, `pavucontrol` (in system packages).
- **Discord mic silent but device works:** In pavucontrol **Recording**, check **WEBRTC VoiceEngine** stream volume (not just the mic source). `wpctl get-volume` on the Discord capture stream; `0.00` → set to `1.0`.
- **HP OmniBook internal mics:** Prefer **Digital Microphone**; **Stereo Microphone** may capture silence on this hardware.
- **Mute LEDs (F6/F9):** Kernel `hda::mute` follows speaker mute via the `audio-mute` trigger. Mic mute is software in PipeWire, so `micmute-led-sync` mirrors `@DEFAULT_AUDIO_SOURCE@` onto `hda::micmute`. `brightnessctl set` on these LEDs switches the trigger to `none`.
- **F9 mic mute key (OmniBook 7 14-fr0xxx):** atkbd reports unknown scancode `0x82`; hp-wmi sends `KEY_MICMUTE`. hwdb marks `KEYBOARD_KEY_82=unknown`. niri binds `XF86AudioMicMute` because custom `binds` replace the default config.
- **User groups** (in `nixos/modules/core/users.nix`): no `audio` group; session PipeWire ACLs are used.
- **Timezone:** `Asia/Tokyo`.

## Conventions for agents

- **Git:** Do not commit, amend, or push unless the user explicitly asks.
- **Nix apply:** Do not run rebuild/switch/test on the user’s system unless they explicitly ask. That includes `nh os switch`, `nh os test`, `nh home switch`, `nixos-rebuild switch`, `home-manager switch`, and similar. Document what they should run; let them apply it.
- **Nix cleanup:** For garbage collection / freeing disk space, recommend `scripts/nix-clean.zsh` (not `nh clean` or `nix-collect-garbage`). Do not run it unless the user explicitly asks.
- **TODO.md:** Do not edit, append, or “clean up” — personal backlog only.
- **Scope:** Minimal diffs; match existing Nix/home-manager style in neighboring files.
- **Secrets:** Do not commit credentials; wallpaper flake uses private SSH input in `flake.nix`.
- **Still read files** for exact option names and imports; this doc replaces broad repo grep, not local verification.

## Human docs

- `README.md` — overview screenshot only.
- `TODO.md` — user-owned notes; agents must not modify.
