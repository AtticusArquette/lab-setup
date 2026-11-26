# Lab gotchas

## Docker: "all predefined address pools have been fully subnetted"
- Cause: full-tunnel VPN (Surfshark) adds 0.0.0.0/1 + 128.0.0.0/1 routes; with WSL mirrored
  networking Docker sees them and thinks every pool subnet overlaps.
- Fix: give each compose project an explicit subnet:
    networks:
      <name>:
        ipam:
          config:
            - subnet: 172.30.X.0/24
- Subnet plan: acornhouse 172.30.10.0/24 | hvac 172.30.20.0/24 | next 172.30.30.0/24

## Windows
- Renaming a local user while logged in breaks winget/Appx (0x80070534) until sign out/in.
- winget = per-user, run non-admin. Choco = machine-wide, run as admin.
- powershell-core via Choco on Win11: add --ignore-dependencies (KB3118401 fails).
- Chrome via Choco can fail checksum when Google updates; wait and retry.

## WSL
- Ubuntu has no browser: export BROWSER="explorer.exe" in ~/.bashrc.
- Group changes (docker group) need wsl --shutdown to apply.

## Tailscale + Caddy sidecar
- Set TS_SOCKET=/var/run/tailscale/tailscaled.sock or Caddy gets a symlink to its own empty /tmp.
- Enable HTTPS Certificates (admin > DNS) or cert requests fail; Caddy falls back to Let's Encrypt and gets NXDOMAIN.
- Caddyfile: tls { get_certificate tailscale }
- First Tailscale cert can take a few minutes. Let it finish.
- network_mode: service:tailscale binds to the container ID. Recreate caddy whenever tailscale is recreated.
- After changing .env: docker compose up -d --force-recreate (restart doesn't reread .env).
- Auth keys are shown once; copy with the button. "API key does not exist" = truncated/wrong key.
- Pasting multi-line commands: docker compose up can swallow the following lines. Use && or run one at a time.

## Surfshark + Tailscale
- Don't run both on Windows: Surfshark knocks Tailscale offline. Use one at a time (app bypass is the only reliable fix; IP bypass is fragile).

## Defender + WSL performance
- Find disk: Get-ChildItem HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss | Get-ItemProperty | Select DistributionName, BasePath
- Add-MpPreference -ExclusionPath <BasePath>\ext4.vhdx ; Add-MpPreference -ExclusionProcess vmmemWSL

- Windows Tailscale service set to Manual (avoid clash with Surfshark). Start-Service Tailscale before using the tailnet from Windows.

## Tailscale stuck "starting / NoState" after Surfshark
- Fully disconnect + close Surfshark; disable its startup/auto-connect
- Restart-Service Tailscale; if still stuck: Stop-Service -Force, kill tailscale*, Start-Service, tailscale up
- Leftover Surfshark Wintun/WireGuard adapter still Up -> reboot
- acornhouse container is unaffected (it has its own tailscaled)

## Hyper-V Ubuntu install
- After install: eject ISO (Set-VMDvdDrive -Path $null) AND set boot to disk (Set-VMFirmware -FirstBootDevice (Get-VMHardDiskDrive ...)). Otherwise it reboots into the installer / can panic.
- vmms service stopped = VMs and Default Switch invisible. Start-Service vmms; Set-Service vmms -StartupType Automatic
- Linux Gen2 VMs need -SecureBootTemplate MicrosoftUEFICertificateAuthority

- VM SSH: username on acornvm is 'neighfox' (not nathaniel). 'Permission denied (publickey)' can mean WRONG USERNAME. Check the server log: sudo journalctl -u ssh. ~/.ssh/config Host entry sets User.
