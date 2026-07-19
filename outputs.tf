output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the fabric external connection policy —
    uni/tn-{tenant}/fabricExtConnP-{fabric_id}. This is the primary cross-module
    reference for any construct that needs to point at this policy.
  EOT
  value       = aci_fabric_external_connection_policy.this.id
}

output "name" {
  description = "The fabric external connection policy's descriptive name (fvFabricExtConnP.name), if set."
  value       = aci_fabric_external_connection_policy.this.name
}

output "fabric_id" {
  description = "The fabric identifier (fvFabricExtConnP naming key) — the value baked into this object's DN."
  value       = aci_fabric_external_connection_policy.this.fabric_id
}

output "site_id" {
  description = "The site identifier configured on this fabric external connection policy."
  value       = aci_fabric_external_connection_policy.this.site_id
}
