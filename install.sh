#!/usr/bin/env bash

declare -a DEPENDENCIES=(curl git stow)

RED="$(echo -e "\033[0;31m")"
GREEN="$(echo -e "\033[0;32m")"
BLUE="$(echo -e "\033[0;34m")"
RESET="$(echo -e "\033[0;0m")"

function check::dependencies() {
    for BIN in "${DEPENDENCIES[@]}"; do
        if ! command -v "$BIN" >/dev/null; then
            >&2 echo "${RED}ERROR${RESET}: Please install ${BLUE}${BIN}${RESET} first before proceeding!"
            exit 1
        fi
    done
}

function install::dotfiles() {
    echo "${GREEN}:: Linking dotfiles ...${RESET}"
    stow atuin ghostty git herdr herdr-app neovim opencode rex sqlite tmux zsh --target "$HOME" --verbose

    case "$(uname -s)" in
    Linux)
        echo "${GREEN}:: Linking linux-specific dotfiles ...${RESET}"
        stow hyprland i3 polybar rofi sway waybar xorg --target "$HOME" --verbose
        ;;
    Darwin)
        echo "${GREEN}:: Linking macOS-specific dotfiles ...${RESET}"
        stow macOS --target "$HOME" --verbose
        ;;
    esac

    mkdir -pv "$HOME/.local/bin"
    stow bin --target "$HOME/.local/bin" --verbose

    # Setup ssh in home directory with the correct permissions to use authorized_keys
    mkdir -p "$HOME/.ssh/sessions" "$HOME/.ssh/conf.d/home" "$HOME/.ssh/conf.d/work"
    touch "$HOME/.ssh/authorized_keys"
    chmod 0700 "$HOME/.ssh"
    chmod 0600 "$HOME/.ssh/authorized_keys"

    # And copy over the ssh config file(s) since some systems can have strict permissions that won't allow symlinks to
    # work
    [[ ! -f "$HOME/.ssh/config" ]] && cp -p ssh/.ssh/config "$HOME/.ssh/config"
    touch "$HOME/.ssh/conf.d/home/config" "$HOME/.ssh/conf.d/home/config"
    chmod 0600 "$HOME/.ssh/config" "$HOME/.ssh/conf.d/home/config" "$HOME/.ssh/conf.d/home/config"
}

function setup::firefox() {
    local dotfiles_dir firefox_profiles_root zen_profiles_root browser profiles_root profiles_ini profile status=0

    dotfiles_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || return 1

    case "$(uname -s)" in
    Linux)
        firefox_profiles_root="$HOME/.mozilla/firefox"
        zen_profiles_root="$HOME/.zen"
        ;;
    Darwin)
        firefox_profiles_root="$HOME/Library/Application Support/Firefox"
        zen_profiles_root="$HOME/Library/Application Support/zen"
        ;;
    *)
        echo "${BLUE}:: Skipping Firefox and Zen browser profiles on this platform.${RESET}"
        return 0
        ;;
    esac

    for browser in firefox zen-browser; do
        if [[ "$browser" == "firefox" ]]; then
            profiles_root="$firefox_profiles_root"
        else
            profiles_root="$zen_profiles_root"
        fi

        profiles_ini="$profiles_root/profiles.ini"
        if [[ ! -f "$profiles_ini" ]]; then
            echo "${BLUE}:: No ${browser} profiles found; skipping.${RESET}"
            continue
        fi

        echo "${GREEN}:: Linking ${browser} user.js profiles ...${RESET}"
        while IFS= read -r profile; do
            [[ -n "$profile" ]] || continue
            if [[ ! -d "$profile" ]]; then
                echo "${BLUE}:: Skipping missing ${browser} profile: ${profile}${RESET}"
                continue
            fi

            if ! stow --dir="$dotfiles_dir" --target="$profile" --verbose "$browser"; then
                echo "${RED}ERROR${RESET}: Failed to link ${browser} user.js in ${profile}" >&2
                status=1
            fi
        done < <(awk -v profile_root="$profiles_root" '
            function trim(value) {
                sub(/^[[:space:]]+/, "", value)
                sub(/[[:space:]]+$/, "", value)
                return value
            }
            function emit_profile() {
                if (section ~ /^\[Profile[0-9]+\]$/ && profile_path != "") {
                    if (is_relative == "0" || profile_path ~ /^\//) {
                        print profile_path
                    } else {
                        print profile_root "/" profile_path
                    }
                }
            }
            BEGIN {
                section = ""
                profile_path = ""
                is_relative = "1"
            }
            /^[[:space:]]*\[/ {
                emit_profile()
                section = trim($0)
                profile_path = ""
                is_relative = "1"
                next
            }
            {
                separator = index($0, "=")
                if (separator == 0) {
                    next
                }

                key = trim(substr($0, 1, separator - 1))
                value = trim(substr($0, separator + 1))
                if (key == "Path") {
                    profile_path = value
                } else if (key == "IsRelative") {
                    is_relative = value
                }
            }
            END {
                emit_profile()
            }
        ' "$profiles_ini")
    done

    return "$status"
}

function setup::fzf() {
    if [ ! -d "$HOME/.fzf" ]; then
        echo "${GREEN}:: Setting up fzf ...${RESET}"
        git clone --depth=1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
        "$HOME/.fzf/install" --bin --key-bindings --completion --no-update-rc
    fi
}

function setup::tmux() {
    local tpmdir="$HOME/.tmux/plugins/tpm"

    if [ ! -d "$tpmdir" ]; then
        echo "${GREEN}:: Setting up tmux ...${RESET}"
        git clone https://github.com/tmux-plugins/tpm.git "$tpmdir"
    fi
}

function install::sway_themes() {
    local confDir="$HOME/.config/sway/themes"

    if [ ! -d "$confDir" ]; then
        echo "${GREEN}:: Setting up sway themes ...${RESET}"
        git clone https://github.com/catppuccin/i3.git "$confDir/catppuccin"
    fi
}

check::dependencies
install::dotfiles
[[ "${SKIP_FIREFOX:-n}" == "y" ]] || setup::firefox
[[ "${SKIP_TMUX:-n}" == "y" ]] || setup::tmux
[[ "${INSTALL_FZF:-n}" == "y" ]] && setup::fzf
[[ "${INSTALL_SWAY_THEMES:-n}" == "y" ]] && install::sway_themes
