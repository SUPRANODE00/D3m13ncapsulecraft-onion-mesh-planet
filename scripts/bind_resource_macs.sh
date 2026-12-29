#!/data/data/com.termux/files/usr/bin/bash
cd "$HOME/capsulecraft-atomic-mesh" || exit 1

SEED_HOST="EDGE-BCBW-84275778"
OUT_JSON="docs/player_resources.json"
RADAR_JSON="docs/radar_nodes.json"

gen_laa_mac() {
  local tag="$1"
  printf "%s|%s" "$SEED_HOST" "$tag" | sha256sum | awk '{
    h = toupper(substr($1, 1, 10))
    printf "D2:%s:%s:%s:%s:%s", substr(h,1,2), substr(h,3,2), substr(h,5,2), substr(h,7,2), substr(h,9,2)
  }'
}

MAC_ALPHA=$(gen_laa_mac "ALPHA_SENSORY")
MAC_BETA=$(gen_laa_mac "BETA_MOTOR")
MAC_GAMMA=$(gen_laa_mac "GAMMA_MEMORY")
MAC_DELTA=$(gen_laa_mac "DELTA_SPATIAL")
MAC_SHADOW=$(gen_laa_mac "SUBZERO_SHADOW")

cat << JSON > "$OUT_JSON"
{
  "schema": "D3M13N-PLAYER-RESOURCE-MAC-V1",
  "host_node": "$SEED_HOST",
  "owner": "SUPRANODE00",
  "signature": "/L𖤐R/",
  "resources": [
    {
      "node_id": "PHYS-WATCH-LEFT",
      "role": "HERMETIC_LEFT_RECEPTOR",
      "ble_mac": "DC:71:DD:2C:F2:3D",
      "mac_type": "HARDWARE_PUBLIC",
      "rig_socket": "LeftWrist_Socket",
      "rig_offset": [-0.48, 1.05, 0.22],
      "color_hex": "0x00f0ff",
      "lat": 29.7604,
      "lon": -95.3698
    },
    {
      "node_id": "PHYS-RING-RIGHT",
      "role": "PHYSICAL_RIGHT_RECEPTOR",
      "ble_mac": "07:32:00:0A:41:79",
      "mac_type": "HARDWARE_PUBLIC",
      "rig_socket": "RightHand_Socket",
      "rig_offset": [0.48, 0.92, 0.25],
      "color_hex": "0xffaa00",
      "lat": 29.7604,
      "lon": -95.3698
    },
    {
      "node_id": "PHYS-AUDIO-CRANIAL",
      "role": "CRANIAL_OMNI_TRANSCEIVER",
      "ble_mac": "E8:8F:16:6C:78:75",
      "mac_type": "HARDWARE_PUBLIC",
      "rig_socket": "HeadCrown_Socket",
      "rig_offset": [0.0, 1.82, 0.0],
      "color_hex": "0xff00ff",
      "lat": 29.7604,
      "lon": -95.3698
    },
    {
      "node_id": "NODE-01-ALPHA",
      "role": "SENSORY_OMNI_LENS",
      "ble_mac": "$MAC_ALPHA",
      "mac_type": "LAA_VIRTUAL_MESH",
      "rig_socket": "Visor_Front_Socket",
      "rig_offset": [0.0, 1.68, 0.28],
      "color_hex": "0x00ffcc",
      "lat": 30.1204,
      "lon": -95.7298
    },
    {
      "node_id": "NODE-02-BETA",
      "role": "MOTOR_KINETIC_CORE",
      "ble_mac": "$MAC_BETA",
      "mac_type": "LAA_VIRTUAL_MESH",
      "rig_socket": "Chest_Core_Socket",
      "rig_offset": [0.0, 1.28, 0.18],
      "color_hex": "0xff5500",
      "lat": 29.4004,
      "lon": -95.0098
    },
    {
      "node_id": "NODE-03-GAMMA",
      "role": "MEMORY_ARCHIVE_ORB",
      "ble_mac": "$MAC_GAMMA",
      "mac_type": "LAA_VIRTUAL_MESH",
      "rig_socket": "LeftShoulder_Orbit",
      "rig_offset": [-0.62, 1.52, -0.15],
      "color_hex": "0x0088ff",
      "lat": 30.4504,
      "lon": -94.9198
    },
    {
      "node_id": "NODE-04-DELTA",
      "role": "SPATIAL_RADAR_BEACON",
      "ble_mac": "$MAC_DELTA",
      "mac_type": "LAA_VIRTUAL_MESH",
      "rig_socket": "RightShoulder_Orbit",
      "rig_offset": [0.62, 1.52, -0.15],
      "color_hex": "0xffd700",
      "lat": 29.0704,
      "lon": -95.8198
    },
    {
      "node_id": "NODE-05-SHADOW",
      "role": "SUBZERO_ANTIPODE_ANCHOR",
      "ble_mac": "$MAC_SHADOW",
      "mac_type": "LAA_VIRTUAL_MESH",
      "rig_socket": "Nadir_Root_Socket",
      "rig_offset": [0.0, -0.25, 0.0],
      "color_hex": "0x9d00ff",
      "lat": -29.7604,
      "lon": 84.6302
    }
  ]
}
JSON

echo "=== BOUND PLAYER-RESOURCE MAC REGISTRY ==="
cat "$OUT_JSON" | awk -F'"' '
  /"node_id":/ { id=$4 }
  /"role":/    { role=$4 }
  /"ble_mac":/ { mac=$4 }
  /"rig_socket":/ { printf "%-18s | %-25s | %-17s | %s\n", id, role, mac, $4 }
' | sed 's/^[ \t]*//'

if [ -f "$RADAR_JSON" ] && [ -x ./scripts/manage_radar_nodes.sh ]; then
  for entry in \
    "NODE-01-ALPHA|SENSORY OMNI LENS|30.1204|-95.7298|1.14|0x00ffcc|BLE:$MAC_ALPHA" \
    "NODE-02-BETA|MOTOR KINETIC CORE|29.4004|-95.0098|1.14|0xff5500|BLE:$MAC_BETA" \
    "NODE-03-GAMMA|MEMORY ARCHIVE ORB|30.4504|-94.9198|1.16|0x0088ff|BLE:$MAC_GAMMA" \
    "NODE-04-DELTA|SPATIAL RADAR BEACON|29.0704|-95.8198|1.16|0xffd700|BLE:$MAC_DELTA"; do
    IFS='|' read -r nid nlbl nlat nlon nalt nhex nbind <<< "$entry"
    if ! grep -q "$nid" "$RADAR_JSON"; then
      ./scripts/manage_radar_nodes.sh add "$nid" "$nlbl" "$nlat" "$nlon" "$nalt" "$nhex" "$nbind"
    fi
  done
fi
