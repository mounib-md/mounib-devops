############################################
# VARIABLES
############################################
variable "public_key_path" {
  default = "/home/gitlab-runner/.ssh/id_ed25519.pub"
}

variable "private_key_path" {
  default = "/home/gitlab-runner/.ssh/id_ed25519"
}

############################################
# MASTER
############################################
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

  ##########################################
  # ✅ FIX SSH
  ##########################################
  user_data = <<-EOF
              #cloud-config

              disable_root: false

              ssh_authorized_keys:
                - ${file(var.public_key_path)}

              runcmd:
                - echo "Fix SSH start"

                # ✅ Fix principal: host keys
                - ssh-keygen -A
                - chmod 600 /etc/ssh/ssh_host_*

                # ✅ root login
                - sed -i 's/^#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config || true
                - sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config

                # ✅ restart ssh
                - systemctl daemon-reexec
                - systemctl enable ssh
                - systemctl restart ssh

                - systemctl status ssh || true
              EOF

  ##########################################
  # ✅ TEST SSH
  ##########################################
  provisioner "remote-exec" {
    inline = [
      "echo 'MASTER SSH READY'",
      "hostname"
    ]

    connection {
      type        = "ssh"
      user        = "root"
      private_key = file(var.private_key_path)
      host        = self.access_ip_v4
      timeout     = "10m"

      # ✅ IMPORTANT (fix known_hosts)
      insecure    = true
    }
  }
}

############################################
# WORKER(S)
############################################
resource "openstack_compute_instance_v2" "worker" {
  count       = 1
  name        = "vm-worker-${count.index}"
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

  ##########################################
  # ✅ FIX SSH
  ##########################################
  user_data = <<-EOF
              #cloud-config

              disable_root: false

              ssh_authorized_keys:
                - ${file(var.public_key_path)}

              runcmd:
                - echo "Fix SSH start"

                - ssh-keygen -A
                - chmod 600 /etc/ssh/ssh_host_*

                - sed -i 's/^#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config || true
                - sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config

                - systemctl daemon-reexec
                - systemctl enable ssh
                - systemctl restart ssh

                - systemctl status ssh || true
              EOF

  ##########################################
  # ✅ TEST SSH
  ##########################################
  provisioner "remote-exec" {
    inline = [
      "echo 'WORKER SSH READY'",
      "hostname"
    ]

    connection {
      type        = "ssh"
      user        = "root"
      private_key = file(var.private_key_path)
      host        = self.access_ip_v4
      timeout     = "10m"

      # ✅ IMPORTANT
      insecure    = true
    }
  }
}

############################################
# OUTPUTS
############################################
output "master_ip" {
  value = openstack_compute_instance_v2.master.access_ip_v4
}

output "worker_ips" {
  value = openstack_compute_instance_v2.worker[*].access_ip_v4
}