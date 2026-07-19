# ── Keystone: the fabric external connection policy ────────────────────────────
# The fabric external connection policy (fvFabricExtConnP) identifies a fabric
# for multi-pod / multi-site (GOLF) external connectivity; its id is the
# Distinguished Name uni/tn-{tenant}/fabricExtConnP-{fabric_id}. fabric_id is the
# ACI naming key baked into the DN — it is immutable, and changing it forces
# replacement. The parent is wired through parent_dn (the current attribute);
# left null it resolves to the provider's own default of uni/tn-infra, the
# built-in, fabric-provisioned infra tenant.
resource "aci_fabric_external_connection_policy" "this" {
  parent_dn = var.parent_dn
  fabric_id = var.fabric_external_connection_policy.fabric_id
  name      = var.fabric_external_connection_policy.name

  community = var.fabric_external_connection_policy.community
  site_id   = var.fabric_external_connection_policy.site_id

  # Metadata tail.
  annotation  = var.fabric_external_connection_policy.annotation
  name_alias  = var.fabric_external_connection_policy.name_alias
  description = var.fabric_external_connection_policy.description
  owner_key   = var.fabric_external_connection_policy.owner_key
  owner_tag   = var.fabric_external_connection_policy.owner_tag

  # ACI metadata lists (tagAnnotation / tagTag). Accepted as {key = value} maps for
  # ergonomics and converted to the provider's {key, value} object shape. Left
  # unmanaged (null) when empty so the module never fights provider-computed state.
  annotations = length(var.fabric_external_connection_policy.annotations) > 0 ? [
    for k, v in var.fabric_external_connection_policy.annotations : { key = k, value = v }
  ] : null
  tags = length(var.fabric_external_connection_policy.tags) > 0 ? [
    for k, v in var.fabric_external_connection_policy.tags : { key = k, value = v }
  ] : null

  # Embedded BGP EVPN peering profile (fvPeeringP). The live schema exposes this
  # as a single nested attribute (at most one per policy), not a for_each
  # collection, so it is modeled inline on the keystone rather than as a
  # separate child resource. password is wrapped with sensitive() at the point
  # of use — rather than marking the whole fabric_external_connection_policy
  # variable sensitive — so the rest of the peering-profile shape stays
  # reviewable in plan output.
  peering_profile = var.fabric_external_connection_policy.peering_profile == null ? null : {
    name        = var.fabric_external_connection_policy.peering_profile.name
    type        = var.fabric_external_connection_policy.peering_profile.type
    password    = sensitive(var.fabric_external_connection_policy.peering_profile.password)
    annotation  = var.fabric_external_connection_policy.peering_profile.annotation
    name_alias  = var.fabric_external_connection_policy.peering_profile.name_alias
    description = var.fabric_external_connection_policy.peering_profile.description
    owner_key   = var.fabric_external_connection_policy.peering_profile.owner_key
    owner_tag   = var.fabric_external_connection_policy.peering_profile.owner_tag
    annotations = length(var.fabric_external_connection_policy.peering_profile.annotations) > 0 ? [
      for k, v in var.fabric_external_connection_policy.peering_profile.annotations : { key = k, value = v }
    ] : null
    tags = length(var.fabric_external_connection_policy.peering_profile.tags) > 0 ? [
      for k, v in var.fabric_external_connection_policy.peering_profile.tags : { key = k, value = v }
    ] : null
  }
}
