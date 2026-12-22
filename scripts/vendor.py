"""Rebuild the reviewed read-only slice from an authorized local checkout."""
import json
import re
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
spec = json.loads((root / ".github/business-api.json").read_text())
source = Path(sys.argv[1])
iface = spec["interface"]
reader = spec["memory"]
upstream = "zabaputil_if_bus_mm_" + spec["object"]
mock = upstream.replace("_if_", "_cl_") + "_m"

def load(name):
    ref = spec["commit"] + ":src/02/" + name
    return subprocess.check_output(["git", "-C", source, "show", ref], text=True)

def emit(name, text):
    path = root / "src" / name
    if "--check" in sys.argv:
        if path.read_text() != text:
            raise SystemExit("Vendor drift: " + name)
    else:
        path.write_text(text)

contract = load(upstream + ".intf.abap")
implementation = load(mock + ".clas.abap")
notice = '" Adapted from business-api (MIT). See LICENSES-THIRD-PARTY.txt.\n'
api = notice + "INTERFACE " + iface + " PUBLIC.\n"
state = ""
methods = ""
for table, entry in spec["tables"].items():
    method = entry["method"]
    fields = entry["fields"]
    keys = entry["keys"]
    structure = re.search(r"BEGIN OF ty_s_" + table + r",(.*?)END OF ty_s_" + table, contract, re.S)[1]
    api += "  TYPES: BEGIN OF ty_s_" + table + ",\n"
    for field in fields:
        line = re.search(r"^\s*(" + field + r" +TYPE (?:c|n|d|p)(?: LENGTH \d+)?(?: DECIMALS \d+)?,)", structure, re.M)[1]
        api += "           " + line + "\n"
    api += f"         END OF ty_s_{table},\n         ty_t_{table} TYPE STANDARD TABLE OF ty_s_{table} WITH DEFAULT KEY.\n"
    for key in keys:
        if "ty_r_" + key + " " not in api:
            api += f"  TYPES ty_r_{key} TYPE RANGE OF ty_s_{table}-{key}.\n"
    signature = re.search(r"    METHODS " + method + r"\n.*?et_bapiret +TYPE bapirettab\.", contract, re.S)[0]
    # Restrict the contract to typed key ranges, optional unit and error flag.
    for key in keys:
        signature = re.sub(r"(it_" + key + r" +TYPE )STANDARD TABLE( OPTIONAL)?", r"\1ty_r_" + key, signature)
    signature = re.sub(r"^ +(?:it_selopt|iv_max_rows|it_bwart|it_budat) .*\n", "", signature, flags=re.M)
    signature = re.sub(r"\n +et_bapiret +TYPE bapirettab\.", ".", signature)
    if "zabaputil" in signature or "STANDARD TABLE" in signature:
        raise ValueError("Unreviewed dependency")
    api += "\n" + "\n".join(line[2:] for line in signature.splitlines()) + "\n"
    state += f"    DATA t_{table} TYPE {iface}=>ty_t_{table}.\n"
    body = re.search(r"  METHOD " + upstream + "~" + method + r"\..*?  ENDMETHOD\.", implementation, re.S)[0]
    # Keep only the selected source loop. Inject rows instead of the global fixture.
    loop = body[body.index("    LOOP AT ", body.index("    CLEAR:")):]
    loop = loop[loop.index("    LOOP AT lt_marm "):] if table == "marm" else loop
    filters = re.findall(r"range_match\( iv_value = ls_\w+-(\w+)\s+it_range = it_(\w+) \)", loop)
    assert all((k,k) in filters for k in keys)
    loop = re.sub(r"^    LOOP AT .*? INTO DATA\((ls_\w+)\)\.", r"    LOOP AT t_" + table + r" INTO \1.", loop)
    checks = [f"ls_{table}-{k} NOT IN it_{k}" for k in keys]
    local = f"    DATA ls_{table} TYPE {iface}=>ty_s_{table}.\n"
    if table == "marm":
        local += "    DATA lv_meinh TYPE c LENGTH 3.\n    lv_meinh = iv_meinh.\n    CONDENSE lv_meinh.\n    TRANSLATE lv_meinh TO UPPER CASE.\n"
        checks.append("( lv_meinh IS NOT INITIAL AND ls_marm-meinh <> lv_meinh )")
    loop = loop.split("\n")[0] + "\n      IF " + "\n          OR ".join(checks) + ".\n" + loop[loop.index("        CONTINUE."):].split("    ENDLOOP.")[0] + "    ENDLOOP."
    methods += f"  METHOD {iface}~{method}.\n{local}    CLEAR: et_{table}, ev_is_error.\n{loop}\n  ENDMETHOD.\n"
emit(iface + ".intf.abap", api + "ENDINTERFACE.\n")
emit(reader + ".clas.abap", notice + f"""CLASS {reader} DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES {iface}.
{state}ENDCLASS.

CLASS {reader} IMPLEMENTATION.
{methods}ENDCLASS.
""")
