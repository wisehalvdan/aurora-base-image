# aurora-base-image

Personal Aurora DX images, built from one Containerfile:

| Image | Machine | Base |
|---|---|---|
| `ghcr.io/wisehalvdan/aurora-base-image` | Dell laptop (Intel) | `aurora-dx:stable` |
| `ghcr.io/wisehalvdan/aurora-base-image-nvidia` | Desktop (RTX 3090) | `aurora-dx-nvidia-open:stable` |

Shared changes go in `build_files/shared/`, per-machine changes in `build_files/variants/`, config files in `system_files/`.

## Dell Latitude 5450 biometrics

Only the Intel laptop image includes these packages. Boot the updated image
before setup. Enrollment is local to the laptop. The image keeps Aurora's
password and PAM configuration and includes both SELinux policies.

### Face unlock

Run `irlume doctor`, then `irlume tui`. Check that **Cameras** shows the
integrated RGB and IR pair, enroll under **Faces**, and use **Test
authentication for this account** before changing login settings.
The OBS virtual camera can change the device numbers.

Preview the changes with `sudo irlume login enable`. The default plan covers
both Plasma Login and the lock screen. Run `sudo irlume login enable --apply`
only if you want both. Leave the password field empty and press Enter to
request a scan, or type your password as usual. Keep sudo, application
prompts and wallet integration off during testing. To undo the login changes,
run `sudo irlume login disable --apply`. [Irlume setup guide](https://github.com/archledger/irlume/blob/main/docs/user/SETUP.md)

### Fingerprint reader

The Broadcom ControlVault 3+ reader (`0a5c:5865`) uses the experimental
[libfprint-tod driver](https://copr.fedorainfracloud.org/coprs/grahamwhiteuk/libfprint-tod/).
The [laptop build](build_files/variants/main.sh) pins the driver and firmware
to `6.4.372_6.4.062.0` and keeps the plugin inactive until you opt in.

**Activation can flash the reader firmware.** Connect AC power and keep
the laptop awake until initialization finishes. Rolling back Aurora does
not undo a firmware update. To activate, enroll and verify a finger, run
the following commands in order.

```bash
sudo enable-dell-fingerprint
fprintd-enroll
fprintd-verify
```

Aurora's existing fingerprint settings cover the KDE lock screen and sudo.
If initialization fails, check `journalctl -b -u fprintd` before retrying.
To stop loading the plugin, remove its override after initialization finishes.

```bash
sudo rm /etc/systemd/system/fprintd.service.d/60-dell-cv3plus.conf
sudo systemctl daemon-reload
sudo systemctl restart fprintd.service
```

## Hotspot login detection

Both images use [NeverSSL](http://neverssl.com/) for NetworkManager's captive
portal check. The check uses plain HTTP so a hotspot can redirect it to the
login page. Fedora's five-minute interval stays unchanged.

Run `nmcli networking connectivity check` to test the connection. If it reports
`portal` on a working network, check whether NeverSSL's HTML still starts with
the text in [90-connectivity-neverssl.conf](system_files/usr/lib/NetworkManager/conf.d/90-connectivity-neverssl.conf).

## MikroTik WinBox

Both images include [WinBox](https://mikrotik.com/download/winbox) for managing
RouterOS devices. Open **WinBox** from the application launcher or run `winbox`.
The [build script](build_files/shared/45-winbox.sh) verifies the Linux archive
against a pinned SHA-256 checksum. Update the version and checksum together
when upgrading WinBox.

A per-user installation can take precedence over the image. Run `/usr/bin/winbox`
to launch the image copy directly.

## Wake-on-LAN

The NVIDIA desktop image enables wake on magic packets by default for wired
Ethernet. NetworkManager applies this setting to profiles with Wake-on-LAN
set to `default`. Explicit profile settings take precedence. The Intel laptop
image keeps Aurora's defaults.

Enable Wake-on-LAN in the desktop firmware as well. To check the active
setting, run `sudo ethtool <interface>` and look for `Wake-on: g`.

## Iosevka fonts

Both images include **Iosevka**, **Iosevka Term**, and **Iosevka Fixed**
system-wide. Select the family you prefer in your editor or terminal's font
settings. [Iosevka](https://typeof.net/Iosevka/)

## GameSir G7 Pro 8K and Chiaki-ng

Both images preinstall Chiaki-ng from Flathub on startup. Open it from the
application launcher to register your PlayStation.
[Flathub](https://flathub.org/apps/io.github.streetpea.Chiaki4deck) ·
[Console registration guide](https://chiaki-ng.github.io/chiaki-ng/setup/configuration/#registering-your-playstation)

Connect the G7 Pro 8K over USB or with its 2.4 GHz receiver. Use XInput mode.
If you need to switch modes, hold **View + Menu** for two seconds. Aurora ships
the `xpad` kernel driver for XInput. The image includes a USB quirk for units
that identify as `3537:1032`, `3537:1033` or `3537:1034` and immediately drop
out of XInput mode.
[GameSir manual](https://gamesir.com/support/manuals/gamesir-g7-pro-aimlabs-edition) ·
[USB workaround](https://github.com/broroeror/deadband/issues/44)

Both images include **Deadband**, an open-source Linux app for configuring
GameSir controllers. With the G7 Pro 8K in XInput mode, open Deadband from the
application launcher to adjust button assignments, sticks, triggers, lighting,
and polling rate where supported by your controller. The included udev rule
grants device access to the logged-in desktop user. Run `deadband --doctor` to
check detection and permissions.
[Deadband documentation](https://github.com/broroeror/deadband/tree/v0.7.0)

In Chiaki-ng, use **Settings → Controllers → Change Controller Mapping** to map
PlayStation controls such as the touchpad click to the GameSir.
[Chiaki-ng controller guide](https://chiaki-ng.github.io/chiaki-ng/setup/controlling/#using-a-non-playstation-controller-with-chiaki-ng)

## MX Master 3 pinch zoom

Both images include an opt-in helper for the Logitech MX Master 3 over its
Unifying receiver. Hold **Back** and turn the main wheel to send a touchpad
pinch to the app under the pointer. Apps with native pinch support, such as
Firefox and recent Okular releases, can use it.

1. In Solaar, set **Key/Button Diversion → Back Button → Regular**. If you use
   a different mouse manager, release any remapping it applies to Back.
2. Run `mx-master-pinch --check` to verify device access, then enable the
   helper with `systemctl --user enable --now mx-master-pinch.service`.

The service follows the desktop session and waits for the mouse after a
disconnect. To turn it off, run
`systemctl --user disable --now mx-master-pinch.service`. You can then choose
a different Back button diversion in Solaar.

## Quick file preview in Dolphin

Both images preinstall **GNOME Sushi** from Flathub on startup. Select a file
in Dolphin and press **Space** to preview it; press Space again to close the
preview. **Quick Preview** also appears in the right-click menu.
[Flathub](https://flathub.org/apps/org.gnome.NautilusPreviewer)

Space no longer toggles Dolphin's selection mode. Assign it another key in
**Settings → Configure Keyboard Shortcuts** if you use it.

The Space shortcut is applied at login to accounts that have no saved Dolphin
shortcut or toolbar changes yet. On an account that already has them, assign
Space to **Quick Preview** under **Context Menu Actions** in the same dialog.

## SSH server

Both images start the OpenSSH server at boot, and the firewall allows SSH.
Password login is enabled, as in the Fedora default. To allow keys only,
add a file such as `/etc/ssh/sshd_config.d/10-keys-only.conf` containing
`PasswordAuthentication no`, then run `sudo systemctl reload sshd`. To turn
the server off on one machine, run `sudo systemctl disable --now sshd`.

## Ardia browser

Both images include [Ardia](https://ardia.dev), a Chromium-based browser with
an Arc-style sidebar and uBlock Origin built in, from the signed upstream
`stable` RPM repository. Open it from the application launcher. To make it the
default browser, choose it in **System Settings → Default Applications → Web
browser**.

Updates arrive through image rebuilds; the repository is disabled outside the
build transaction. Because the RPM package manager owns the install, Ardia's built-in updater
leaves it alone.
[Linux install docs](https://ardia.dev/docs/linux)

## Mailspring and MCP

Both images include the native [Mailspring RPM](https://github.com/Foundry376/Mailspring/releases).
The [shared build script](build_files/shared/35-mailspring.sh) pins the release
and verifies its SHA-256 checksum. To upgrade, update the pin and checksum
and rebuild the images.

Set up [Mailspring's MCP server](https://www.getmailspring.com/docs/connect-ai-assistants-with-mcp)
separately on each machine after booting the updated image.

1. Open Mailspring and sign in to your mail accounts. Go to
   **Preferences → MCP Server**, turn on **Enable MCP Server** and check
   for **Running**.
2. Start with **Read Only** and limit access to the accounts and folders you
   want your assistant to see. Choose **Organize & Draft** if you want it to
   prepare replies and attach local files without sending mail.
3. Use **Quick Setup** for a supported client. For T3 Code or another HTTP
   client, use the endpoint shown under **Connection** (normally
   `http://127.0.0.1:2587/mcp`) and set the `Authorization` header to
   `Bearer <token>`. Keep each machine's token out of the image and Git.
4. Keep Mailspring running. Start a new chat and ask the assistant to list
   the connected mail accounts. Check **Activity Log** for `list_accounts`.

## Rex server

Both images include the Rex server and CLI from the signed upstream `preview`
RPM repository. Updates arrive through image rebuilds; the repository is disabled
outside the build transaction. No local RPM layering is needed.

After booting the updated image, run these commands as your normal user, without
sudo, following the [upstream quickstart](https://www.superlogical.com/rex/docs/linux/installation):

```bash
rex server install
rex server status
```

This sets up your personal server to start at boot and stay running while you
are logged out. With SSH access configured, check it from your client with
`ssh your-user@your-machine rex version`, then add
`ssh://your-user@your-machine` as a remote host in Rex. Personal servers run as
your own account; the shared and login server services are left disabled.

## Waydroid

Both images include Waydroid from Fedora and
[waydroid-helper](https://github.com/waydroid-helper/waydroid-helper) from its
upstream COPR. Updates arrive through image rebuilds; the COPR is disabled
after installation.

After booting the updated image, launch **Waydroid** in a Plasma Wayland
session and initialize Android using the
[upstream OTA URLs](https://docs.waydro.id/usage/install-on-desktops):
`https://ota.waydro.id/system` and `https://ota.waydro.id/vendor`.
Then enable the container service:

```bash
sudo systemctl enable --now waydroid-container.service
waydroid show-full-ui
```

Open **Waydroid Helper** to configure Android and install optional extensions
such as ARM translation. Android images and app data are initialized per
machine and persist across OS image updates.

For the NVIDIA desktop, follow the
[upstream software rendering instructions](https://docs.waydro.id/faq/get-waydroid-to-work-through-a-vm):
add `ro.hardware.gralloc=default` and `ro.hardware.egl=swiftshader` under
`[properties]` in `/var/lib/waydroid/waydroid.cfg`, then run
`sudo waydroid upgrade -o`. Software rendering is slower than GPU acceleration.

## Vicinae launcher

Both images include Vicinae from the COPR listed in the
[Linux installation guide](https://docs.vicinae.com/install/linux), plus Node.js
for extensions. Updates arrive through image rebuilds; the COPR is disabled
after installation.

Following the [KDE setup guide](https://docs.vicinae.com/quickstart/kde), the
`vicinae.service` user unit is enabled globally and starts with each Plasma
session after booting the updated image. No separate KDE Autostart entry is
needed. Check it with `systemctl --user status vicinae.service` and view logs
with `journalctl --user -u vicinae.service`.

In **System Settings → Keyboard → Shortcuts**, add a command shortcut for
`vicinae toggle` and choose your preferred keys. For example, to use
**Alt+Space**, first remove that binding from KRunner. Existing shortcuts are
preserved by the image.

Vicinae supports KDE Wayland blur directly. If its window does not receive
focus, set **System Settings → Window Management → Window Behavior → Focus →
Focus stealing prevention** to **Low**, as recommended upstream.

## RustDesk unattended Wayland access

Both images include the RustDesk unattended Wayland build and its private DRM
capture library. The root `rustdesk-drm.service` starts at boot. Open RustDesk
to configure your server and unattended-access credentials on each machine.

`build_files/shared/60-rustdesk.sh` downloads the tagged 1.5.3 x86_64 Debian
archive and verifies its pinned SHA-256. The image records the archive name,
URL, and digest in `/usr/share/aurora-base-image/rustdesk-asset.json`. Update the
version and checksum together to ship a different RustDesk release in the next
image build. [RustDesk 1.5.3 release](https://github.com/rustdesk/rustdesk/releases/tag/1.5.3)

The September 27, 2026 preview provided desktop and Plasma Login Manager access
after reboot on Aurora 44 with an RTX 3090. The build checks the packaged 1.5.3
binary and linked libraries. Login-screen access with 1.5.3 requires a hardware
test. [Upstream Wayland preview](https://rustdesk.com/blog/unattended-remote-access-wayland/)

### Moving from the temporary system extension

On the desktop used for testing, remove the extension **before booting this image**
so its older files and `/etc` service do not override the image installation.
From a local terminal or SSH (this stops RustDesk until the new image boots):

```bash
sudo ~/rustdesk-drm/remove.sh
```

Then switch to the built image and reboot. RustDesk user settings are preserved.
No system extension or local RPM layering is needed on the new image.
Check the service with `systemctl status rustdesk-drm.service`.

## Per-machine setup after install

**NetBird:** both images include the daemon, desktop app, and its GTK/WebKit
dependencies from the [official installation instructions](https://docs.netbird.io/get-started/install/linux).
The `netbird.service` is enabled at boot. Open NetBird to enroll each machine,
or run `sudo netbird up` (add `--management-url https://your-server` for a
self-hosted deployment). Credentials and device identity are not baked into
the image. NetBird updates arrive through image rebuilds; its RPM repository
is disabled outside the build transaction.

**Wireshark capture without root:** add yourself to the `wireshark` group, then log out and back in:

```bash
sudo usermod -aG wireshark "$USER"
```

**Flatpaks** listed in `system_files/usr/share/flatpak/preinstall.d/` install on first boot.

The first desktop login of Aurora's Homebrew owner (UID 1000) starts the
image's **Homebrew package** installation in the background. If Homebrew or the
network is unavailable, it retries every five minutes during the session.
Once the bundle succeeds, later logins skip it. View installation progress with
`journalctl --user -u aurora-brew-bundle.service -b`.

To apply an updated Brewfile manually, run

```bash
brew bundle --file=/usr/share/aurora-base-image/Brewfile
```

---

# Template documentation

This repository is meant to be a template for building your own custom [bootc](https://github.com/bootc-dev/bootc) image. This template is the recommended way to make customizations to any image published by the Universal Blue Project.

# Community

If you have questions about this template after following the instructions, try the following spaces:
- [Universal Blue Forums](https://universal-blue.discourse.group/)
- [Universal Blue Discord](https://discord.gg/WEu6BdFEtp)
- [bootc discussion forums](https://github.com/bootc-dev/bootc/discussions) - This is not an Universal Blue managed space, but is an excellent resource if you run into issues with building bootc images.

# How to Use

To get started on your first bootc image, simply read and follow the steps in the next few headings.
If you prefer instructions in video form, TesterTech created an excellent tutorial, embedded below.

[![Video Tutorial](https://img.youtube.com/vi/IxBl11Zmq5w/0.jpg)](https://www.youtube.com/watch?v=IxBl11Zmq5wE)

## Step 0: Prerequisites

These steps assume you have the following:
- A Github Account
- A machine running a bootc image (e.g. Bazzite, Bluefin, Aurora, or Fedora Atomic)
- Experience installing and using CLI programs

## Step 1: Preparing the Template

### Step 1a: Copying the Template

Select `Use this Template` on this page. You can set the name and description of your repository to whatever you would like, but all other settings should be left untouched.

Once you have finished copying the template, you need to enable the Github Actions workflows for your new repository.
To enable the workflows, go to the `Actions` tab of the new repository and click the button to enable workflows.

### Step 1b: Cloning the New Repository

Here I will defer to the much superior GitHub documentation on the matter. You can use whichever method is easiest.
[GitHub Documentation](https://docs.github.com/en/repositories/creating-and-managing-repositories/cloning-a-repository)

Once you have the repository on your local drive, proceed to the next step.

## Step 2: Initial Setup

### Step 2a: Creating a Cosign Key

Container signing is important for end-user security and is enabled on all Universal Blue images. By default the image builds *will fail* if you don't.

First, install the [cosign CLI tool](https://edu.chainguard.dev/open-source/sigstore/cosign/how-to-install-cosign/#installing-cosign-with-the-cosign-binary)
With the cosign tool installed, run inside your repo folder:

```bash
COSIGN_PASSWORD="" cosign generate-key-pair
```

The signing key will be used in GitHub Actions and will not work if it is password protected.

> [!WARNING]
> Be careful to *never* accidentally commit `cosign.key` into your git repo. If this key goes out to the public, the security of your repository is compromised.

Next, you need to add the key to GitHub. This makes use of GitHub's secret signing system.

<details>
    <summary>Using the Github Web Interface (preferred)</summary>

Go to your repository settings, under `Secrets and Variables` -> `Actions`
![image](https://user-images.githubusercontent.com/1264109/216735595-0ecf1b66-b9ee-439e-87d7-c8cc43c2110a.png)
Add a new secret and name it `SIGNING_SECRET`, then paste the contents of `cosign.key` into the secret and save it. Make sure it's the .key file and not the .pub file. Once done, it should look like this:
![image](https://user-images.githubusercontent.com/1264109/216735690-2d19271f-cee2-45ac-a039-23e6a4c16b34.png)
</details>
<details>
<summary>Using the Github CLI</summary>

If you have the `github-cli` installed, run:

```bash
gh secret set SIGNING_SECRET < cosign.key
```
</details>

### Step 2b: Choosing Your Base Image

To choose a base image, simply modify the line in the container file starting with `FROM`. This will be the image your image derives from, and is your starting point for modifications.
For a base image, you can choose any of the Universal Blue images or start from a Fedora Atomic system. Below this paragraph is a dropdown with a non-exhaustive list of potential base images.

<details>
    <summary>Base Images</summary>

- Bazzite: `ghcr.io/ublue-os/bazzite:stable`
- Aurora: `ghcr.io/ublue-os/aurora:stable`
- Bluefin: `ghcr.io/ublue-os/bluefin:stable`
- Universal Blue Base: `ghcr.io/ublue-os/base-main:latest`
- Fedora: `quay.io/fedora/fedora-bootc:44`

You can find more Universal Blue images on the [packages page](https://github.com/orgs/ublue-os/packages).
</details>

If you don't know which image to pick, choosing the one your system is currently on is the best bet for a smooth transition. To find out what image your system currently uses, run the following command:
```bash
sudo bootc status
```
This will show you all the info you need to know about your current image. The image you are currently on is displayed after `Booted image:`. Paste that information after the `FROM` statement in the Containerfile to set it as your base image.

### Step 2c: Changing Names

Change the `IMAGE_NAME` and `REPO_ORGANIZATION` variable inside the `image-template.env`

To commit and push all the files changed and added in step 2 into your Github repository:
```bash
git add Containerfile image-template.env cosign.pub
git commit -m "Initial Setup"
git push
```
Once pushed, go look at the Actions tab on your Github repository's page.  The green checkmark should be showing on the top commit, which means your new image is ready!

## Step 3: Switch to Your Image

From your bootc system, run the following command substituting in your Github username and image name where noted.
```bash
sudo bootc switch ghcr.io/<username>/<image_name>
```
This should queue your image for the next reboot, which you can do immediately after the command finishes. You have officially set up your custom image! See the following section for an explanation of the important parts of the template for customization.

# Repository Contents

## Containerfile

The [Containerfile](./Containerfile) defines the operations used to customize the selected image.This file is the entrypoint for your image build, and works exactly like a regular podman Containerfile. For reference, please see the [Podman Documentation](https://docs.podman.io/en/latest/Introduction.html).

## build.sh

The [build.sh](./build_files/build.sh) file is called from your Containerfile. It is the best place to install new packages or make any other customization to your system. There are customization examples contained within it for your perusal.

## build.yml

The [build.yml](./.github/workflows/build.yml) Github Actions workflow creates your custom OCI image and publishes it to the Github Container Registry (GHCR). By default, the image name will match the Github repository name.

# Building Disk Images

This template provides an out of the box workflow for creating disk images (ISO, qcow, raw) for your custom OCI image which can be used to directly install onto your machines.

This template provides a way to upload the disk images that is generated from the workflow to a S3 bucket. The disk images will also be available as an artifact from the job, if you wish to use an alternate provider. To upload to S3 we use [rclone](https://rclone.org/) which is able to use [many S3 providers](https://rclone.org/s3/).

## Setting Up ISO Builds

The [build-disk.yml](./.github/workflows/build-disk.yml) Github Actions workflow creates a disk image from your OCI image by utilizing the [bootc-image-builder](https://osbuild.org/docs/bootc/). In order to use this workflow you must complete the following steps:

1. Modify `disk_config/iso.toml` to point to your custom container image before generating an ISO image.
2. If you changed your image name from the default in `build.yml` then in the `build-disk.yml` file edit the `IMAGE_REGISTRY`, `IMAGE_NAME` and `DEFAULT_TAG` environment variables with the correct values. If you did not make changes, skip this step.
3. Finally, if you want to upload your disk images to S3 then you will need to add your S3 configuration to the repository's Action secrets. This can be found by going to your repository settings, under `Secrets and Variables` -> `Actions`. You will need to add the following
  - `S3_PROVIDER` - Must match one of the values from the [supported list](https://rclone.org/s3/)
  - `S3_BUCKET_NAME` - Your unique bucket name
  - `S3_ACCESS_KEY_ID` - It is recommended that you make a separate key just for this workflow
  - `S3_SECRET_ACCESS_KEY` - See above.
  - `S3_REGION` - The region your bucket lives in. If you do not know then set this value to `auto`.
  - `S3_ENDPOINT` - This value will be specific to the bucket as well.

Once the workflow is done, you'll find the disk images either in your S3 bucket or as part of the summary under `Artifacts` after the workflow is completed.

# Artifacthub

This template comes with the necessary tooling to index your image on [artifacthub.io](https://artifacthub.io). Use the `artifacthub-repo.yml` file at the root to verify yourself as the publisher. This is important to you for a few reasons:

- The value of artifacthub is it's one place for people to index their custom images, and since we depend on each other to learn, it helps grow the community. 
- You get to see your pet project listed with the other cool projects in Cloud Native.
- Since the site puts your README front and center, it's a good way to learn how to write a good README, learn some marketing, finding your audience, etc. 

[Discussion Thread](https://universal-blue.discourse.group/t/listing-your-custom-image-on-artifacthub/6446)

# Justfile Documentation

The `Justfile` contains various commands and configurations for building and managing container images and virtual machine images using Podman and other utilities. It is also used inside Github Actions.

## Required Utilities

Container build:
- [just](https://just.systems/man/en/introduction.html)
- [podman](https://docs.podman.io/en/latest)
- [jq](https://jqlang.org)

These are usually preinstalled on Universal Blue's Bootc Images.

Linting:
- shfmt
- shellcheck

## Environment Variables

These are all sourced from the `image-template.env` file.

- `image_name`: The name of the image (default: "image-template").
- `default_tag`: The default tag for the image (default: "latest").
- `bib_image`: The Bootc Image Builder (BIB) image (default: "quay.io/centos-bootc/bootc-image-builder:latest").

## Building The Image

All these recipes will work (with default values) without supplying any arguments to them, e.g. `just build`

### `just build`

Builds a container image using Podman.

```bash
just build $target_image $tag
```

Arguments:
- `$target_image`: The tag you want to apply to the image (default: `$image_name`).
- `$tag`: The tag for the image (default: `$default_tag`).

### Rechunking
We can flatten the layers of container images to make sure there isn't a single huge layer when your image gets published.
This does not make your image faster to download, just provides better resumability.

#### `just ostree-rechunk`
Rechunks the existing Image with [rpm-ostree](https://coreos.github.io/rpm-ostree/build-chunked-oci/)

```bash
just ostree-rechunk $target_image $tag
```

#### `just rechunk`
Rechunks the existing Image with [chunkah](https://github.com/coreos/chunkah), this is probably gonna be the default here at some point, try it out, it's cool.

```bash
just rechunk $target_image $tag
```

### Switching to the locally built image for testing

The image has to be in the containers-storage owned by root, to be able to rebase to it, see the `_rootful_load_image` recipe.

`sudo just build` and `sudo just ostree-rechunk` builds directly as root and allows you to skip the transfer to the root containers-storage.

You can rebase to all the images that are in your containers-storage:

```
sudo podman image list --filter=label=containers.bootc=1
```

See [man bootc switch](https://bootc.dev/bootc/man/bootc-switch.8.html) for more info.

```
sudo bootc switch --transport containers-storage localhost/myimage:latest
```

and reboot your system!

## Building and Running Virtual Machines and ISOs

The below commands all build QCOW2 images. To produce or use a different type of image, substitute in the command with that type in the place of `qcow2`. The available types are `qcow2`, `iso`, and `raw`.

### `just build-qcow2`

Builds a QCOW2 virtual machine image.

```bash
just build-qcow2 $target_image $tag
```

### `just rebuild-qcow2`

Rebuilds a QCOW2 virtual machine image.

```bash
just rebuild-vm $target_image $tag
```

### `just run-vm-qcow2`

Runs a virtual machine from a QCOW2 image.

```bash
just run-vm-qcow2 $target_image $tag
```

### `just spawn-vm`

Runs a virtual machine using systemd-vmspawn.

```bash
just spawn-vm rebuild="0" type="qcow2" ram="6G"
```

## File Management

### `just check`

Checks the syntax of all `.just` files and the `Justfile`.

### `just fix`

Fixes the syntax of all `.just` files and the `Justfile`.

### `just clean`

Cleans the repository by removing build artifacts.

### `just lint`

Runs shell check on all Bash scripts.

### `just format`

Runs shfmt on all Bash scripts.

## Additional resources

For additional driver support, ublue maintains a set of scripts and container images available at [ublue-akmod](https://github.com/ublue-os/akmods). These images include the necessary scripts to install multiple kernel drivers within the container (Nvidia, OpenRazer, Framework...). The documentation provides guidance on how to properly integrate these drivers into your container image.

## Community Examples

These are images derived from this template (or similar enough to this template). Reference them when building your image!

- [m2Giles' OS](https://github.com/m2giles/m2os)
- [bOS](https://github.com/bsherman/bos)
- [Homer](https://github.com/bketelsen/homer/)
- [Amy OS](https://github.com/astrovm/amyos)
- [VeneOS](https://github.com/Venefilyn/veneos)
