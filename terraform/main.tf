terraform {
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
  }
}

variable "worker_count" {
  default = 2
}

resource "openstack_compute_instance_v2" "master" {
  name        = "vm-master"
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

resource "openstack_compute_instance_v2" "worker" {
  count       = var.worker_count

  name        = "vm-worker-${count.index + 1}"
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