resource "openstack_compute_instance_v2" "master" {
  name        = "vm-master"
  image_name  = "Ubuntu-server24"
  flavor_name = "medium"
  key_pair    = "ssh-runner"


# ✅ dépendance réelle
  scheduler_hints {
    group = openstack_compute_instance_v2.master.id
  }

  depends_on = [
    time_sleep.wait_1_minute
  ]


  network {
    name = "Public"
  }

  block_device {
    uuid                  = "911b951f-04c3-41ba-8b7c-f49c9ad3c08e"
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 20
    boot_index            = 0
    delete_on_termination = true
  }
}

resource "time_sleep" "wait_1_minute" {
  depends_on = [openstack_compute_instance_v2.master]

  create_duration = "60s"
}


resource "openstack_compute_instance_v2" "worker" {
  name        = "vm-worker-1"
  image_name  = "Ubuntu-server24"
  flavor_name = "medium"
  key_pair    = "ssh-runner"

  network {
    name = "Public"
  }

  block_device {
    uuid                  = "911b951f-04c3-41ba-8b7c-f49c9ad3c08e"
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 20
    boot_index            = 0
    delete_on_termination = true
  }
}
