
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
  alias       = "wardia-dc1"
  auth_url    = "https://vhi-site2.topnet.tn:5000/v3"

user_name = "admin"

password    = "Topnet2025."
tenant_name = "admin"
domain_name = "Default"

}

provider "openstack" {
  alias       = "CUN-dc2"
  auth_url    = "https://vhi-secure.topnet.tn:5000/v3"

user_name = "admin"

password    = "Topnet2025."
tenant_name = "admin"
domain_name = "Default"

}
