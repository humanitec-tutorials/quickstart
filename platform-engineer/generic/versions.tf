terraform {

  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = ">= 0.13.0, < 1.0.0"
    }
    humanitec = {
      source  = "humanitec/humanitec"
      version = ">= 1.9.0, < 2.0.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 3.0.0, < 4.0.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 3.0.0, < 4.0.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0, < 5.0.0"
    }
  }

  # No backend block, using a local backend
}
