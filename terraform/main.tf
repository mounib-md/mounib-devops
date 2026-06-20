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
  # ✅ CLOUD-INIT (CRITIQUE)
  ##########################################
  user_data = <<-EOF
              #cloud-config

              users:
                - name: root
                  ssh-authorized-keys:
                    - ${file("~/.ssh/id_rsa.pub")}

              disable_root: false
              ssh_pwauth: false

              bootcmd:
                - systemctl daemon-reexec

              runcmd:
                # ✅ installer SSH si absent
                - apt-get update
                - apt-get install -y openssh-server

                # ✅ corriger config SSH
                - sed -i 's/^#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config || true
                - sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
                - sed -i 's/^PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

                # ✅ relancer SSH
                - systemctl enable ssh
                - systemctl restart ssh

                # ✅ boucle jusqu'à SSH OK
                - |
                  for i in $(seq 1 30); do
                    nc -z localhost 22 && exit 0
                    echo "waiting ssh..."
                    sleep 5
                  done

              EOF

  ##########################################
  # ✅ TEST SSH (ATTENTE)
  ##########################################
  provisioner "remote-exec" {
    inline = [
      "echo '✅ SSH READY'",
      "hostname"
    ]

    connection {
      type        = "ssh"
      user        = "root"
      private_key = file("~/.ssh/id_rsa")
      host        = self.access_ip_v4
      timeout     = "10m"
    }
  }
}