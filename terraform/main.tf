############################################
# VARIABLES
############################################
variable "public_key_path" {
  default = "/home/gitlab-runner/.ssh/id_rsa.pub"
}

variable "private_key_path" {
  default = "/home/gitlab-runner/.ssh/id_rsa"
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
  # ✅ FIX SSH (CRITIQUE)
  ##########################################
  user_data = <<-EOF
              #cloud-config

              disable_root: false

              ssh_authorized_keys:
                - ${file(var.public_key_path)}

              runcmd:
                - echo "Fix SSH start"

                # ✅ générer host keys (BUG FIX PRINCIPAL)
                - ssh-keygen -A

                # ✅ permissions
                - chmod 600 /etc/ssh/ssh_host_*

                # ✅ activer root login
                - sed -i 's/^#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config || true
                - sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config

                # ✅ restart ssh
                - systemctl daemon-reexec
                - systemctl enable ssh
                - systemctl restart ssh

                # ✅ debug
                - systemctl status ssh || true
              EOF

  ##########################################
  # ✅ ATTENTE SSH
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