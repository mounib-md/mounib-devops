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
  auth_url    = "https://vhi-site2.topnet.tn:5000/v3"
  user_name   = "user-devops"
  password    = "chahvuisahtheiX6"
  tenant_name = "devops"
  domain_name = "pfe-cloud"
}
