from pathlib import Path
import json, hashlib
c=Path("paparazzi/models/get_transport_delay")
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
old=json.loads((c/"prepare/handoff.json").read_text())
for item in old["outputs"]:
 assert sha(c/item["path"])==item["sha256"],item
up=Path("_build/paparazzi/upstream/sw/airborne/filters/transport_delay.h")
ext=json.loads((c/"prepare/extraction.json").read_text())
assert sha(up)==ext["upstream_sha256"]
d=c/"prepare/caller-source";d.mkdir(exist_ok=True)
(d/"transport_delay.h").write_bytes(up.read_bytes())
(d/"paparazzi.h").write_text("/* Case-only dependency adapter: selected original header uses only uint8_t. */\n#include <stdint.h>\n")
request=json.loads((c/"prepare/verification-request.json").read_text())
request["prove"]=["no_error","termination"]
request["cbmc_recheck"]={"mode":"none"}
request["request_note"]="2026-11-27 user continuation: skip independent Rocq CBMC recheck; retain original C BMC; investigate actual initializer/update caller reachability and exact getter safety restrictions."
request["safe_restriction"]="For 0<=write_index<20 and 0<=delay_samples<=20, exclude (write_index=0,delay_samples=20); uniform delay bound0..19 permits all write indices. Valid readable initialized struct/buffer is independently required."
(c/"prepare/verification-request-20261127.json").write_text(json.dumps(request,indent=2)+"\n")
e={"schema":"five-caller-source-audit/1","original_commit":ext["upstream_commit"],"original_path":ext["upstream_path"],"original_sha256":sha(up),"snapshot":"prepare/caller-source/transport_delay.h","snapshot_sha256":sha(d/"transport_delay.h"),"adapter":"prepare/caller-source/paparazzi.h","adapter_sha256":sha(d/"paparazzi.h"),"adapter_scope":"Header consumes only uint8_t from paparazzi.h; supplied stdint.h. Original struct, macro and all function bodies unchanged.","getter_model_includes":"Getter only, no init/update/reset Csem model.","historical_handoff_hashes":"all verified"}
(c/"prepare/report/caller-source-audit.json").write_text(json.dumps(e,indent=2)+"\n")
print(json.dumps(e))
