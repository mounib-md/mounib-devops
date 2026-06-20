output "master_ip" {
  value = openstack_compute_instance_v2.master.access_ip_v4
}

output "worker_ip" {
  value = openstack_compute_instance_v2.worker.access_ip_v4
}
