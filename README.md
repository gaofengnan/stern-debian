![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/stern-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/stern-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/stern-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/stern-debian)

<h1>
   <p align="center">
     <a href="https://github.com/stern/stern"><img src="https://github.com/dariogriffo/stern-debian/blob/main/stern-logo.png" alt="stern Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/stern-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>stern for Debian
   </p>
</h1>
<p align="center">
 stern tails the logs of many Kubernetes pods and containers at once, colour coded per pod, following pods as they come and go.
</p>

# stern for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [stern](https://github.com/stern/stern/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (ARMv7) - All distributions (built from upstream's `linux_arm` binary, GOARM=6)

These are the Linux architectures upstream publishes. There are no i386,
armel, ppc64el, s390x or riscv64 packages.

> ℹ️ The package and the command are both **`stern`**. Bash, zsh and fish
> completions are generated from the binary (`stern --completion <shell>`)
> and included.

stern is a statically linked Go binary with no dependencies. It talks to the
Kubernetes API directly with your kubeconfig (`~/.kube/config`, `$KUBECONFIG`
or `--kubeconfig`), so **`kubectl` does not have to be installed**. Clusters
whose kubeconfig uses an exec credential plugin (`aws`,
`gke-gcloud-auth-plugin`, `kubelogin`...) still need that plugin on the
`PATH`, exactly as with kubectl. stern has no self-updater: updates come
through apt.

Neither Debian nor Ubuntu packages stern. (bash-completion ships a generic
`_stern` fallback loader; the completion installed by this package takes
precedence and the two files don't collide.)

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the stern source code, see
[stern](https://github.com/stern/stern/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-stern-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-stern-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/stern-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y stern
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/stern-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <stern_version> <build_version> <architecture>
# Example: ./build.sh 1.35.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <stern_version> <build_version> all
# Example: ./build.sh 1.35.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to stern. This repo is only for _unofficial_ Debian packaging.
