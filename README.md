# 💙 Cisco ACI **Fabric External Connection Policy** Terraform Module

> Manage a Cisco ACI **fabric external connection policy** — an infra-tenant, multi-pod / multi-site construct (class `fvFabricExtConnP`, DN `uni/tn-{name}/fabricExtConnP-{fabric_id}`) with an optional embedded BGP EVPN peering profile — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI fabric external connection policy and its embedded peering profile as one
coherent, secure-by-default unit:

- 🌐 **The fabric external connection policy** (`aci_fabric_external_connection_policy.this`) — identifies a
  fabric for multi-pod / multi-site (GOLF) external connectivity, addressed by the Distinguished Name
  `uni/tn-{name}/fabricExtConnP-{fabric_id}`.
- 🔢 **`fabric_id`** — the required, immutable naming key baked directly into the object's DN; a change
  forces replacement.
- 🔗 **An embedded BGP EVPN peering profile** (`peering_profile`, class `fvPeeringP`) — a single nested
  object (not a separate resource) describing how automatic BGP peering sessions are established, including
  a `type` enum and a sensitive `password`.
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform`), `name_alias`, and
  `description`, plus `owner_key` / `owner_tag` and the `annotations` / `tags` key-value lists, applied to
  both the policy and its embedded peering profile.
- 🔑 **Scope, not credentials** — the parent is an optional `parent_dn` that defaults to the fabric's
  built-in `uni/tn-infra` tenant; authentication and the APIC URL are the caller's provider concern and are
  never module variables.

> 💡 **Why it matters:** multi-pod and multi-site (GOLF) fabrics rely on a small number of these policies to
> identify each fabric and its BGP EVPN peering posture. Modeling `fabric_id`, `site_id`, and the peering
> profile as one typed, validated unit keeps a change to fabric-wide external connectivity reviewable in a
> single diff, instead of a bag of loosely-related resources.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  infra["uni/tn-infra (built-in infra tenant, fabric-provisioned)"]:::ext
  fec["terraform-aci-fabric-external-connection (this module)"]:::this
  fv["aci_fabric_external_connection_policy - class fvFabricExtConnP - DN uni/tn-{name}/fabricExtConnP-{fabric_id}"]:::keystone
  pp["fvPeeringP (embedded peering_profile, nested attribute)"]:::keystone
  golf["multi-pod / multi-site (GOLF) connectivity (consumer, out of band)"]:::sib

  apic -->|"provider configured by caller"| fec
  infra -->|"parent_dn (optional, defaults to uni/tn-infra)"| fec
  fec -->|"manages"| fv
  fv -->|"embeds"| pp
  fv -->|"id (DN)"| golf

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

Unlike tenant-scoped modules (VRF, bridge domain, contract), this policy's parent is not created by
`terraform-aci-tenant` — its real-world parent is the fabric's built-in `uni/tn-infra` tenant, which every ACI
fabric provisions automatically. The module takes `parent_dn` as an optional input for the rare case of a
non-standard target tenant, and emits `id` (its DN) for any downstream multi-pod / multi-site configuration.

## 🧬 What this module builds

```mermaid
graph TD
  pdn["parent_dn (optional; default resolves to uni/tn-infra)"]:::in
  fid["fabric_external_connection_policy.fabric_id (required, immutable)"]:::in
  core["fabric_external_connection_policy.{name, community, site_id}"]:::in
  meta["annotation / name_alias / description / owner_key / owner_tag"]:::in
  at["annotations / tags (key/value maps)"]:::in
  pp["peering_profile (nested, optional: type, password, metadata)"]:::in
  this["aci_fabric_external_connection_policy.this (keystone, fvFabricExtConnP)"]:::this
  oid["output: id (DN)"]:::out
  onm["output: name"]:::out
  ofid["output: fabric_id"]:::out
  osid["output: site_id"]:::out

  pdn --> this
  fid --> this
  core --> this
  meta --> this
  at --> this
  pp --> this
  this --> oid
  this --> onm
  this --> ofid
  this --> osid

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_fabric_external_connection_policy` | `this` | 1 (keystone) | The fabric external connection policy and its embedded peering profile (`fvFabricExtConnP` + nested `fvPeeringP`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | Optional `parent_dn`, defaulting to the fabric-provisioned `uni/tn-infra` tenant. |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`fabric_id` is the ACI naming key, and it is immutable.** It is baked directly into the DN
  (`fabricExtConnP-{fabric_id}`) — changing it forces replacement of the policy and, server-side, its
  embedded peering profile.
- ⚠️ **`name` is a separate, descriptive attribute — not the naming key.** Unlike most ACI objects, this
  resource's DN segment is driven by `fabric_id`, not `name`. Do not confuse the two.
- ℹ️ **`peering_profile` is a nesting-single typed attribute**, assigned with `=` like other nested typed
  attributes in this provider line — never an HCL `block {}` and never `for_each`, since the schema allows at
  most one peering profile per policy.
- ⚠️ **`peering_profile.password` is sensitive.** This module wraps it with `sensitive()` at the point of
  use in `main.tf` rather than marking the whole `fabric_external_connection_policy` variable sensitive, so
  the rest of the peering-profile shape stays reviewable in `plan` output.
- ℹ️ **No `relation_to_*` on this resource.** `fvFabricExtConnP` carries no typed cross-object relation in
  the current schema — the only compositional input is the embedded `peering_profile`.
- ℹ️ **The provider's own `parent_dn` default is `uni/tn-infra`.** This module leaves `parent_dn` optional
  (`null` by default) precisely so that default takes effect; it does not hardcode `uni/tn-infra` itself.
- ⚠️ **Version-gated fields.** `site_id` requires APIC `3.0(1k)` or later; the `orchestrator:terraform`
  `annotation` default applies from APIC `3.2(1l)` onward. Confirm compatibility against your fabric's APIC
  version before relying on either.
- ℹ️ **`id` is the DN** (`uni/tn-{name}/fabricExtConnP-{fabric_id}`), computed by APIC at create.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / modify a fabric external connection policy:** the `infra-admin` role (or a custom role with
  **infra-policy** write privilege), scoped to the security domain `all` — infra-tenant objects are
  fabric-wide and are not delegable to a per-tenant security domain the way ordinary tenant objects are.
- No additional read privilege is required — this resource models no cross-object `relation_to_*`.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g.
`ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`), version `2.0(1m)` or later, with the provider configured and
  authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the
  provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- The infra tenant (`uni/tn-infra`) already exists — it is provisioned automatically by the fabric; no
  tenant module is required unless you explicitly override `parent_dn`.
- If you set `fabric_external_connection_policy.site_id`, the target APIC must be `3.0(1k)` or later.

## 📁 Module Structure

```
terraform-aci-fabric-external-connection/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # parent_dn + the policy object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_fabric_external_connection_policy.this (keystone) + embedded peering_profile
├── outputs.tf        # id (the DN) first, then name, fabric_id, site_id
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
  }
}

output "fabric_external_connection_dn" {
  value = module.fabric_external_connection.id
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `parent_dn` | `string` (DN), optional | none — defaults to the fabric-provisioned `uni/tn-infra` tenant |
| `fabric_external_connection_policy` | `object({...})` | caller (`fabric_id` + `community`/`site_id` + metadata + optional `peering_profile`) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Fabric external connection policy DN (`uni/tn-{name}/fabricExtConnP-{fabric_id}`) — primary reference | multi-pod / multi-site (GOLF) configuration, audits |
| `name` | The policy's descriptive name, if set | composition / audit |
| `fabric_id` | The fabric identifier (the ACI naming key) | composition / audit |
| `site_id` | The configured site identifier | composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a policy with secure defaults</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
  }
}
```

> 💡 The minimal call creates only the policy, targeting the default `uni/tn-infra` tenant. `annotation` is
> preserved as `orchestrator:terraform`, no peering profile is created, and no route-target community is set.
</details>

<details><summary><strong>2 · Description and GUI alias</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id   = "1"
    name        = "west-fabric"
    name_alias  = "West Region Fabric"
    description = "External connection policy for the west-region fabric (multi-site GOLF)"
  }
}
```

> ℹ️ `name` and `name_alias` are descriptive only — `fabric_id` (not `name`) is the ACI naming key baked
> into the DN.
</details>

<details><summary><strong>3 · A site identifier for multi-site deployments</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "2"
    site_id   = "2"
  }
}
```

> ⚠️ `site_id` requires APIC `3.0(1k)` or later — confirm your fabric's APIC version before relying on it.
</details>

<details><summary><strong>4 · A route-target community for route leaking</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    community = "extended:as2-nn2:100:100"
  }
}
```

> ℹ️ `community` sets a global route target used for route leaking / redistribution across pods or sites.
</details>

<details><summary><strong>5 · An embedded peering profile with default full-mesh peering</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    peering_profile = {
      name = "west-fabric-peering"
      # type defaults to "automatic_with_full_mesh"
    }
  }
}
```

> 💡 `peering_profile.type` defaults to `automatic_with_full_mesh` — every pod/site peers with every other
> pod/site directly.
</details>

<details><summary><strong>6 · A route-reflector peering profile with a password</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    peering_profile = {
      type     = "automatic_with_rr"
      password = var.golf_peering_password
    }
  }
}
```

> 🔒 `peering_profile.password` is sensitive — this module wraps it with `sensitive()` before it reaches the
> resource. Supply it from a secrets manager (e.g. `var.golf_peering_password` sourced out of band), never
> as a literal in version control.
</details>

<details><summary><strong>7 · A custom annotation marker</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id  = "1"
    annotation = "orchestrator:terraform:network-platform"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This
> suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that
> marker.
</details>

<details><summary><strong>8 · User metadata via the annotations (tagAnnotation) list</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    annotations = {
      "environment" = "production"
      "region"      = "west"
    }
  }
}
```

> ℹ️ `annotations` is given as an ergonomic `{ key = value }` map and rendered as the ACI `tagAnnotation`
> `{key, value}` list. Keys are unique by construction.
</details>

<details><summary><strong>9 · Classification tags (tagTag) list</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    tags = {
      "tier" = "gold"
    }
  }
}
```

> ℹ️ `tags` maps to the ACI `tagTag` list — use it for classification/labeling distinct from the free-form
> `annotations`.
</details>

<details><summary><strong>10 · Ownership and correlation keys</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    owner_key = "cmdb-9931"
    owner_tag = "provisioned-by-network-automation"
  }
}
```

> ℹ️ `owner_key` and `owner_tag` let external systems correlate this object with their own records — neither
> carries security posture.
</details>

<details><summary><strong>11 · Overriding parent_dn for a non-standard tenant</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  parent_dn = "uni/tn-shared-infra"

  fabric_external_connection_policy = {
    fabric_id = "1"
  }
}
```

> ⚠️ This is the rare case. Leave `parent_dn` unset unless your fabric deliberately places infra-scoped
> multi-pod / multi-site policies under a tenant other than the built-in `uni/tn-infra`.
</details>

<details><summary><strong>12 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to infra policy management only —
# not a fabric-wide admin — for day-2 changes to an existing policy.
provider "aci" {
  # username    = "svc-infra-admin"     # an infra-admin role, write-scoped to
  #                                      # the "all" security domain
  # private_key = var.apic_private_key   # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"
  fabric_external_connection_policy = { fabric_id = "1" }
}
```

> 🔒 Infra-tenant objects require the `all` security domain — scope the login to `infra-admin` write
> privilege rather than a broader `admin` role. Prefer signature-based (X.509) auth for automation.
</details>

<details><summary><strong>13 · Many fabric external connection policies from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  fabric_connections = {
    "west" = { fabric_id = "1", site_id = "1", name = "west-fabric" }
    "east" = { fabric_id = "2", site_id = "2", name = "east-fabric" }
  }
}

module "fabric_external_connections" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"
  for_each = local.fabric_connections

  fabric_external_connection_policy = each.value
}

output "fabric_external_connection_dns" {
  value = { for k, m in module.fabric_external_connections : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage every fabric's external connection policy in a
> multi-site topology from a single, auditable map.
</details>

<details><summary><strong>14 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "fabric_external_connection" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"
  fabric_external_connection_policy = { fabric_id = "1" }
}

output "fabric_external_connection_dn" { value = module.fabric_external_connection.id }        # uni/tn-infra/fabricExtConnP-1
output "fabric_external_connection_fabric_id" { value = module.fabric_external_connection.fabric_id }
```

</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — multi-site fabric external connectivity</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The west-region fabric's external connection policy, with a full-mesh
#    peering profile and a route-target community for route leaking.
module "fabric_external_connection_west" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "1"
    name      = "west-fabric"
    site_id   = "1"
    community = "extended:as2-nn2:100:100"
    peering_profile = {
      name = "west-fabric-peering"
      type = "automatic_with_full_mesh"
    }
  }
}

# 2) The east-region fabric's external connection policy, peering via route
#    reflector with a sensitive, out-of-band password.
module "fabric_external_connection_east" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-fabric-external-connection.git?ref=v1.0.0"

  fabric_external_connection_policy = {
    fabric_id = "2"
    name      = "east-fabric"
    site_id   = "2"
    community = "extended:as2-nn2:100:100"
    peering_profile = {
      name     = "east-fabric-peering"
      type     = "automatic_with_rr"
      password = var.golf_peering_password
    }
  }
}

output "fabric_external_connection_west_dn" { value = module.fabric_external_connection_west.id }
output "fabric_external_connection_east_dn" { value = module.fabric_external_connection_east.id }
```

> 🏗️ Two fabric external connection policies in; a fully-scoped multi-site GOLF external-connectivity
> identity out. Each fabric's DN (`uni/tn-infra/fabricExtConnP-{fabric_id}`) becomes the reference point for
> the fabric's own multi-pod / multi-site orchestration configuration.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `parent_dn` | `string` | ❌ | `null` | Parent tenant DN; defaults to the provider's own `uni/tn-infra` when unset. |
| `fabric_external_connection_policy` | `object({...})` | ✅ | — | `fabric_id` (required, immutable naming key) plus `community`/`site_id`, the metadata tail, and an optional embedded `peering_profile`. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "parent_dn" {
  type    = string
  default = null
  # validation: if set, must match ^uni/tn- (a tenant DN)
}

variable "fabric_external_connection_policy" {
  type = object({
    fabric_id   = string                                     # REQUIRED, immutable naming key, 1-64 chars
    name        = optional(string, null)                     # descriptive only — not the naming key
    community   = optional(string, null)                     # route-target community
    site_id     = optional(string, "0")                       # requires APIC 3.0(1k)+
    annotation  = optional(string, "orchestrator:terraform")
    name_alias  = optional(string, null)
    description = optional(string, null)
    owner_key   = optional(string, null)
    owner_tag   = optional(string, null)
    annotations = optional(map(string), {})
    tags        = optional(map(string), {})

    peering_profile = optional(object({                      # nesting-single; at most one per policy
      name        = optional(string, null)
      type        = optional(string, "automatic_with_full_mesh") # automatic_with_full_mesh | automatic_with_rr
      password    = optional(string, null)                     # sensitive; wrapped with sensitive() in main.tf
      annotation  = optional(string, "orchestrator:terraform")
      name_alias  = optional(string, null)
      description = optional(string, null)
      owner_key   = optional(string, null)
      owner_tag   = optional(string, null)
      annotations = optional(map(string), {})
      tags        = optional(map(string), {})
    }), null)
  })
  # validation: fabric_id and name (if set) are 1-64 chars matching ^[a-zA-Z0-9_.:-]+$
  # validation: peering_profile.type (if set) is one of: automatic_with_full_mesh, automatic_with_rr
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Fabric external connection policy DN (`uni/tn-{name}/fabricExtConnP-{fabric_id}`) | Primary cross-module reference. |
| `name` | The policy's descriptive name, if set | For composition / audit. |
| `fabric_id` | The fabric identifier (the ACI naming key) | For composition / audit. |
| `site_id` | The configured site identifier | For composition / audit. |

## 🧠 Architecture Notes

- **One keystone, one embedded nested object.** `aci_fabric_external_connection_policy.this` is the single
  resource. Its peering profile is modeled inline as a nested optional object, not a separate child
  resource, because the live schema exposes `peering_profile` as a nesting-single typed attribute (exactly
  zero or one per policy) — a genuine composite `for_each` child would misrepresent that cardinality.
- **`fabric_id` drives the DN, `name` does not.** The two `validation` blocks on `fabric_id` enforce the ACI
  naming charset/length at plan time, because a change forces replacement; `name` is validated the same way
  for consistency but carries no naming-key semantics.
- **Secrets stay out of state review, not out of the object.** `peering_profile.password` remains part of
  the `peering_profile` object (there is only one profile, so there is no `for_each` key to protect) and is
  wrapped with `sensitive()` at the point of use in `main.tf`, redacting it from `plan`/`apply` output
  without requiring a side-channel variable.
- **Unmanaged when empty.** When `annotations` / `tags` (on either the policy or the peering profile) are
  empty the module passes `null` rather than an empty list, so it never fights provider-computed state.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation, creates no
  peering profile, and sets no route-target community — nothing permissive is created by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `fabric_external_connection_policy.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `peering_profile` | `null` — no peering profile created | Set it explicitly to establish automatic BGP EVPN peering. |
| `peering_profile.password` | `null`, and wrapped with `sensitive()` when set | Supply it from a secrets manager, never a literal in version control. |
| `annotations` / `tags` | `{}` — no user metadata managed, no spurious diffs | Populate the maps explicitly. |
| `parent_dn` | `null` — resolves to the fabric-provisioned `uni/tn-infra` | Set explicitly only to target a non-standard tenant DN. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a
  sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply
  happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `fabric_external_connection_policy` object
  type, runs the naming/enum validations, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): server-side
  version-gating of `site_id` and the `annotation` default, APIC-side name-collision checks on `fabric_id`,
  and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
fabric_id = "1"
id        = "uni/tn-infra/fabricExtConnP-1"
name      = "west-fabric"
site_id   = "1"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `fabric_external_connection_policy.fabric_id must be 1-64 characters` | `fabric_id` is empty or too long | Use a 1-64 character identifier. |
| `fabric_external_connection_policy.fabric_id may contain only letters, digits, and the characters _ . : -` | `fabric_id` has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `peering_profile.type must be one of: automatic_with_full_mesh, automatic_with_rr` | An invalid `type` value was supplied | Use one of the two supported peering types. |
| Changing `fabric_id` wants to destroy/recreate the policy | `fabric_id` is the ACI naming key (immutable) | Treat a change as a migration; expect the policy (and its peering profile) to be replaced. |
| `peering_profile.password` shown as `(sensitive value)` in plan | Expected — the module wraps it with `sensitive()` | No action needed; supply the value from a secrets manager. |
| Apply fails with a version/capability error on `site_id` | Target APIC predates `3.0(1k)` | Omit `site_id` or upgrade the APIC before setting it. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_fabric_external_connection_policy`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/fabric_external_connection_policy)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `fvFabricExtConnP` (fabric external connection policy) and its embedded
  `fvPeeringP` (BGP EVPN peering profile).
- Sibling modules: `terraform-aci-tenant` (for a non-standard `parent_dn` target), `terraform-aci-l3out-bgp` (BGP
  peering at the L3Out layer, a related but distinct construct).
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
