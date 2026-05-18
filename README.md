# ProxyMonitor

A native macOS app for real-time network traffic monitoring of Hysteria2 / proxy servers.  
Mirrors the web dashboard at your server, running natively on your Mac.

![Dark dashboard with RX/TX rate cards and a live chart](screenshot.png)

## Features

- **Live metrics** — RX/TX rate, total bytes, packet rate, CPU, memory, Hysteria2 connections, uptime
- **Real-time chart** — 60-second rolling line chart (RX in blue, TX in green)
- **Dark theme** — matches the GitHub-style web dashboard exactly
- **Configurable** — server URL, username, and password saved in macOS UserDefaults
- **1-second polling** — same cadence as the web interface

## Requirements

| | |
|---|---|
| macOS | 13.0 Ventura or later |
| Xcode | 15.0 or later |
| Server | `/stats` JSON endpoint with HTTP Basic Auth |

## Build & Run

```bash
git clone https://github.com/Joseph19820124/ProxyMonitor
open ProxyMonitor.xcodeproj
# Press ⌘R
```

## Configuration

On first launch (or via **ProxyMonitor → Settings…** / `⌘,`), enter:

| Field | Example |
|---|---|
| Server URL | `https://tokyo.chen-siyi.dev:8443` |
| Username | `admin` |
| Password | `your-password` |

Settings are stored in macOS UserDefaults — never committed to source.

## `/stats` API

The app polls `<server>/stats` every second, expecting JSON:

```json
{
  "ts": 1779080616.97,
  "iface": "eth0",
  "rx": 502760635,
  "tx": 424219384,
  "rx_pkts": 490529,
  "tx_pkts": 366517,
  "cpu": 0.49,
  "mem_total": 4102078464,
  "mem_used": 478732288,
  "mem_pct": 11.67,
  "load": ["0.01", "0.02", "0.00"],
  "uptime": 1466.14,
  "conn": 0
}
```

## Project Structure

```
ProxyMonitor/
├── ProxyMonitor.xcodeproj/
└── ProxyMonitor/
    ├── ProxyMonitorApp.swift   — App entry point (@main)
    ├── ContentView.swift       — Main window: header + grid + chart
    ├── StatsMonitor.swift      — ObservableObject: polling + state
    ├── StatCard.swift          — Reusable metric card
    ├── SettingsView.swift      — Connection settings sheet
    ├── Extensions.swift        — Color(hex:), formatters
    └── Info.plist
```

## License

MIT
