#!/usr/bin/env bash

INTERVAL=2
LOGFILE="port_info_$(date +%Y%m%d_%H%M%S).txt"

# Colors
RED=$(tput setaf 1)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
CYAN=$(tput setaf 6)
MAGENTA=$(tput setaf 5)
BLUE=$(tput setaf 4)
BOLD=$(tput bold)
RESET=$(tput sgr0)

print_header() {
  printf "%b\n" \
"PROTO | LOCAL_ADDR                | STATE  | EXPOSURE     | PID   | USER     | PROC        | START TIME                | EXE PATH                              | SHA256"
}

classify_exposure() {
  addr="$1"

  # IPv4
  if [[ "$addr" == 127.0.0.1:* ]]; then
    echo "LOCAL $GREEN"
  elif [[ "$addr" == 10.*:* || "$addr" == 192.168.*:* || "$addr" =~ ^172\.(1[6-9]|2[0-9]|3[0-1])\..* ]]; then
    echo "INTERNAL $YELLOW"
  elif [[ "$addr" == 224.*:* || "$addr" == 239.*:* ]]; then
    echo "MULTICAST $BLUE"
  elif [[ "$addr" == 0.0.0.0:* ]]; then
    echo "INTERNET $RED"
  # IPv6
  elif [[ "$addr" == "[::1]:"* ]]; then
    echo "LOCAL $GREEN"
  elif [[ "$addr" == "[fe80:"* ]]; then
    echo "LINK-LOCAL $BLUE"
  elif [[ "$addr" == "[ff"* ]]; then
    echo "MULTICAST $BLUE"
  elif [[ "$addr" == "[::]:"* ]]; then
    echo "INTERNET $RED"
  else
    echo "INTERNET $RED"
  fi
}

while true; do
  clear
  echo "${BOLD}${CYAN}Live Port Intelligence (refresh ${INTERVAL}s)${RESET}"
  echo "Log file: $LOGFILE"
  echo

  HEADER=$(print_header)
  echo "$HEADER"
  echo "---------------------------------------------------------------------------------------------------------------------------------------"

  {
    echo "$HEADER"
    echo "---------------------------------------------------------------------------------------------------------------------------------------"
  } >> "$LOGFILE"

  ss -tulpenH | while read -r line; do
    proto=$(awk '{print $1}' <<< "$line")
    state=$(awk '{print $2}' <<< "$line")
    local_addr=$(awk '{print $5}' <<< "$line")

    pid=$(sed -n 's/.*pid=\([0-9]*\).*/\1/p' <<< "$line")
    [[ -z "$pid" ]] && continue

    user=$(ps -p "$pid" -o user= 2>/dev/null)
    proc=$(ps -p "$pid" -o comm= 2>/dev/null)
    start=$(ps -p "$pid" -o lstart= 2>/dev/null)
    exe=$(readlink -f "/proc/$pid/exe" 2>/dev/null)

    if [[ -f "$exe" ]]; then
      hash=$(sha256sum "$exe" | awk '{print $1}')
    else
      hash="N/A"
    fi

    read exposure exposure_color <<< "$(classify_exposure "$local_addr")"

    [[ "$state" == "LISTEN" ]] && state_color=$CYAN || state_color=$MAGENTA

    printf "%s | %-25s | %b%-6s%b | %b%-12s%b | %-5s | %-8s | %-11s | %-25s | %-35s | %s\n" \
      "$proto" \
      "$local_addr" \
      "$state_color" "$state" "$RESET" \
      "$exposure_color" "$exposure" "$RESET" \
      "$pid" \
      "$user" \
      "$proc" \
      "$start" \
      "$exe" \
      "$hash"

    printf "%s | %-25s | %-6s | %-12s | %-5s | %-8s | %-11s | %-25s | %-35s | %s\n" \
      "$proto" \
      "$local_addr" \
      "$state" \
      "$exposure" \
      "$pid" \
      "$user" \
      "$proc" \
      "$start" \
      "$exe" \
      "$hash" >> "$LOGFILE"

  done

  sleep "$INTERVAL"
done