# ✅ VM MASTER (AUCUNE dépendance ici)
resource "openstack_compute_instance_v2" "master" {
  provider = openstack.wardia-dc1
  name        = "vm-master"
  image_name  = "Ubuntu-server24"
  flavor_name = "medium"
  key_pair    = "ssh-runner"

  network {
    name = "Public"
  }

  block_device {
    uuid                  = "4239a57d-c794-4985-95df-b1c35c2e5621"
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 20
    boot_index            = 0
    delete_on_termination = true
  }
}

# ✅ ⏱ Pause 1 minute (après master)
resource "time_sleep" "wait_1_minute" {
  depends_on = [openstack_compute_instance_v2.master]

  create_duration = "60s"
}

# ✅ VM WORKER (après la pause)
resource "openstack_compute_instance_v2" "worker" {
  depends_on = [time_sleep.wait_1_minute]
  provider = openstack.CUN-dc2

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