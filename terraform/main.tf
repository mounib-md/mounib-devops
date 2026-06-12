resource "openstack_compute_instance_v2" "vm1" {
  name            = "vm-terraform"
  image_name      = "Ubuntu-server24"
  flavor_name     = "medium"

  network {
    name = "Public"
  }

  key_pair = "ssh-bilel"

block_device {
    uuid                  = "911b951f-04c3-41ba-8b7c-f49c9ad3c08e"
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 20
    boot_index            = 0
    delete_on_termination = true
  }
}

