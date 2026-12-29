#!/data/data/com.termux/files/usr/bin/bash
# D3M13N CAPSULECRAFT - Externalized Radar Node Registry Manager (cat / sed / awk)
REGISTRY_FILE="$HOME/capsulecraft-atomic-mesh/docs/radar_nodes.json"

case "$1" in
  add)
    # Usage: ./scripts/manage_radar_nodes.sh add <ID> <LABEL> <LAT> <LON> <ALT_SCALE> <HEX_COLOR> <BINDING>
    ID="${2:-NODE-CUSTOM-01}"
    LABEL="${3:-EXTERNALIZED RELAY}"
    LAT="${4:-29.7604}"
    LON="${5:--95.3698}"
    ALT="${6:-1.10}"
    HEX="${7:-0x00ff88}"
    BIND="${8:-URI:EXTERNAL}"

    NEW_OBJ=$(cat <<ITEM
    ,{
      "id": "$ID",
      "label": "$LABEL",
      "lat": $LAT,
      "lon": $LON,
      "alt_scale": $ALT,
      "hex_color": "$HEX",
      "binding": "$BIND"
    }
ITEM
)
    awk -v entry="$NEW_OBJ" '
    /^  ]/ { print entry }
    { print }
    ' "$REGISTRY_FILE" > "${REGISTRY_FILE}.tmp" && mv "${REGISTRY_FILE}.tmp" "$REGISTRY_FILE"
    echo "[+] Added LED node: $ID ($LAT, $LON)"
    ;;
  list)
    cat "$REGISTRY_FILE" | awk -F'"' '
    /"id":/ { id=$4 }
    /"label":/ { lbl=$4 }
    /"lat":/ { gsub(/[, ]/, "", $3); lat=$3 }
    /"lon":/ { gsub(/[, ]/, "", $3); lon=$3; printf "%-22s | %-25s | %8s, %9s\n", id, lbl, lat, lon }
    ' | sed 's/^[ \t]*//'
    ;;
  push)
    cd "$HOME/capsulecraft-atomic-mesh" || exit 1
    git add docs/radar_nodes.json
    git commit -m "Update externalized 3D radar LED node registry"
    git push origin main
    ;;
  *)
    echo "Usage:"
    echo "  $0 list"
    echo "  $0 add <ID> <LABEL> <LAT> <LON> <ALT_SCALE> <HEX_COLOR> <BINDING>"
    echo "  $0 push"
    ;;
esac
