# Colony Initial Setup

Use this page to connect your computer to our secure support network with Tailscale.

The setup takes about 3-5 minutes. You will sign in to Tailscale in your browser, then send us your device name and Tailscale IP address.

![Colony Initial Setup overview](assets/setup-overview.svg)

## Before You Start

You need:

- your computer
- internet access
- permission to install apps
- your Tailscale login method, if we gave you one

You do **not** need to share your computer password with us.

## Step 1: Pick Your Computer

![Three setup steps](assets/setup-steps.svg)

### Ubuntu / Linux

Open Terminal and run:

```bash
curl -fsSL https://raw.githubusercontent.com/musaceylan/colony_initial_setup/main/install-tailscale.sh -o install-tailscale.sh
chmod +x install-tailscale.sh
./install-tailscale.sh
```

### macOS

Open Terminal and run:

```bash
curl -fsSL https://raw.githubusercontent.com/musaceylan/colony_initial_setup/main/install-tailscale.sh -o install-tailscale.sh
chmod +x install-tailscale.sh
./install-tailscale.sh
```

If macOS asks for permission to install or open Tailscale, allow it.

### Windows

Open **Git Bash** and run:

```bash
curl -fsSL https://raw.githubusercontent.com/musaceylan/colony_initial_setup/main/install-tailscale.sh -o install-tailscale.sh
bash install-tailscale.sh
```

If you do not have Git Bash, install Tailscale manually from:

```text
https://tailscale.com/download/windows
```

Then open Tailscale and sign in.

## Step 2: Sign In

The script may open a browser window.

If the terminal shows a login link:

1. Copy the link.
2. Open it in your browser.
3. Sign in to Tailscale.
4. Return to the terminal.

## Step 3: Send Us These Details

At the end, the script prints a setup summary.

![What to send and what not to send](assets/share-safely.svg)

Send us only:

- `Device name`
- `Tailscale IPv4`
- the `Status` text or a screenshot of the summary

Example:

```text
Device name: customer-laptop
Tailscale IPv4: 100.64.12.34
```

## Do Not Send

Never send:

- your computer password
- your Tailscale password
- auth keys
- browser cookies
- SSH keys
- recovery codes

## What This Script Does

The script:

1. Detects your operating system.
2. Installs Tailscale.
3. Opens or starts Tailscale.
4. Starts the Tailscale login.
5. Shows your device name and Tailscale IP address.

The script does not:

- collect passwords
- enable SSH
- expose Docker
- send your private files anywhere
- give us access unless you sign in to the correct Tailscale network

## Troubleshooting

### The browser did not open

Run:

```bash
tailscale up
```

If it prints a login URL, open that URL in your browser.

### macOS says Tailscale is not available

Open the Tailscale app from Applications and sign in.

If the app is not installed, download it from:

```text
https://tailscale.com/download/mac
```

### Windows cannot run the script

Install Tailscale manually:

```text
https://tailscale.com/download/windows
```

Then open Tailscale and sign in.

### Ubuntu asks for a password

That is your own computer asking for permission to install software. We do not need that password.

## Advanced Options

Set a custom device name:

```bash
TAILSCALE_HOSTNAME=customer-laptop ./install-tailscale.sh
```

Accept advertised routes:

```bash
TAILSCALE_ACCEPT_ROUTES=1 ./install-tailscale.sh
```

Use a Tailscale auth key for unattended setup:

```bash
read -rsp "Tailscale auth key: " TAILSCALE_AUTHKEY
export TAILSCALE_AUTHKEY
./install-tailscale.sh
unset TAILSCALE_AUTHKEY
```

Only use auth keys if support explicitly asked you to. Do not paste auth keys into chat or email.
