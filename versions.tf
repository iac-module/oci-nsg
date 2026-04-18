terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 8.10"
    }
  }
  required_version = "~> 1.14"
}
