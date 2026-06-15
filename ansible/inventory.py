#!/usr/bin/env python3
import json

with open("tf_output.json") as f:
    data = json.load(f)

inventory = {
    "master": {
        "hosts": [data["master_ip"]["value"]]
    },
    "workers": {
        "hosts": data["worker_ips"]["value"]
    },
    "all": {
        "children": ["master", "workers"]
    },
    "_meta": {
        "hostvars": {}
    }
}

print(json.dumps(inventory))
