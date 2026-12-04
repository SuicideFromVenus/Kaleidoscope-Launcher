#!/usr/bin/env bash
# Kaleidoscope installer: resolves dependencies (Arch / Fedora / Debian families),
# builds the helper plugin (audio, KRunner search, colour schemes, media...), and
# installs the plasmoid for the current user.
set -euo pipefail
cd "$(dirname "$0")"

QML_DIR="$HOME/.local/lib/qt6/qml"
ENV_FILE="$HOME/.config/plasma-workspace/env/kaleidoscope.sh"
APPLET_ID="org.kaleidoscope.plasmoid"

DEPS=1; ASSUME_YES=0; UNINSTALL=0

if [[ -t 1 ]]; then B=$'\e[1m'; G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; D=$'\e[2m'; N=$'\e[0m'; else B= G= Y= R= D= N=; fi
step() { printf '%s==>%s %s%s%s\n' "$G" "$N" "$B" "$*" "$N"; }
warn() { printf '%s !!%s %s\n' "$Y" "$N" "$*" >&2; }
die()  { printf '%s xx%s %s\n' "$R" "$N" "$*" >&2; exit 1; }

usage() {
cat <<USAGE
Usage: ./install.sh [options]

  -y, --yes        Don't prompt before installing system packages
      --no-deps    Skip system package installation
      --uninstall  Remove the plasmoid, audio plugin and env file
  -h, --help       Show this help

Supported package managers: pacman (Arch, Manjaro, CachyOS, EndeavourOS...),
dnf (Fedora, Nobara, Bazzite-dx...), apt (Debian, Ubuntu, KDE neon, Mint...).
USAGE
}

for a in "$@"; do
    case "$a" in
        -y|--yes) ASSUME_YES=1 ;;
        --no-deps) DEPS=0 ;;
        --uninstall) UNINSTALL=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage; die "Unknown option: $a" ;;
    esac
done

# Older releases were called "Flux HUD" (org.fluxhud.*). Remove that install so
# the two widgets don't coexist and the stale plugin/env file don't linger.
remove_legacy() {
    # Previous name: Plasma Panel Monitor (org.plasmapanelmonitor.*)
    local old_env="$HOME/.config/plasma-workspace/env/plasmapanelmonitor.sh"
    if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q "org.plasmapanelmonitor.plasmoid" \
        || [[ -d "$QML_DIR/org/plasmapanelmonitor" || -f "$old_env" ]]; then
        step "Removing old Plasma Panel Monitor install"
        kpackagetool6 -t Plasma/Applet -r org.plasmapanelmonitor.plasmoid 2>/dev/null || true
        rm -rf "$QML_DIR/org/plasmapanelmonitor" "$old_env"
    fi
    local legacy_env="$HOME/.config/plasma-workspace/env/fluxhud.sh"
    if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q "org.fluxhud.plasmoid" \
        || [[ -d "$QML_DIR/org/fluxhud" || -f "$legacy_env" ]]; then
        step "Removing old Flux HUD install"
        kpackagetool6 -t Plasma/Applet -r org.fluxhud.plasmoid 2>/dev/null || true
        rm -rf "$QML_DIR/org/fluxhud" "$legacy_env"
    fi
}

# ---------------------------------------------------------------- uninstall
if (( UNINSTALL )); then
    step "Removing Kaleidoscope"
    kpackagetool6 -t Plasma/Applet -r "$APPLET_ID" 2>/dev/null || true
    rm -rf "$QML_DIR/org/kaleidoscope" "$ENV_FILE" build
    remove_legacy
    rmdir -p --ignore-fail-on-non-empty "$QML_DIR/org" 2>/dev/null || true
    echo "Done. System packages were left alone."
    exit 0
fi

[[ $EUID -eq 0 ]] && die "Run as your normal user (sudo is used only for packages)."

# ----------------------------------------------------------- detect distro
detect_family() {
    local id="" like=""
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release; id="${ID:-}"; like="${ID_LIKE:-}"
    fi
    local all=" $id $like "
    case "$all" in
        *" arch "*|*" archlinux "*|*" cachyos "*)               echo arch ;;
        *" fedora "*|*" rhel "*|*" centos "*|*" nobara "*)      echo fedora ;;
        *" debian "*|*" ubuntu "*|*" neon "*)                   echo debian ;;
        *)
            if   command -v pacman  >/dev/null; then echo arch
            elif command -v dnf     >/dev/null; then echo fedora
            elif command -v apt-get >/dev/null; then echo debian
            else echo unknown; fi ;;
    esac
}
FAMILY="$(detect_family)"

SUDO=""; command -v sudo >/dev/null && SUDO="sudo"

# --------------------------------------------------------- package helpers
# pkg_available <name>  /  pkg_install <names...>   (per family)
case "$FAMILY" in
    arch)
        pkg_available() { pacman -Si "$1" >/dev/null 2>&1; }
        pkg_install()   { $SUDO pacman -S --needed $( ((ASSUME_YES)) && echo --noconfirm ) "$@"; }
        ;;
    fedora)
        pkg_available() { dnf -q list --available "$1" >/dev/null 2>&1 || rpm -q "$1" >/dev/null 2>&1; }
        pkg_install()   { $SUDO dnf install $( ((ASSUME_YES)) && echo -y ) "$@"; }
        ;;
    debian)
        pkg_available() { [[ -n "$(apt-cache policy "$1" 2>/dev/null | awk '/Candidate:/{print $2}' | grep -v '(none)')" ]]; }
        pkg_install()   { $SUDO apt-get install $( ((ASSUME_YES)) && echo -y ) "$@"; }
        ;;
esac

# Install the first available candidate from a space-separated alternatives
# list. Used for packages whose name differs between releases.
install_one_of() {
    local label="$1"; shift
    local c
    for c in "$@"; do
        if pkg_available "$c"; then
            pkg_install "$c" && return 0
            warn "Failed to install $c ($label)"; return 1
        fi
    done
    warn "No package found for: $label (tried: $*)"
    return 1
}

install_deps() {
    [[ "$FAMILY" == unknown ]] && { warn "Unrecognised distro; install deps manually (see README) and re-run with --no-deps."; return 0; }
    step "Installing dependencies ($FAMILY family)"
    [[ "$FAMILY" == debian ]] && { $SUDO apt-get update || warn "apt-get update failed, continuing"; }

    local required=() 
    case "$FAMILY" in
        arch)   required=(cmake gcc make qt6-base qt6-declarative) ;;
        fedora) required=(cmake gcc-c++ make qt6-qtbase-devel qt6-qtdeclarative-devel) ;;
        debian) required=(cmake g++ make qt6-base-dev qt6-declarative-dev) ;;
    esac
    pkg_install "${required[@]}" || die "Build dependencies failed to install."

    # KRunner powers the search bar. Optional: without it the widget still
    # works, but search only finds the popup's own panels.
    case "$FAMILY" in
        arch)   install_one_of "krunner (search bar)" krunner || true ;;
        fedora) install_one_of "krunner (search bar)" kf6-krunner-devel || true ;;
        debian) install_one_of "krunner (search bar)" libkf6runner-dev || true ;;
    esac

    # Extra tooling some distros split out of the -dev package (best effort).
    [[ "$FAMILY" == debian ]] && install_one_of "qml tooling" qt6-declarative-dev-tools || true

    # Plasma-side runtime: kpackagetool6, Kirigami, KCMUtils, system sensors.
    case "$FAMILY" in
        arch)
            install_one_of "plasma-workspace" plasma-workspace || true
            install_one_of "kpackage"         kpackage || true
            install_one_of "kirigami"         kirigami || true
            install_one_of "kcmutils"         kcmutils || true
            install_one_of "libksysguard"     libksysguard || true
            ;;
        fedora)
            install_one_of "plasma-workspace" plasma-workspace || true
            install_one_of "kpackage"         kf6-kpackage || true
            install_one_of "kirigami"         kf6-kirigami || true
            install_one_of "kcmutils"         kf6-kcmutils || true
            install_one_of "libksysguard"     libksysguard || true
            ;;
        debian)
            install_one_of "plasma-workspace" plasma-workspace || true
            install_one_of "kpackagetool6"    kpackagetool6 kf6-kpackage-bin libkf6package-bin || true
            install_one_of "kirigami QML"     qml6-module-org-kde-kirigami || true
            install_one_of "kcmutils QML"     qml6-module-org-kde-kcmutils || true
            install_one_of "libksysguard"     libksysguard-bin libksysguard || true
            ;;
    esac

    # cava is optional (demo animation runs without it).
    if ! command -v cava >/dev/null; then
        if ! install_one_of "cava" cava; then
            case "$FAMILY" in
                fedora) warn "cava isn't in Fedora's main repos. Install it from a COPR or build it: https://github.com/karlstav/cava" ;;
                *)      warn "Install cava manually: https://github.com/karlstav/cava" ;;
            esac
        fi
    fi
}

if (( DEPS )); then
    if (( ! ASSUME_YES )) && [[ -t 0 && "$FAMILY" != unknown ]]; then
        read -r -p "Install missing system packages via $FAMILY package manager? [Y/n] " ans
        [[ "${ans,,}" == n* ]] && DEPS=0
    fi
    (( DEPS )) && install_deps
fi

# ----------------------------------------------------------- sanity checks
command -v cmake        >/dev/null || die "cmake not found (re-run without --no-deps)."
command -v kpackagetool6 >/dev/null || die "kpackagetool6 not found. Kaleidoscope needs Plasma 6."

# ------------------------------------------------------------------- build
remove_legacy

step "Building helper plugin"
rm -rf build   # a stale cache can remember "KRunner not found"
cmake -S plugin -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
if grep -q '^KF6Runner_DIR:PATH=.*NOTFOUND' build/CMakeCache.txt 2>/dev/null; then
    warn "KRunner development files weren't found, so the search bar will only find the popup's own panels."
    case "$FAMILY" in
        arch)   warn "Install them with: sudo pacman -S krunner   then re-run ./install.sh" ;;
        fedora) warn "Install them with: sudo dnf install kf6-krunner-devel   then re-run ./install.sh" ;;
        debian) warn "Install them with: sudo apt install libkf6runner-dev   then re-run ./install.sh" ;;
    esac
fi

step "Installing plugin to $QML_DIR/org/kaleidoscope/audio"
rm -rf "$QML_DIR/org/kaleidoscope/audio"
mkdir -p "$QML_DIR/org/kaleidoscope/audio"
cp -rf build/org/kaleidoscope/audio/. "$QML_DIR/org/kaleidoscope/audio/"

step "Making sure Plasma can find it"
mkdir -p "$(dirname "$ENV_FILE")"
cat > "$ENV_FILE" <<ENV
export QML_IMPORT_PATH="$QML_DIR\${QML_IMPORT_PATH:+:\$QML_IMPORT_PATH}"
ENV

step "Installing plasmoid"
kpackagetool6 -t Plasma/Applet -u package 2>/dev/null || kpackagetool6 -t Plasma/Applet -i package

command -v cava >/dev/null || warn "cava is not installed. The visualizer will run in demo mode until you install it."

# Each control in the popup uses one system tool and greys itself out if it is
# missing. Say which, so a dead tile isn't a mystery.
check_tool() { command -v "$1" >/dev/null || warn "$1 not found: $2 will be unavailable."; }
check_tool plasma-apply-colorscheme "Themes"
check_tool plasma-apply-wallpaperimage "Wallpaper picking"
check_tool systemsettings "the Settings tab"
check_tool nmcli "the Wi-Fi toggle"
check_tool rfkill "the Bluetooth toggle"
check_tool kwriteconfig6 "the Night light toggle"
check_tool wpctl "the volume slider"
check_tool busctl "brightness and the logout prompts"
command -v powerprofilesctl >/dev/null || command -v tuned-adm >/dev/null \
    || warn "No power-profiles-daemon, tuned-ppd or tuned found: power profiles will be unavailable."
check_tool pactl "the Audio tab (pulseaudio-utils / pipewire-pulse)"
echo
printf '%sDone.%s Log out and back in once (so QML_IMPORT_PATH is picked up), then add "Kaleidoscope".\n' "$B" "$N"
printf '%sTest without logging out:%s QML_IMPORT_PATH=%s plasmawindowed %s\n' "$D" "$N" "$QML_DIR" "$APPLET_ID"
