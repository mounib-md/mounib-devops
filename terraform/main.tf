resource "openstack_compute_instance_v2" "master" {
  name        = "vm-master"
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

  # ✅ FIX SSH + cloud-init
  user_data = <<-EOF
              #cloud-config
              package_update: true

              packages:
                - openssh-server

              runcmd:
                - systemctl enable ssh
                - systemctl restart ssh
              EOF

  # ✅ attendre SSH AVANT de finir Terraform
  provisioner "remote-exec" {
    inline = ["echo 'SSH READY MASTER'"]

    connection {
      type        = "ssh"
      user        = "ubuntu"
      private_key = file("~/.ssh/id_rsa")
      host        = self.access_ip_v4
      timeout     = "5m"
    }
  }
}

resource "openstack_compute_instance_v2" "worker" {
  count       = 1
  name        = "vm-worker-${count.index}"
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

  user_data = <<-EOF
              #cloud-config
              package_update: true

              packages:
                - openssh-server

              runcmd:
                - systemctl enable ssh
                - systemctl restart ssh
              EOF

  provisioner "remote-exec" {
    inline = ["echo 'SSH READY WORKER'"]

    connection {
      type        = "ssh"
      user        = "ubuntu"
      private_key = file("~/.ssh/id_rsa")
      host        = self.access_ip_v4
      timeout     = "5m"
    }
  }
}