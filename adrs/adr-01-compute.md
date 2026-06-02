# ADR 01 — Compute Platform for OrderFlow Runtime

**Status:** Proposed  
**Decider:** Solution Architect  
**Date:** 2025-Q3 (Foundations & Planning phase)

---

## Context & Problem Statement

The OrderFlow API service is currently deployed on a self-managed, on-premises Kubernetes (`kubeadm`) cluster shared with multiple tenant applications. The application is polyglot, built using Go and Python containers.

As part of the corporate mandate to migrate to GCP over the next 12–13 months, we need a target compute platform that:
- Minimises operational overhead for a lean migration team
- Maintains strict environment isolation (Dev / RC / Prod)
- Integrates natively with Terraform as the single source of truth
- Supports zonal redundancy as the baseline resilience posture
- Allows standard Kubernetes manifests to be reused with minimal refactoring

---

## Decision Drivers

| Driver | Description |
|---|---|
| **Operational Overhead** | The team must spend time on migration velocity, not managing VMs, OS patches, and cluster upgrades |
| **Migration Speed** | The platform must support standard Kubernetes APIs so on-prem manifests migrate with minimal changes |
| **IaC Alignment** | Entire footprint must be expressed cleanly in Terraform |
| **Blast Radius Control** | Resource allocation must be cost-optimised across Dev, RC, and Prod environments |
| **Resilience Baseline** | Zonal redundancy within a single region — not multi-region DR |

---

## Considered Options

| Option | Description |
|---|---|
| **Option 1: GKE Standard (Regional)** | Google manages the master control plane; we manage, configure, and scale the underlying worker node VMs |
| **Option 2: GKE Autopilot (Regional)** | Google manages the entire cluster — control plane, worker nodes, provisioning, scaling, security hardening, and OS patching. We pay only for the Pods we run |

---

## Decision Outcome

**Chosen: Option 2 — GKE Autopilot (Regional Cluster)**

---

## Rationale & Trade-off Analysis

| Criteria | GKE Standard | GKE Autopilot ✅ |
|---|---|---|
| **Operational Effort** | High — manage node pools, autoscalers, OS upgrades, patching | Near Zero — Google provisions, scales, secures, and patches nodes automatically |
| **Cost Model** | Pay for capacity — VM instance billed regardless of pod utilisation | Pay for consumption — billed only for CPU/Memory/Storage requested by active pods |
| **Security Baseline** | Manual — team must configure node hardening, network policies, security blueprints | Secure by default — shielded nodes, SSH disabled, locked-down defaults out of the box |
| **Terraform Complexity** | High — must manage clusters, node pools, autoscaling parameters, machine types | Low — Terraform provisions the cluster resource only; GCP manages everything beneath |
| **Zonal Redundancy** | Manual — requires node pool anti-affinity rules across zones | Automatic — Regional Autopilot distributes pods across 3 zones natively |

### Why GKE Autopilot Wins for OrderFlow

**1. Focus on the workload, not the infrastructure**
GKE Autopilot removes the undifferentiated heavy lifting of managing infrastructure nodes. This directly aligns with the 12–13 month migration window, allowing the team to focus on moving data and refactoring applications rather than managing Kubernetes servers.

**2. Built-in zonal redundancy**
A Regional Autopilot cluster automatically distributes workloads across three distinct Availability Zones. This satisfies the resilience constraint without additional configuration.

**3. Financial efficiency for non-production environments**
In Dev and RC, workloads are often idle overnight and on weekends. With GKE Standard, the team pays for running VMs 24/7. With Autopilot, when Dev pods scale down to zero, compute cost drops to zero immediately.

**4. Clean Terraform expression**
Autopilot clusters require a single `google_container_cluster` resource block with `enable_autopilot = true`. There are no node pools, machine type choices, or autoscaler configurations to maintain — which directly reduces IaC complexity and the risk of configuration drift.

---

## Consequences

- **Accepted trade-off:** Autopilot imposes constraints on certain privileged pod configurations (e.g., DaemonSets, host-path volumes). The OrderFlow Go/Python API is a standard stateless microservice — no privileged requirements identified. Validate during the Beta migration phase.
- **Monitoring:** Pod-level metrics via Cloud Monitoring; HPA configured for the API deployment to handle traffic spikes.
