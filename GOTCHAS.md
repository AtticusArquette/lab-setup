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
