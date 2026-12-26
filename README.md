# dotfiles

## Prerequisites

Make sure you have the following software installed on your system:

1. Any terminal program supports 256 colors.
1. `git`.
1. `ansible`.

To install these dependencies (on `Ubuntu`, for example):

```shell
sudo apt update && sudo apt install -y \
  python3 \
  python3-pip \
  python3-venv \
  git

pip install --upgrade --user --break-system-packages \
  ansible-core==2.17.14
```

## Usage

```shell
git clone https://github.com/rezwyi/dotfiles.git
cd dotfiles
export PATH="${PATH}:${HOME}/.local/bin"
ansible-playbook main.yaml --extra-vars "@/path/to/the/file/with/extra/vars.yaml"
```

Example `extra-vars` file:

```yaml
---
dotfiles_system_username: johndoe
dotfiles_git_username: John Doe
dotfiles_git_user_email: im@john.doe
dotfiles_yc_disk_exclude_dirs: Uploads,.venv
dotfiles_yc_disk_systemd_enabled: true
dotfiles_k8s_helm_version: 3.22.1
dotfiles_k8s_k9s_version: 0.51.0
dotfiles_k8s_k9s_theme: solarized-dark
dotfiles_k8s_krew_version: 0.5.0
dotfiles_k8s_kubectl_version: 1.37.1
dotfiles_eza_version: 0.23.5
dotfiles_testssl_sh_version: 3.2.4
dotfiles_tmux_theme: solarized-dark
dotfiles_nvim_version: 0.13.0
dotfiles_nvim_theme: solarized-dark
dotfiles_tree_sitter_version: 0.27.3
dotfiles_golang_version: 1.27.5
dotfiles_npm_version: 11.6.2
dotfiles_kitty_version: 0.50.0
dotfiles_kitty_theme: solarized-dark
dotfiles_kitty_font_family: JetBrainsMono Nerd Font
dotfiles_kitty_background_image: /path/to/image.jpg
dotfiles_amnezia_vpn_version: 5.1.0.6
```

## Neovim

The role installs Neovim and deploys a ready-to-use config to `~/.config/nvim`.
Switch themes with `:Theme solarized-dark`, `:Theme solarized-light`, `:Theme catppuccin`, `:Theme tokyonight` or `:Theme kanagawa`.

File icons use the VS Code Material Icon Theme. In Kitty they are rendered as real images through the Kitty graphics protocol. Check the setup with `:RealIcons health`.

Useful mappings:

- `<C-n>` / `<leader>e` — file explorer
- `<C-p>` / `<leader>ff` — find files
- `<leader>fg` — live grep
- `<leader>gd` — changed files (Diffview)
- `<leader>gs` — git status in the explorer
- `<leader>cf` — format buffer
- `gd`, `gr`, `K` — LSP navigation
- `<C-h/j/k/l>` — move between Neovim windows and Kitty or tmux panes
- `<M-h/j/k/l>` — resize Neovim windows and Kitty or tmux panes

Formatting runs on save. Git merge conflicts open with `git mergetool` via Diffview.

## Kitty

Kitty is the default terminal. The role installs JetBrainsMono Nerd Font, enables the graphics protocol, OSC 52 clipboard, undercurl, remote control over a local socket, and seamless split navigation with Neovim. Restart Kitty after the first apply so `listen_on` takes effect. For SSH sessions use `kitten ssh` so remote Neovim can talk to the local Kitty instance.

## Updating `requirements.txt`

```shell
mkdir -p /tmp/update-pip-req && cd /tmp/update-pip-req
python3 -m venv .venv
source .venv/bin/activate
pip install -r /path/to/requirements.txt

pip install --upgrade \
  ansible \
  ansible-lint \
  atlassian-python-api \
  awscli \
  black \
  boto3 \
  bpytop \
  click \
  docker \
  flake8 \
  Flask \
  gunicorn \
  molecule \
  pytest \
  python-dotenv \
  python-telegram-bot \
  qrcode \
  uv \
  yamllint \
  yandexcloud

pip list --format=freeze > /path/to/requirements.txt
```
