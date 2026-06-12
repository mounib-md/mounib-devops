output "master_ip" {
  value = openstack_compute_instance_v2.master.network[0].fixed_ip_v4
}

output "worker_ips" {
  value = openstack_compute_instance_v2.worker[*].network[0].fixed_ip_v4
}
