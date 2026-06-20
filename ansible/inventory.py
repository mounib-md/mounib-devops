#!/usr/bin/env python3
import json

with open("tf_output.json") as f:
    tf = json.load(f)

master = tf["master_ip"]["value"]
worker = tf["worker_ip"]["value"]

inventory = {
    "master": {"hosts": [master]},
    "workers": {"hosts": [worker]},
    "all": {"children": ["master", "workers"]}
}

print(json.dumps(inventory))
