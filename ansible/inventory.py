#!/usr/bin/env python3
import json

with open("tf_output.json") as f:
    tf = json.load(f)

master = tf["master_ip"]["value"]
worker = tf["worker_ip"]["value"]

inventory = {
    "all": {
        "children": ["master", "workers"],
        "vars": {
            "ansible_user": "root",
            "ansible_ssh_private_key_file": "~/.ssh/id_rsa",
            "ansible_ssh_common_args": "-o StrictHostKeyChecking=no"
        }
    },
    "master": {
        "hosts": [master]
    },
    "workers": {
        "hosts": [worker]
    }
}

print(json.dumps(inventory))