# OCI Network Security Groups (NSG) Terraform Module

This Terraform module creates Oracle Cloud Infrastructure (OCI) Network Security Groups with customizable ingress and egress rules.

## Features

- Create multiple Network Security Groups
- Configure ingress and egress security rules
- Support for TCP, UDP, and ICMP protocols
- Flexible port configurations
- Custom tags support
- Compartment-level resource organization

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.4 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | ~> 8.7 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_oci"></a> [oci](#provider\_oci) | ~> 8.7 |

## Resources

| Name | Type |
|------|------|
| [oci_core_network_security_group.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group) | resource |
| [oci_core_network_security_group_security_rule.egress](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |
| [oci_core_network_security_group_security_rule.ingress](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/core_network_security_group_security_rule) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | The compartment OCID where NSGs will be created. | `string` | n/a | yes |
| <a name="input_defined_tags"></a> [defined\_tags](#input\_defined\_tags) | Default defined tags applied to all NSGs. | `map(string)` | `{}` | no |
| <a name="input_freeform_tags"></a> [freeform\_tags](#input\_freeform\_tags) | Default freeform tags applied to all NSGs. | `map(string)` | `{}` | no |
| <a name="input_nsgs"></a> [nsgs](#input\_nsgs) | Map of NSGs to create with their security rules. | <pre>map(object({<br/>    compartment_id = optional(string)<br/>    defined_tags   = optional(map(string))<br/>    freeform_tags  = optional(map(string))<br/>    ingress_rules = list(object({<br/>      description = string<br/>      stateless   = bool<br/>      protocol    = string<br/>      src         = string<br/>      src_type    = string<br/>      src_port    = optional(object({ min = number, max = number }))<br/>      dst_port    = optional(object({ min = number, max = number }))<br/>      icmp_type   = optional(number)<br/>      icmp_code   = optional(number)<br/>    }))<br/>    egress_rules = list(object({<br/>      description = string<br/>      stateless   = bool<br/>      protocol    = string<br/>      dst         = string<br/>      dst_type    = string<br/>      src_port    = optional(object({ min = number, max = number }))<br/>      dst_port    = optional(object({ min = number, max = number }))<br/>      icmp_type   = optional(number)<br/>      icmp_code   = optional(number)<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_vcn_id"></a> [vcn\_id](#input\_vcn\_id) | The VCN OCID where NSGs will be created. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_nsgs"></a> [nsgs](#output\_nsgs) | The Network Security Groups created, keyed by display_name. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Usage

### Basic Example

```hcl
module "nsg" {
  source = "path/to/oci-nsg"

  compartment_id = "ocid1.compartment.oc1..example"
  vcn_id         = "ocid1.vcn.oc1.region.example"

  nsgs = {
    "web-servers" = {
      ingress_rules = [
        {
          description = "HTTP traffic"
          stateless   = false
          protocol    = "6"  # TCP
          src         = "0.0.0.0/0"
          src_type    = "CIDR_BLOCK"
          dst_port    = { min = 80, max = 80 }
        },
        {
          description = "HTTPS traffic"
          stateless   = false
          protocol    = "6"  # TCP
          src         = "0.0.0.0/0"
          src_type    = "CIDR_BLOCK"
          dst_port    = { min = 443, max = 443 }
        }
      ]
      egress_rules = [
        {
          description = "All outbound traffic"
          stateless   = false
          protocol    = "all"
          dst         = "0.0.0.0/0"
          dst_type    = "CIDR_BLOCK"
        }
      ]
    }
    "database-servers" = {
      ingress_rules = [
        {
          description = "MySQL traffic from web servers"
          stateless   = false
          protocol    = "6"  # TCP
          src         = "web-servers"
          src_type    = "NETWORK_SECURITY_GROUP"
          dst_port    = { min = 3306, max = 3306 }
        }
      ]
      egress_rules = []
    }
  }

  defined_tags = {
    "Environment" = "Production"
    "Project"     = "WebApp"
  }

  freeform_tags = {
    "CreatedBy" = "Terraform"
  }
}
```

### Protocol Values

- `"6"` - TCP
- `"17"` - UDP
- `"1"` - ICMP
- `"all"` - All protocols

### Source/Destination Types

- `"CIDR_BLOCK"` - IP CIDR block
- `"NETWORK_SECURITY_GROUP"` - Reference to another NSG
- `"SERVICE"` - OCI service (e.g., "OCI-PHX-ObjectStorage")
