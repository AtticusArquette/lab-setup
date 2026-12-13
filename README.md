# lab-setup

My workstation as code: the scripts and config that rebuild my Windows 11 + WSL2 dev machine from scratch, plus a running log of everything that broke along the way and how I fixed it.

It is the base layer for my other projects ([infra-ascent](https://github.com/AtticusArquette/infra-ascent), [acornhouse](https://github.com/AtticusArquette/acornhouse)): Docker, kind, Tailscale and Python all run inside the WSL environment this repo builds.

## What's in here

| Path | What it does |
|---|---|
| `windows/setup.ps1` | Elevated PowerShell bootstrap: package manager, core apps, copies `.wslconfig`, installs Ubuntu 26.04, blocks OneDrive sync via policy |
| `windows/packages.config` | Package list for the bootstrap (PowerShell 7, VS Code) |
| `windows/wslconfig` | WSL2 settings: mirrored networking, DNS tunnelling, memory/CPU caps, gradual memory reclaim, sparse VHD |
| `wsl/setup.sh` | Ubuntu side: base tooling, Python venv support, Docker Engine from Docker's own signed apt repo |
| `wsl/dotfiles/vimrc` | Vim tuned for config work: visible tabs and trailing spaces, line numbers, 2-space YAML / 4-space Python |
| [`GOTCHAS.md`](GOTCHAS.md) | The troubleshooting log (see below) |

## Usage

```powershell
# Windows, elevated PowerShell
.\windows\setup.ps1
```

```bash
# then inside WSL
./wsl/setup.sh
```

## GOTCHAS.md: the useful part

Every problem I hit is written up with the symptom, the cause and the fix, so the next rebuild doesn't repeat it. Current entries:

- **Docker:** "all predefined address pools have been fully subnetted"
- **kind on WSL:** pods failing with "too many open files" (inotify limits, confirmed to survive `wsl --shutdown`)
- **Tailscale + Caddy sidecar:** serving HTTPS on a tailnet from Docker
- **VPN conflicts:** Tailscale stuck in "starting / NoState" alongside a commercial VPN
- **Defender vs WSL:** file-scanning performance
- **Hyper-V:** Ubuntu guest install
- General Windows and WSL notes

## Design choices

- **Mirrored networking + DNS tunnelling:** WSL shares the host's network stack, so localhost, VPNs and Tailscale behave the same on both sides.
- **Docker Engine, not Docker Desktop:** installed natively in WSL from Docker's signed repo. No licence questions, no extra VM.
- **Everything as files:** the machine can be rebuilt from this repo; nothing important lives only in a settings dialog.
