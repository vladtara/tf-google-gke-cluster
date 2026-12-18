"""Export only public, validated cost fields. Terraform plans stay private."""
import json
from decimal import Decimal
from pathlib import Path

state = Path(".state")
diff = json.loads((state / "diff.json").read_text())
project, = diff["projects"]
report = {}
for side, section in (("base", "pastBreakdown"), ("head", "breakdown")):
    plan = json.loads((state / f"{side}.json").read_text())
    pool, = [r["values"] for r in plan["planned_values"]["root_module"]["resources"]
             if r["address"] == "google_container_node_pool.this"]
    costs = {r["name"]: Decimal(r["monthlyCost"]) for r in project[section]["resources"]}
    node = costs["google_container_node_pool.this"]
    cluster = costs["google_container_cluster.this"]
    total = Decimal(project[section]["totalMonthlyCost"])
    if min(node, cluster) <= 0 or node + cluster != total or pool["location"] != "us-central1-c":
        raise SystemExit(f"Unsupported or incomplete GKE estimate for {side}")
    report[side] = dict(nodes=pool["node_count"], machine=pool["node_config"][0]["machine_type"],
                        usd=str(total))

delta = Decimal(diff["diffTotalMonthlyCost"])
if delta != Decimal(report["head"]["usd"]) - Decimal(report["base"]["usd"]):
    raise SystemExit("Inconsistent cost delta")
report["delta"] = str(delta)
(state / "report.json").write_text(json.dumps(report, indent=2) + "\n")
print(f"Verified cost difference: {delta:+.2f} USD/month")
