PORT SCAN

OVERVIEW
Port Scan is a live, host-based port info tool designed for
deep visibility into active network sockets on Linux systems.

Unlike traditional scanners, Port Scan focuses on ground truth:
what the operating system kernel is actually exposing, which process
owns each socket, and whether that socket is reachable locally,
internally, or from the public internet.

The tool is designed to be:
- Fast
- Dependency-light.
- User-friendly.
- Incident-response ready.

It is intended for real-world defensive analysis, auditing, and
troubleshooting — not theory or simulations.

FEATURES
- Live, auto-updating terminal table (htop-style).
- Uses ss for authoritative socket data.
- Per-port process attribution (PID, user, binary).
- Full executable path resolution.
- SHA256 hashing of owning binaries.
- Process start time visibility.
- Accurate exposure classification:
    - LOCAL
    - INTERNAL
    - MULTICAST
    - LINK-LOCAL
    - INTERNET
- Color-coded output for rapid risk assessment.
- Automatic logging of all displayed data to disk.
- No agents, no daemons, no Python dependencies (runtime).
- Suitable for production and incident response environments.

EXPOSURE CLASSIFICATION LOGIC
Port Scan classifies exposure based on socket binding address:

LOCAL
  - 127.0.0.1
  - ::1
  Only reachable from the local host.

INTERNAL
  - RFC1918 IPv4 ranges (10/8, 172.16/12, 192.168/16)
  Reachable within LAN or VPN environments.

MULTICAST
  - IPv4 multicast (224.0.0.0/4, 239.0.0.0/8)
  - IPv6 multicast (ff00::/8)
  Discovery and broadcast traffic.

LINK-LOCAL
  - IPv6 fe80::/10
  Interface-scoped, never internet-routable.

INTERNET
  - 0.0.0.0
  - ::
  - Public IPv4/IPv6 addresses
  Routable and externally reachable.

This classification is host-level accurate and intentionally does not
attempt to guess firewall or perimeter controls.

REQUIREMENTS
- Linux operating system.
- Bash
- Core utilities:
    - ss
    - ps
    - awk
    - sed
    - readlink
    - sha256sum
    - tput

Root privileges are NOT required, but running as root will provide
more complete visibility in some environments.

USAGE
1. Make the script executable: chmod +x portscan.sh

2. Run the script: ./portscan.sh

3. Observe live port feed in the terminal.

4. Review logs written to the current working directory: port_info_YYYYMMDD_HHMMSS.txt

The display refreshes automatically every 2 seconds.

Terminate with CTRL+C.

INTENDED USE CASES
- Detecting unintended or unauthorized exposed services.
- Incident response and triage.
- Change validation after deployments or updates.
- Baseline creation and drift detection.
- Developer and operator self-auditing.
- Network behavior debugging.

DESIGN PHILOSOPHY
Port Scan follows a strict design philosophy:

- One tool, one purpose.
- Prefer kernel truth over assumptions.
- No dashboards, no agents, no magic.
- Output should be useful under pressure.
- Logs should stand on their own as evidence.

LEGAL DISCLAIMER
This software is provided "AS IS", without warranty of any kind,
express or implied, including but not limited to the warranties of
merchantability, fitness for a particular purpose, and noninfringement.

The authors and contributors shall not be held liable for any claim,
damages, or other liability, whether in an action of contract, tort,
or otherwise, arising from, out of, or in connection with the software
or the use or other dealings in the software.

This tool is intended for use only on systems you own or are explicitly
authorized to analyze. Unauthorized use against systems you do not
own or have permission to assess may violate local, national, or
international laws.

By using this software, you agree that you are solely responsible for
its use and any consequences thereof.