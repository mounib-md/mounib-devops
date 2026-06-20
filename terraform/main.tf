resource "openstack_compute_instance_v2" "vm" {
  count       = 2
  name        = "k8s-vm-${count.index}"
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

  ##########################################
  # ✅ CLOUD-INIT FIX SSH
  ##########################################
  user_data = <<-EOF
              #cloud-config

              disable_root: false

              ssh_authorized_keys:
                - ${file("/home/gitlab-runner/.ssh/id_rsa.pub")}

              runcmd:
                - apt-get update
                - apt-get install -y openssh-server
                - sed -i 's/^#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config || true
                - sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
                - systemctl enable ssh
                - systemctl restart ssh
              EOF

  ##########################################
  # ✅ TEST SSH
  ##########################################
  provisioner "remote-exec" {
    inline = [
      "echo 'SSH OK'",
      "hostname"
    ]

    connection {
      type        = "ssh"
      user        = "root"
      private_key = file("/home/gitlab-runner/.ssh/id_rsa")
      host        = self.access_ip_v4
      timeout     = "10m"
    }
  }
}