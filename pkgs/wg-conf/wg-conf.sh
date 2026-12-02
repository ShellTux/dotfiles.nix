#!/bin/sh
set -eu

secrets_dir=${WG_SECRETS_DIR:-/run/secrets/networking/wireguard/peers}
interface=${WG_INTERFACE:-}

usage() {
  cat <<'EOF'
Usage: wg-conf [OPTIONS] [CLIENT...]

List WireGuard clients and render a client configuration from the live
WireGuard interface.

Options:
  -h, --help             Show this help
  -l, --list             List available clients (default with no CLIENT)
  -i, --interface NAME   WireGuard interface (default: only active one)
  --qr                   Render the selected client as a QR code
  --raw                  Print the selected client configuration

Environment:
  WG_SECRETS_DIR   Directory containing <client>/private keys
                   (default: /run/secrets/networking/wireguard/peers)
  WG_INTERFACE     Default WireGuard interface
  WG_ENDPOINT      Public endpoint of the server (default: hostname -f)

Examples:
  sudo wg-conf
  sudo wg-conf --qr luisgois
EOF
}

die() {
  echo "$*" >&2
  exit 1
}

pick_interface() {
  if [ -n "$interface" ]; then
    printf '%s\n' "$interface"
    return
  fi

  # shellcheck disable=SC2046
  set -- $(wg show interfaces)
  [ "$#" -eq 0 ] && die "No WireGuard interfaces are up."
  [ "$#" -gt 1 ] && die "Multiple WireGuard interfaces are up: $*. Use --interface NAME."

  printf '%s\n' "$1"
}

get_endpoint() {
  if [ -n "${WG_ENDPOINT:-}" ]
  then
    printf '%s\n' "$WG_ENDPOINT"
    return
  fi

  hostname --fqdn 2>/dev/null || hostname
}

get_server_ip() {
  ip -4 -o addr show dev "$iface" \
    | awk '{ print $4 }' \
    | cut -d/ -f1 \
    | head -n 1
}

# Print "name<TAB>public_key<TAB>allowed_ips" for peers that have a private
# key under $secrets_dir. The private key is read from the runtime secret,
# never from the nix store.
list_clients() {
  peers=$(wg show "$iface" allowed-ips)

  found=false
  for secret in "$secrets_dir"/*/private
  do
    [ -f "$secret" ] || continue

    name=$(basename "$(dirname "$secret")")
    if ! public_key=$(wg pubkey < "$secret" 2>/dev/null)
    then
      echo "Skipping invalid private key: $secret" >&2
      continue
    fi

    allowed_ips=$(printf '%s\n' "$peers" | awk -F'\t' -v key="$public_key" '$1 == key { print $2; exit }')
    [ -n "$allowed_ips" ] || continue

    printf '%s\t%s\t%s\n' "$name" "$public_key" "$allowed_ips"
    found=true
  done

  [ "$found" = false ] && die "No client private keys found in $secrets_dir"
}

show_clients() {
  printf 'Available clients:\n'
  printf '%s\n' "$clients" | while IFS="$(printf '\t')" read -r name _public_key allowed_ips
  do
    [ -n "$name" ] || continue
    client_ip=${allowed_ips%%,*}
    printf '  %-20s %-20s %s:%s\n' "$name" "$client_ip" "$endpoint" "$listen_port"
  done
}

render_client() {
  name=$1
  line=$(printf '%s\n' "$clients" | awk -F'\t' -v n="$name" '$1 == n { print; exit }')
  [ -n "$line" ] || die "Unknown client: $name"

  allowed_ips=$(printf '%s\n' "$line" | cut -f3)
  client_ip=${allowed_ips%%,*}

  private_key=$(cat "$secrets_dir/$name/private")

  cat <<EOF
[Interface]
Address = ${client_ip}
PrivateKey = ${private_key}

[Peer]
PublicKey = ${server_public_key}
Endpoint = ${endpoint}:${listen_port}
AllowedIPs = ${server_tunnel_ip}/32
PersistentKeepalive = 25
EOF
}

list=false
qr=false
confs=

while [ "$#" -gt 0 ]
do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    -i|--interface)
      shift
      [ "$#" -gt 0 ] || die "Missing argument for --interface"
      interface=$1
      ;;
    -l|--list) list=true ;;
    --qr) qr=true ;;
    --raw) qr=false ;;
    -*) die "Unknown option: $1" ;;
    *)
      confs="$confs $1"
      ;;
  esac
  shift
done

iface=$(pick_interface)
server_public_key=$(wg show "$iface" public-key)
listen_port=$(wg show "$iface" listen-port)
endpoint=$(get_endpoint)
server_tunnel_ip=$(get_server_ip)

[ -n "$server_public_key" ] || die "Could not read the public key of $iface."
[ -n "$listen_port" ] || die "Could not read the listen port of $iface."
[ -n "$endpoint" ] || die "Could not determine the server endpoint. Set WG_ENDPOINT."
[ -n "$server_tunnel_ip" ] || die "Could not determine the tunnel address of $iface."

clients=$(list_clients)

if [ -z "$confs" ]
then
  list=true
fi

if [ "$list" = true ]
then
  show_clients
  [ -z "$confs" ] && exit 0
fi

# shellcheck disable=SC2086
for conf in $confs
do
  rendered=$(render_client "$conf")
  if [ "$qr" = true ]
  then
    printf '%s\n' "$rendered" | qrencode --type ansiutf8
  else
    printf '%s\n' "$rendered" | bat --plain --language=conf
  fi
done
