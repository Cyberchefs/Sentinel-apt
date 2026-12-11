# Sentinel APT repository

Signed APT repository for **Sentinel**, a read-only endpoint malware scanner and host hunter.
Works on **Debian 13 (trixie) or newer, Kali Linux, and Ubuntu 26.04 or newer**.

This repository only contains built packages and index files, published automatically by CI.

## Install

```bash
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://cyberchefs.github.io/Sentinel-apt/sentinel-archive-keyring.gpg \
  | sudo tee /etc/apt/keyrings/sentinel-archive-keyring.gpg >/dev/null

sudo tee /etc/apt/sources.list.d/sentinel.sources >/dev/null <<'SRC'
Types: deb
URIs: https://cyberchefs.github.io/Sentinel-apt/
Suites: stable
Components: main
Signed-By: /etc/apt/keyrings/sentinel-archive-keyring.gpg
SRC

sudo apt update
sudo apt install sentinel
```

Then:

```bash
sentinel --help
sudo sentinel hunt --open
```

Updates arrive with `sudo apt upgrade`.

## Verify the signing key

The key fingerprint is listed in [`SIGNING_KEY_FINGERPRINT`](SIGNING_KEY_FINGERPRINT). Check it with:

```bash
gpg --show-keys /etc/apt/keyrings/sentinel-archive-keyring.gpg
```

## Uninstall

```bash
sudo apt remove sentinel
sudo rm /etc/apt/sources.list.d/sentinel.sources /etc/apt/keyrings/sentinel-archive-keyring.gpg
```
