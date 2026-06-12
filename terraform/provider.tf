terraform {
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"  # ou latest compatible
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

