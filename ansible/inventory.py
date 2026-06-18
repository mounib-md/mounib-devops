#!/usr/bin/env python3
import json

with open('tf_output.json') as f:
    data = json.load(f)

master_ip = data['master_ip']['value']
worker_ips = data['worker_ips']['value']

inventory = {
    "master": {
        "hosts": [master_ip]
    },
    "workers": {
        "hosts": worker_ips
    },
    "_meta": {
        "hostvars": {}
    }
}

# ajouter variables
for ip in [master_ip] + worker_ips:
    inventory["_meta"]["hostvars"][ip] = {
        "ansible_user": "root",
        "ansible_python_interpreter": "/usr/bin/python3"
    }

print(json.dumps(inventory))
