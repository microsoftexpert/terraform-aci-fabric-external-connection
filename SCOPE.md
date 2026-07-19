# SCOPE.md — terraform-aci-fabric-external-connection

## Design intent

Manage a Cisco ACI **fabric external connection policy** as one coherent unit, including its optional,
embedded BGP EVPN peering profile, so a fabric's multi-pod / multi-site (GOLF) external-connectivity
identity is authored, versioned, and reviewed atomically. The policy (`aci_fabric_external_connection_policy`,
class `fvFabricExtConnP`, DN `uni/tn-{name}/fabricExtConnP-{fabric_id}`) is the single keystone; the peering
profile (class `fvPeeringP`) is a single nested attribute on that same resource in the live provider schema
(not a separate resource), so it is modeled inline rather than as a `for_each` child. The parent infra tenant
is a fabric-provisioned object consumed by reference, not created here.

## In scope

- `aci_fabric_external_connection_policy.this` — the fabric external connection policy (single keystone),
  including `fabric_id`, `community`, `site_id`, the metadata tail, the `annotations` / `tags` key-value
  lists, and the embedded `peering_profile` nested object (name, `type`, `password`, and its own metadata
  tail / `annotations` / `tags`).

## Out of scope / consumed by DN

- The parent tenant — almost always the built-in, fabric-provisioned `uni/tn-infra` tenant, which is not
  created by `terraform-aci-tenant` (it exists automatically in every ACI fabric). Consumed as an optional
  `parent_dn` input; left `null` it resolves to the provider's own default (`uni/tn-infra`).
- Any multi-pod / multi-site (GOLF) consumer of this policy's DN — owned by the fabric's own multi-site
  orchestration configuration, out of scope for this module.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `parent_dn` | string (DN), optional | none — defaults to the fabric-provisioned `uni/tn-infra` tenant; set explicitly only to target a non-standard tenant DN |
| `fabric_external_connection_policy` | object({...}) | caller (fabric_id + community/site_id + metadata + optional peering_profile) |

## 🔑 Required APIC Roles & Privileges

- Role `infra-admin` (or a custom role with **infra-policy** write privilege), scoped to the security
  domain `all` — the infra tenant is a fabric-wide construct, not delegable to a per-tenant security
  domain.
- No cross-object relation is modeled on this resource, so no additional read privilege on a sibling
  object is required.

## Cisco ACI Prerequisites

- A reachable APIC (`ACI_URL`), version `2.0(1m)` or later, with the provider configured and authenticated
  by the caller (never in this module); in production, `insecure = false` with proper CA trust.
- The infra tenant (`uni/tn-infra`) already exists — it is provisioned automatically by the fabric and
  requires no upstream module.
- `site_id` support requires APIC `3.0(1k)` or later; the `annotation` default of `orchestrator:terraform`
  takes effect from APIC `3.2(1l)` onward. Confirm APIC version compatibility before relying on either.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Fabric external connection policy DN (`uni/tn-{name}/fabricExtConnP-{fabric_id}`) | multi-pod / multi-site (GOLF) configuration, audits |
| `name` | The policy's descriptive name, if set | composition / audit |
| `fabric_id` | The fabric identifier (the ACI naming key baked into the DN) | composition / audit |
| `site_id` | The configured site identifier | composition / audit |

## Provider gotchas

- `fabric_id` is the ACI naming key for this object's DN (`fabricExtConnP-{fabric_id}`) — it is immutable;
  changing it forces replacement of the policy (and, server-side, its embedded peering profile).
- `name` is a separate, optional, descriptive attribute and is **not** part of the DN — do not confuse it
  with `fabric_id`.
- The parent is wired through `parent_dn`; this resource does not expose a deprecated `tenant_dn` alias in
  the current provider line, so there is no legacy attribute to avoid.
- `peering_profile` is a nesting-single typed attribute (assigned with `=`, not a block or `for_each`) — the
  live schema allows at most one peering profile per policy.
- `peering_profile.password` is sensitive; this module keeps it inside the `peering_profile` object (there
  is only one profile, so no `for_each`-key collision to avoid) and wraps it with `sensitive()` at the point
  of use in `main.tf`, rather than marking the whole variable sensitive, so the rest of the shape stays
  reviewable in plan output.
- `annotation`'s `orchestrator:terraform` default and `site_id` are both version-gated (see Prerequisites);
  targeting an older APIC may require omitting `site_id` or tolerating a blank `annotation` default.

## Design decisions

- Per this module suite's single-keystone convention, the embedded peering profile is modeled as a nested
  optional object directly on `aci_fabric_external_connection_policy.this` rather than as a separate child
  resource, matching the live schema's nesting-single shape.
- Per this suite's scope convention, `parent_dn` is optional (default `null`) rather than a required
  variable, because this resource's real-world parent is almost always the fabric-provisioned
  `uni/tn-infra` tenant rather than a tenant created by this suite's own tenant module.
- Per this suite's secure-by-default convention, the minimal call (`fabric_id` only) creates no peering
  profile and sets no route-target community — nothing permissive is created by default.
- Per this suite's secrets convention, `peering_profile.password` is never emitted as an output and is
  wrapped with `sensitive()` before being passed to the resource.
