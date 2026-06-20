
terraform {
  required_providers {
    openstack = {
      source = "terraform-provider-openstack/openstack"
    }

    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }
}




provider "openstack" {
  auth_url    = "https://vhi-secure.topnet.tn:5000/v3"

user_name = "admin"

password    = "Topnet2025."
tenant_name = "admin"
domain_name = "Default"

}

