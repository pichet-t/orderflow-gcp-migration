# ADR 02 — Database Modernisation & HA Strategy for OrderFlow

**Status:** Proposed  
**Decider:** Solution Architect  
**Date:** 2025-Q3 (Foundations & Planning phase)

---

## Context & Problem Statement

The OrderFlow system depends on a PostgreSQL 14 database handling order state updates, rapid lookups, and downstream event execution. The current on-premises implementation uses a single primary database with an asynchronous local read replica.

The target architecture must:
- Remain entirely within a single GCP region
- Implement multi-zone High Availability (HA) as the resilience baseline
- Maintain 100% compatibility with the existing PostgreSQL 14 schema to avoid application rewrites
- Support a clean, low-downtime migration path from on-premises

---

## Decision Drivers

| Driver | Description |
|---|---|
| **Migration Velocity & Compatibility** | Must support PostgreSQL 14 features, extensions, and data types out of the box |
| **Operational Simplicity** | Automate backups, point-in-time recovery (PITR), minor version patching, and scaling |
| **Resilience & Failover Speed** | Automated multi-zone failover with near-zero RPO and low RTO on zone outage |
| **Cost Efficiency** | Must scale cost-effectively across Dev (small), RC (medium), and Prod (Enterprise) without over-provisioning |

---

## Considered Options

| Option | Description |
|---|---|
| **Option 1: Cloud SQL for PostgreSQL (Enterprise Plus)** | Google Cloud's managed relational database service — general-purpose, updated with a high-performance tier and local SSD data cache |
| **Option 2: AlloyDB for PostgreSQL** | Google's premium, cloud-native, disaggregated database platform designed for ultra-high-throughput enterprise and analytical systems |

---

## Decision Outcome

**Chosen: Option 1 — Cloud SQL for PostgreSQL (Enterprise Plus Edition)**

---

## Rationale & Trade-off Analysis

| Criteria | Cloud SQL Enterprise Plus ✅ | AlloyDB |
|---|---|---|
| **PostgreSQL 14 Support** | Native and mature — complete, long-standing engine support | Optimised for newer engines; PG14 represents its oldest tier |
| **Storage Architecture** | Highly optimised persistent disks with fast local SSD data cache | Advanced disaggregated log-based storage engine |
| **Uptime SLA** | 99.99% Regional HA | 99.99% Regional HA |
| **Failover Performance** | Under 10 seconds typical (often under 1 second) | Under 60 seconds typical |
| **Cost Profile** | Highly granular; scales down easily for non-prod instances | Premium cost structure; minimum node sizes are financially heavy for Dev/RC |
| **DMS Migration Support** | Native, serverless homogeneous migration from on-prem PostgreSQL 14 | Requires additional steps for PG14 source compatibility |

### Why Cloud SQL Enterprise Plus Wins for OrderFlow

**1. Perfect structural fit for the workload**
OrderFlow is a standard customer order lookup and state management API. It does not perform heavy analytical queries or real-time data warehousing that would justify AlloyDB's premium columnar engine. Choosing AlloyDB would be over-engineering.

**2. Superior failover speed**
Cloud SQL Enterprise Plus offers an identical 99.99% SLA to AlloyDB but delivers failover in under 10 seconds (often under 1 second) — faster than AlloyDB's ~60 second window. This guarantees better availability during a zonal infrastructure failure.

**3. Environment cost scaling**
The wave plan requires identical structural patterns across Dev, RC, and Prod. AlloyDB forces minimum resource allocations that are costly at lower tiers. Cloud SQL allows small cheap instances for Dev, medium for RC, and Enterprise Plus for Prod — with no architectural change between environments.

**4. Native zero-downtime migration path**
GCP's Database Migration Service (DMS) supports serverless, homogeneous replication directly from on-prem PostgreSQL 14 to Cloud SQL via Change Data Capture (CDC), with near-zero cutover downtime.

---

## High Availability Posture (Production)

The Production Cloud SQL instance is deployed as a **Regional HA instance**:

```
┌─────────────────────────────────────────────────────────┐
│                    GCP Region                            │
│                                                          │
│  ┌──────────────────┐         ┌──────────────────┐      │
│  │   Zone A          │         │   Zone B          │      │
│  │                  │         │                  │      │
│  │  PRIMARY NODE    │◄───────►│  STANDBY NODE    │      │
│  │  (writes + reads)│  sync   │  (hot standby)   │      │
│  │                  │  repl.  │                  │      │
│  └──────────────────┘         └──────────────────┘      │
│                                                          │
│  Virtual IP → Zone A (flips to Zone B on failure)        │
└─────────────────────────────────────────────────────────┘
```

- **Zone A (Primary):** Handles all synchronous write traffic and active read queries.
- **Zone B (Standby):** GCP maintains a hot standby in a distinct datacenter zone. Data is replicated synchronously at the storage layer.
- **Failover:** If Zone A fails, GCP instantly re-routes the virtual IP to Zone B. The standby assumes the primary role in seconds with zero data loss.

---

## Consequences

- **Redis / Memorystore:** The existing 3-node Redis 7 cluster maps to **Memorystore for Redis** (regional instance with read replica). Not ranked as a top-3 ADR given lower migration risk and direct feature parity.
- **Read replica:** The existing on-prem read replica pattern is preserved. A Cloud SQL read replica in the same region can be added for read-scaling if required — this is a Terraform variable change, not an architectural change.
