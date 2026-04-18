output "nsgs" {
  description = "The Network Security Groups created, keyed by display_name."
  value       = oci_core_network_security_group.this
}
