#!/usr/bin/env bash
# Local diagnostic edition of nmap-fast-scanner.
set -euo pipefail
export LC_ALL=C

udp_scan=false
ports_only=false
host=127.0.0.1
host_set=false

usage() {
    cat <<'HELP'
Usage: nmap-fast-scan.sh [--ports-only] [--udp] [127.0.0.1]

  --ports-only   Print confirmed open ports only; skip service detection.
  --udp          Check a fixed set of common local UDP ports;
                 implies --ports-only and requires root privileges.
  -h, --help     Show this help.

This edition checks the IPv4 loopback interface only.
HELP
}

fail() { printf '[!] %s\n' "$*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --ports-only) ports_only=true ;;
        --udp) udp_scan=true; ports_only=true ;;
        -h|--help) usage; exit 0 ;;
        -*) fail "Unknown option: $1" ;;
        *)
            [[ "$host_set" == false ]] || fail 'Only one local host is supported'
            [[ "$1" == 127.0.0.1 ]] || fail 'Only 127.0.0.1 is supported'
            host="$1"
            host_set=true
            ;;
    esac
    shift
done

command -v nmap >/dev/null 2>&1 || fail 'nmap is not installed'

if $udp_scan; then
    (( EUID == 0 )) || fail 'UDP scanning requires root privileges'
    protocol=udp
    scan_args=(-sU -p 53,67,68,123,161,500,1900,5353)
else
    protocol=tcp
    scan_args=(-sT --top-ports 100)
fi

printf '[*] Local %s port discovery: %s\n' "$protocol" "$host" >&2
if ! report=$(nmap -n "${scan_args[@]}" "$host"); then
    fail 'Initial Nmap scan failed'
fi

# Parse only exact open states; open|filtered is not confirmed open.
ports=$(awk -v proto="$protocol" '
    $1 ~ ("^[0-9]+/" proto "$") && $2 == "open" {
        split($1, a, "/"); print a[1]
    }
' <<< "$report")

if [[ -z "$ports" ]]; then
    printf '[*] No confirmed open %s ports found\n' "$protocol" >&2
    exit 0
fi

if $ports_only; then
    while IFS= read -r port; do
        printf '%s %s/%s\n' "$host" "$port" "$protocol"
    done <<< "$ports"
    exit 0
fi

# Stage 2: ordinary service identification on local TCP ports only.
port_csv=$(paste -sd, <<< "$ports")
printf '[*] Local TCP service identification\n' >&2
nmap -n -sT -sV -p "$port_csv" "$host"
