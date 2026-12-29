import json
import math

with open("schemas/spatial_constitution.json", "r") as f:
    config = json.load(f)

R_EARTH_FT = 20902231.0  # Mean Earth radius in feet
OZONE_FT = 82000
STEP_FT = 1000           # Sampling every 1,000 ft of the 1-ft ENU stack for WebGL rendering

nodes = []

for alt in range(0, OZONE_FT + STEP_FT, STEP_FT):
    r_pos = R_EARTH_FT + alt
    r_neg = -(R_EARTH_FT + alt)  # Cross-invaginated subzero shadow radius

    # Positive Zenith ENU Node
    nodes.append({
        "id": f"ENU-Z-{alt}FT",
        "uri": f"{config['ground_anchor']['uri']}/zenith/{alt}ft",
        "r_norm": round(r_pos / R_EARTH_FT, 6),
        "axis": "ZENITH_VERTICAL",
        "polarity": "+"
    })

    # 90-Degree Horizontal Cross-Pipe Node
    nodes.append({
        "id": f"ENU-H90-{alt}FT",
        "uri": f"{config['ground_anchor']['uri']}/horiz90/{alt}ft",
        "r_norm": round(r_pos / R_EARTH_FT, 6),
        "axis": "HORIZONTAL_90_DEG",
        "polarity": "+"
    })

    # Negative Polarity Shadow Twin Witness Node
    nodes.append({
        "id": f"-ENU-Z-{alt}FT",
        "uri": f"{config['shadow_twin_origin']['uri']}/zenith/-{alt}ft",
        "r_norm": round(r_neg / R_EARTH_FT, 6),
        "axis": "INVAGINATED_SHADOW",
        "polarity": "-"
    })

output = {
    "meta": config,
    "total_1ft_increments": OZONE_FT,
    "rendered_nodes": nodes
}

with open("docs/telemetry_payload.json", "w") as f:
    json.dump(output, f, indent=2)

print(f"Compiled {len(nodes)} spatial nodes for GitHub Pages.")
