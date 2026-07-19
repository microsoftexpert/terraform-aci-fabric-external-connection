variable "parent_dn" {
  type    = string
  default = null

  description = <<-EOT
    Distinguished Name (DN) of the parent object this fabric external connection
    policy is created under. Wired to the resource's current parent_dn attribute
    (the provider does not expose a deprecated tenant_dn alias for this resource).

    Fabric External Connection Policies are infra-tenant, multi-pod / multi-site
    (GOLF) constructs that almost always live under the built-in infra tenant,
    uni/tn-infra — a special tenant that the fabric provisions automatically and
    that is not created by terraform-aci-tenant. The provider itself defaults
    parent_dn to uni/tn-infra, so this variable is left optional: leave it null
    (the default) to accept the provider's own default, or set it explicitly only
    to target a non-standard tenant DN.
  EOT

  validation {
    condition     = var.parent_dn == null || can(regex("^uni/tn-", var.parent_dn))
    error_message = "parent_dn, if set, must be a tenant DN of the form uni/tn-{name}."
  }
}

variable "fabric_external_connection_policy" {
  description = <<-EOT
    The fabric external connection policy to manage (resource
    aci_fabric_external_connection_policy, class fvFabricExtConnP, DN
    uni/tn-{name}/fabricExtConnP-{fabric_id}).

    This policy identifies a fabric for multi-pod / multi-site (GOLF) external
    connectivity and, optionally, embeds a single BGP EVPN peering profile
    (fvPeeringP) describing how automatic peering sessions are established. The
    minimal call (only fabric_id) produces the safe object: the Terraform
    orchestrator annotation is preserved, no peering profile is created, and no
    route-target community is set.

    object({
      fabric_id   = string                                     # REQUIRED. Unique fabric identifier; this is the ACI naming key for the DN (fabricExtConnP-{fabric_id}) — immutable, a change forces replacement.
      name        = optional(string, null)                     # Descriptive name of the policy object. NOT part of the DN (fabric_id is the naming key).
      community   = optional(string, null)                     # Global route target for route leaking / redistribution across pods or sites.
      site_id     = optional(string, "0")                      # Site identifier for this fabric external connection policy.
      annotation  = optional(string, "orchestrator:terraform")  # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias  = optional(string, null)                     # Display alias shown in the APIC GUI.
      description = optional(string, null)                     # Free-form description.
      owner_key   = optional(string, null)                     # Client key for entity correlation.
      owner_tag   = optional(string, null)                     # Client tag (e.g. who/what created the object).
      annotations = optional(map(string), {})                  # ACI tagAnnotation {key,value} pairs, given as a {key = value} map. Empty manages none.
      tags        = optional(map(string), {})                  # ACI tagTag {key,value} pairs, given as a {key = value} map. Empty manages none.

      peering_profile = optional(object({                      # Embedded BGP EVPN peering profile (fvPeeringP). null (the default) creates none — exactly one may exist per policy.
        name        = optional(string, null)                    # Descriptive name of the peering profile.
        type        = optional(string, "automatic_with_full_mesh") # automatic_with_full_mesh | automatic_with_rr.
        password    = optional(string, null)                     # Password for automatic BGP peering sessions. Sensitive — wrapped with sensitive() in main.tf.
        annotation  = optional(string, "orchestrator:terraform")
        name_alias  = optional(string, null)
        description = optional(string, null)
        owner_key   = optional(string, null)
        owner_tag   = optional(string, null)
        annotations = optional(map(string), {})
        tags        = optional(map(string), {})
      }), null)
    })
  EOT

  type = object({
    fabric_id   = string
    name        = optional(string, null)
    community   = optional(string, null)
    site_id     = optional(string, "0")
    annotation  = optional(string, "orchestrator:terraform")
    name_alias  = optional(string, null)
    description = optional(string, null)
    owner_key   = optional(string, null)
    owner_tag   = optional(string, null)
    annotations = optional(map(string), {})
    tags        = optional(map(string), {})

    peering_profile = optional(object({
      name        = optional(string, null)
      type        = optional(string, "automatic_with_full_mesh")
      password    = optional(string, null)
      annotation  = optional(string, "orchestrator:terraform")
      name_alias  = optional(string, null)
      description = optional(string, null)
      owner_key   = optional(string, null)
      owner_tag   = optional(string, null)
      annotations = optional(map(string), {})
      tags        = optional(map(string), {})
    }), null)
  })

  validation {
    condition     = length(var.fabric_external_connection_policy.fabric_id) >= 1 && length(var.fabric_external_connection_policy.fabric_id) <= 64
    error_message = "fabric_external_connection_policy.fabric_id must be 1-64 characters (it is the ACI naming key for this object's DN)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.fabric_external_connection_policy.fabric_id))
    error_message = "fabric_external_connection_policy.fabric_id may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = var.fabric_external_connection_policy.name == null || can(regex("^[a-zA-Z0-9_.:-]{1,64}$", var.fabric_external_connection_policy.name))
    error_message = "fabric_external_connection_policy.name, if set, must be 1-64 characters using only letters, digits, and the characters _ . : - (ACI naming rules)."
  }

  validation {
    condition     = var.fabric_external_connection_policy.peering_profile == null || contains(["automatic_with_full_mesh", "automatic_with_rr"], var.fabric_external_connection_policy.peering_profile.type)
    error_message = "fabric_external_connection_policy.peering_profile.type must be one of: automatic_with_full_mesh, automatic_with_rr."
  }
}
