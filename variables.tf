variable "compartment_id" {
  type        = string
  description = "The compartment OCID where NSGs will be created."
}

variable "vcn_id" {
  type        = string
  description = "The VCN OCID where NSGs will be created."
}

variable "defined_tags" {
  type        = map(string)
  description = "Default defined tags applied to all NSGs."
  default     = {}
}

variable "freeform_tags" {
  type        = map(string)
  description = "Default freeform tags applied to all NSGs."
  default     = {}
}

variable "nsgs" {
  type = map(object({
    compartment_id = optional(string)
    defined_tags   = optional(map(string))
    freeform_tags  = optional(map(string))
    ingress_rules = list(object({
      description = string
      stateless   = bool
      protocol    = string
      src         = string
      src_type    = string
      src_port    = optional(object({ min = number, max = number }))
      dst_port    = optional(object({ min = number, max = number }))
      icmp_type   = optional(number)
      icmp_code   = optional(number)
    }))
    egress_rules = list(object({
      description = string
      stateless   = bool
      protocol    = string
      dst         = string
      dst_type    = string
      src_port    = optional(object({ min = number, max = number }))
      dst_port    = optional(object({ min = number, max = number }))
      icmp_type   = optional(number)
      icmp_code   = optional(number)
    }))
  }))
  description = "Map of NSGs to create with their security rules."
  default     = {}
}
