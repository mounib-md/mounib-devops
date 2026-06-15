#!/usr/bin/env python3

import json

with open("tf_output.json") as f:
    data = json.load(f)

inventory = {
    "master": {
        "hosts": [data["master_ip"]["value"]],
        "vars": {
            "ansible_user": "root"
        }
    },
    "workers": {
        "hosts": data["worker_ips"]["value"],
        "vars": {
            "ansible_user": "root"
        }
    },
    "all": {
        "children": ["master", "workers"]
    },
    "_meta": {
        "hostvars": {}
    }
}

print(json.dumps(inventory))
