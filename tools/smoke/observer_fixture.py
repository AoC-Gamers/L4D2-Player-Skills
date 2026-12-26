"""Small synthetic inputs for offline observer tests, never for live capture."""
import json
from pathlib import Path
import tempfile


def make_catalog(test_class, hook_names):
    temp = tempfile.TemporaryDirectory()
    test_class.addClassCleanup(temp.cleanup)
    path = Path(temp.name) / "events.json"
    fields = {
        "player_ledge_grab": ["userid", "causer"],
        "charger_pummel_end": ["userid", "victim", "rescuer"],
        "player_death": ["userid", "attacker", "entityid"],
        "player_hurt": ["userid", "attackerentid"],
        "player_hurt_concise": ["entityid"],
    }
    events = []
    for index, name in enumerate(sorted((set(hook_names) | fields.keys()) - {"player_spawn"})):
        # Entity fields deliberately mention user IDs to exercise the exclusion.
        arguments = [{"type": key, "name": "short", "description": "user ID"}
                     for key in fields.get(name, [])]
        events.append({"id": index, "name": name, "arguments": arguments})
    events.append({"id": len(events), "name": "typed_fixture", "arguments": [
        {"type": "field_" + kind, "name": kind}
        for kind in ("bool", "float", "byte", "long", "string")
    ]})
    path.write_text(json.dumps({"events": events, "count": len(events)}))
    return path
