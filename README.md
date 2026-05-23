# Tailscale Customer Setup

One safe installer script for customers on Ubuntu/Linux, macOS, or Windows with Git Bash.

The script installs Tailscale, starts login, and prints the non-secret connection details a customer can send back to support.

## What Customers Send Back

Send only:

- device name
- Tailscale IPv4 address
- status output or screenshot

Never send:

- Tailscale password
- auth keys
- browser cookies
- SSH keys
- recovery codes

## Quick Start

### Ubuntu / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/musaceylan/tailscale-customer-setup/main/install-tailscale.sh -o install-tailscale.sh
chmod +x install-tailscale.sh
./install-tailscale.sh
```

### macOS

The script uses Homebrew if available. If Homebrew is not installed, install Tailscale manually from the official download page, then rerun the script.

```bash
curl -fsSL https://raw.githubusercontent.com/musaceylan/tailscale-customer-setup/main/install-tailscale.sh -o install-tailscale.sh
chmod +x install-tailscale.sh
./install-tailscale.sh
```

### Windows

Run this from Git Bash, MSYS2, or a similar Bash shell. The script uses `winget` first and Chocolatey as a fallback.

```bash
curl -fsSL https://raw.githubusercontent.com/musaceylan/tailscale-customer-setup/main/install-tailscale.sh -o install-tailscale.sh
bash install-tailscale.sh
```

## Optional Environment Variables

Set a custom device name:

```bash
TAILSCALE_HOSTNAME=customer-laptop ./install-tailscale.sh
```

Accept advertised routes:

```bash
TAILSCALE_ACCEPT_ROUTES=1 ./install-tailscale.sh
```

Use a Tailscale auth key for non-interactive setup:

```bash
read -rsp "Tailscale auth key: " TAILSCALE_AUTHKEY
export TAILSCALE_AUTHKEY
./install-tailscale.sh
unset TAILSCALE_AUTHKEY
```

Do not paste auth keys into chat, commit them to Git, or leave them in shell history. Prefer interactive login unless you explicitly need unattended setup.

## How It Works

1. Detects the operating system.
2. Installs Tailscale using the platform package manager or official installer.
3. Starts the Tailscale service/app.
4. Runs `tailscale up`.
5. Prints device name, Tailscale IP, and status.

The script does not collect passwords, does not send data to a third-party service, and does not configure SSH by default.

## Troubleshooting

If login does not open automatically, rerun:

```bash
tailscale up
```

On Windows, open the Tailscale app once and sign in if the terminal cannot start login.

On macOS, open the Tailscale app from Applications and sign in if the CLI is unavailable.

On Ubuntu, check the service:

```bash
sudo systemctl status tailscaled
```
