locals {
  ingress_rules = flatten([
    for nsg_name, nsg in var.nsgs : [
      for idx, rule in nsg.ingress_rules : merge(rule, {
        key      = "${nsg_name}-ingress-${idx}"
        nsg_name = nsg_name
      })
    ]
  ])

  egress_rules = flatten([
    for nsg_name, nsg in var.nsgs : [
      for idx, rule in nsg.egress_rules : merge(rule, {
        key      = "${nsg_name}-egress-${idx}"
        nsg_name = nsg_name
      })
    ]
  ])
}

resource "oci_core_network_security_group" "this" {
  for_each = var.nsgs

  compartment_id = coalesce(each.value.compartment_id, var.compartment_id)
  vcn_id         = var.vcn_id
  display_name   = each.key
  defined_tags   = each.value.defined_tags != null ? each.value.defined_tags : var.defined_tags
  freeform_tags  = each.value.freeform_tags != null ? each.value.freeform_tags : var.freeform_tags
}

resource "oci_core_network_security_group_security_rule" "ingress" {
  for_each = { for r in local.ingress_rules : r.key => r }

  network_security_group_id = oci_core_network_security_group.this[each.value.nsg_name].id
  direction                 = "INGRESS"
  protocol                  = each.value.protocol
  description               = each.value.description
  stateless                 = each.value.stateless
  source                    = each.value.src
  source_type               = each.value.src_type

  dynamic "tcp_options" {
    for_each = each.value.protocol == "6" && (each.value.src_port != null || each.value.dst_port != null) ? [1] : []
    content {
      dynamic "source_port_range" {
        for_each = each.value.src_port != null ? [each.value.src_port] : []
        content {
          min = source_port_range.value.min
          max = source_port_range.value.max
        }
      }
      dynamic "destination_port_range" {
        for_each = each.value.dst_port != null ? [each.value.dst_port] : []
        content {
          min = destination_port_range.value.min
          max = destination_port_range.value.max
        }
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.protocol == "17" && (each.value.src_port != null || each.value.dst_port != null) ? [1] : []
    content {
      dynamic "source_port_range" {
        for_each = each.value.src_port != null ? [each.value.src_port] : []
        content {
          min = source_port_range.value.min
          max = source_port_range.value.max
        }
      }
      dynamic "destination_port_range" {
        for_each = each.value.dst_port != null ? [each.value.dst_port] : []
        content {
          min = destination_port_range.value.min
          max = destination_port_range.value.max
        }
      }
    }
  }

  dynamic "icmp_options" {
    for_each = each.value.protocol == "1" && each.value.icmp_type != null ? [1] : []
    content {
      type = each.value.icmp_type
      code = each.value.icmp_code
    }
  }
}

resource "oci_core_network_security_group_security_rule" "egress" {
  for_each = { for r in local.egress_rules : r.key => r }

  network_security_group_id = oci_core_network_security_group.this[each.value.nsg_name].id
  direction                 = "EGRESS"
  protocol                  = each.value.protocol
  description               = each.value.description
  stateless                 = each.value.stateless
  destination               = each.value.dst
  destination_type          = each.value.dst_type

  dynamic "tcp_options" {
    for_each = each.value.protocol == "6" && (each.value.src_port != null || each.value.dst_port != null) ? [1] : []
    content {
      dynamic "source_port_range" {
        for_each = each.value.src_port != null ? [each.value.src_port] : []
        content {
          min = source_port_range.value.min
          max = source_port_range.value.max
        }
      }
      dynamic "destination_port_range" {
        for_each = each.value.dst_port != null ? [each.value.dst_port] : []
        content {
          min = destination_port_range.value.min
          max = destination_port_range.value.max
        }
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.protocol == "17" && (each.value.src_port != null || each.value.dst_port != null) ? [1] : []
    content {
      dynamic "source_port_range" {
        for_each = each.value.src_port != null ? [each.value.src_port] : []
        content {
          min = source_port_range.value.min
          max = source_port_range.value.max
        }
      }
      dynamic "destination_port_range" {
        for_each = each.value.dst_port != null ? [each.value.dst_port] : []
        content {
          min = destination_port_range.value.min
          max = destination_port_range.value.max
        }
      }
    }
  }

  dynamic "icmp_options" {
    for_each = each.value.protocol == "1" && each.value.icmp_type != null ? [1] : []
    content {
      type = each.value.icmp_type
      code = each.value.icmp_code
    }
  }
}
