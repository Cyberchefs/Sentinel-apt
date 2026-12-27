#!/bin/sh
# Sentinel installer: adds the signed Sentinel APT repository and installs the package.
#
#   curl -fsSL https://cyberchefs.github.io/Sentinel-apt/install.sh | sudo sh
#
# Safe to re-run. Afterwards, updates arrive with `sudo apt update && sudo apt upgrade`.
set -eu

REPO_URL="https://cyberchefs.github.io/Sentinel-apt/"
KEYRING=/usr/share/keyrings/sentinel-archive-keyring.gpg
SOURCES=/etc/apt/sources.list.d/sentinel.sources
MARKER="# Managed by the sentinel package"
FINGERPRINT="D2D2ED0E7F1B6E3F9979B25DD3F6D8D3B0D401FC"

say() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

download() {
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$1" -o "$2"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$2" "$1"
    else
        die "need curl or wget"
    fi
}

already_configured() {
    grep -lsF "cyberchefs.github.io/Sentinel-apt" /etc/apt/sources.list \
        /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources >/dev/null
}

# Everything runs from main so a truncated download never executes half a script.
main() {
    [ "$(id -u)" -eq 0 ] || die "run as root: curl -fsSL ${REPO_URL}install.sh | sudo sh"
    command -v apt-get >/dev/null 2>&1 || die "this installer needs a Debian-based system with apt"

    if already_configured; then
        say "Sentinel repository already configured"
    else
        tmpdir="$(mktemp -d)"
        trap 'rm -rf "$tmpdir"' EXIT
        say "Downloading the repository signing key"
        download "${REPO_URL}sentinel-archive-keyring.gpg" "$tmpdir/key.gpg"
        if command -v gpg >/dev/null 2>&1; then
            gpg --batch --quiet --with-colons --show-keys "$tmpdir/key.gpg" 2>/dev/null \
                | grep -q "^fpr:::::::::${FINGERPRINT}:" \
                || die "downloaded key does not match fingerprint ${FINGERPRINT}"
        fi
        install -D -m 0644 "$tmpdir/key.gpg" "$KEYRING"

        say "Adding $SOURCES"
        cat >"$SOURCES" <<SRC
$MARKER
# Recreated on every upgrade and removed with the package. To customise it, delete
# the marker line above; the package then leaves this file alone.
Types: deb
URIs: $REPO_URL
Suites: stable
Components: main
Signed-By: $KEYRING
SRC
        chmod 0644 "$SOURCES"
    fi

    say "Updating package lists"
    apt-get update
    say "Installing sentinel"
    DEBIAN_FRONTEND=noninteractive apt-get install -y sentinel
    say "Done: $(sentinel --version 2>/dev/null || echo installed)"
    say "Run 'sudo sentinel hunt' to check this machine. Updates come with 'sudo apt update && sudo apt upgrade'."
}

main "$@"
