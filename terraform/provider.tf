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

  backend "http" {
    address        = "https://devops-gitlab.topnet.tn/api/v4/projects/7/terraform/state/mounib-state"
    lock_address   = "https://devops-gitlab.topnet.tn/api/v4/projects/7/terraform/state/mounib-state/lock"
    unlock_address = "https://devops-gitlab.topnet.tn/api/v4/projects/7/terraform/state/mounib-state/lock"
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

provider "openstack" {
  auth_url    = "https://vhi-site2.topnet.tn:5000/v3"
  user_name   = "user-devops"
  password    = "chahvuisahtheiX6"
  tenant_name = "devops"
  domain_name = "pfe-cloud"
}
