# OrderFlow GCP Migration — Target Architecture

This repository contains the target architecture design, architectural decision records (ADRs), and a skeleton Infrastructure as Code (IaC) framework for migrating the OrderFlow service to Google Cloud Platform (GCP).

---

## 📋 Review Notes & Submission Hygiene

**What is Complete:**
- 4 architecture diagrams covering all required views (landing zone, workload runtime, data flow, migration cutover).
- 3 Architectural Decision Records (ADRs) covering Compute, Database, and Event Streaming platforms.
- Comprehensive 5-phase migration cutover sequence including rollback boundaries and the point of no return.
- Structural environment-separated Terraform repository skeleton framework.

**What is Stubbed / Intentionally Skipped:**
- Concrete IAM bindings, org policies, and firewall rules — structural decisions documented in README defaults, implementation detail deferred to Foundations phase.
- Working CI/CD pipeline code — out of scope per the assignment brief.
- Functional, `terraform apply`-able resource blocks — skeleton stubs only, as requested.

**Where to Focus:**
Reviewers should focus primarily on the trade-off matrices inside the `/adrs` directory, which detail the balance between operational velocity, ecosystem portability, and cost efficiency across the three most consequential architectural decisions.

---

## 🏗️ 1. Landing Zone & Network Topology

To support OrderFlow alongside future portfolio workloads, we use an enterprise **Hub-and-Spoke topology** via GCP **Shared VPC**.

### Resource Hierarchy

```
[Your Company — GCP Organisation]
│
├── [Common / Shared Services Folder]
│   └── [network-prod-project]          ← Central network hub (VPN, firewall, Cloud NAT)
│
└── [Workloads / Applications Folder]
    └── [OrderFlow Folder]
        ├── [orderflow-dev-project]      ← Development / sandbox
        ├── [orderflow-rc-project]       ← Release candidate / staging
        └── [orderflow-prod-project]     ← Production
```

**Why one network hub project?**
The `network-prod-project` is infrastructure, not an application environment. A single hub avoids paying for three independent VPN tunnels to on-premises, gives the network team one place to audit, and keeps application project owners out of the routing layer. Inside the hub, three isolated subnets are carved out and piped to each spoke project via Shared VPC — each project can **only** see its own subnet:

```
[ Common / Shared Services Folder ]
    └── [ network-prod-project ]  <-- The Core Hub
            ├── Subnet-Dev  ─────────────────────────┐
            ├── Subnet-RC   ──────────────────────┐  │  (Isolated Roads)
            └── Subnet-Prod ───────────────────┐  │  │
                                               │  │  │
[ Workloads Folder ]                           │  │  │
    └── [ OrderFlow Folder ]                   │  │  │
            ├── [Dev-Project]  ◄───────────────┼──┼──┘  (Dev can ONLY see Subnet-Dev)
            ├── [RC-Project]   ◄───────────────┼──┘     (RC can ONLY see Subnet-RC)
            └── [Prod-Project] ◄───────────────┘        (Prod can ONLY see Subnet-Prod)
```

### Security Defaults

| Control | Implementation |
|---|---|
| No public IPs | All runtimes use private IP addresses only |
| Outbound internet | Cloud NAT gateway (one-way, managed) |
| Managed service access | Private Service Connect (PSC) — traffic stays on Google's internal fabric |
| On-premises connectivity | Cloud VPN or Dedicated Interconnect terminating in the hub project |

---

## ⚡ 2. Core Architectural Decisions (ADRs)

The three most consequential decisions for OrderFlow — and by extension for the wider portfolio migration — are documented in `/adrs`:

| # | Decision | Choice | Key Reason |
|---|---|---|---|
| ADR 01 | Compute platform | **GKE Autopilot (Regional)** | Zero node management; lean team hits 12-month window |
| ADR 02 | Database platform | **Cloud SQL PostgreSQL — Enterprise Plus** | Native PG14 compatibility; sub-10s failover; cost-efficient across envs |
| ADR 03 | Event streaming | **Managed Service for Apache Kafka** | Zero code changes; drop-in Kafka 3.x compatibility |

Full trade-off matrices and interview defence notes are in each ADR file.

---

## 🔀 3. Migration & Cutover Strategy

Migration is executed in five phases designed for zero data loss and a clear rollback boundary.

### The 5-Phase Cutover

| Phase | Name | Action | Data Direction |
|---|---|---|---|
| 1 | Infrastructure Warm-Up | Terraform provisions GKE, Cloud SQL, Managed Kafka in GCP | No traffic yet |
| 2 | Live Data Replication | GCP DMS (CDC) replicates on-prem PostgreSQL → Cloud SQL continuously | On-Prem → GCP (one-way) |
| 3 | Traffic Shadowing | Kong on-prem mirrors read-only traffic to GKE alongside on-prem cluster | Dual-run (reads only) |
| 4 | The Cutover Switch | Brief maintenance window: drain writes → replication lag = 0 → flip DNS/gateway → re-enable writes | On-Prem → GCP (then GCP becomes primary) |
| 5 | Decommission | On-prem kept idle for 7-day safety window, then shut down | GCP only |

### 🛑 Rollback Trigger vs. Point of No Return

```
[ PHASES 2 & 3 ]                  [ PHASE 4: CUTOVER ]              [ PHASE 5 ]
──────────────────────────────────►│─────────────────────────────────►│──────────►
                                   │                                  │
                           ROLLBACK ZONE                    POINT OF NO RETURN
                   (On-Prem is source of truth;       (GCP accepts first live write;
                    abort = zero customer impact)       on-prem data is now stale)
```

- **Rollback triggers:** Data corruption in Cloud SQL during Phase 2; high latency / pod crashes during Phase 3 shadow traffic. Simply stop mirroring — on-prem is untouched.
- **Point of no return:** The instant GCP Cloud SQL accepts its first transactional write after the gateway switch. Recovery beyond this point is a **forward fix** using Cloud SQL regional HA and GKE auto-healing.

---

## 📁 4. Repository Navigation

```
orderflow-migration-assignment/
├── README.md                        ← You are here
├── diagrams/
│   ├── 01-landing-zone-network.svg  ← Folder hierarchy, Shared VPC, hub-and-spoke topology
│   ├── 02-workload-runtime.svg      ← GKE, Cloud SQL, Kafka, Redis, Secret Manager (prod)
│   ├── 03-data-flow.svg             ← Sync (read/write) and async (Kafka events) paths
│   └── 04-migration-cutover.svg     ← 5-phase cutover, dual-run, rollback zone, point of no return
├── adrs/
│   ├── adr-01-compute.md            ← GKE Autopilot vs Standard
│   ├── adr-02-database.md           ← Cloud SQL vs AlloyDB
│   └── adr-03-event-bus.md          ← Managed Kafka vs Pub/Sub vs self-managed
└── terraform/
    ├── environments/
    │   ├── dev/                     ← Dev environment wiring
    │   ├── rc/                      ← RC environment wiring
    │   └── prod/                    ← Production environment wiring (most complete stubs)
    └── modules/
        ├── vpc_attachment/          ← Shared VPC attachment blueprint
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── compute_gke/             ← GKE Autopilot cluster blueprint
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── database_postgres/       ← Cloud SQL PostgreSQL blueprint
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── event_bus_kafka/         ← Managed Kafka blueprint
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── memorystore_redis/       ← Memorystore Redis blueprint (replaces on-prem Redis 7)
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        └── secret_manager/         ← Secret Manager secrets (replaces HashiCorp Vault)
            ├── main.tf
            ├── variables.tf
            └── outputs.tf
```

---

## 🧠 5. Assumptions

- **Single GCP region** — `asia-southeast1` used as illustrative default; swap to the actual target region.
- **Single-site, no DR** — zonal redundancy within one region is the agreed resilience baseline.
- **Shared Kafka cluster** — the order.events topic lives on a shared cluster. The migration provisions a new dedicated Managed Kafka cluster for OrderFlow in GCP; downstream consumer teams migrate to the new endpoint within the same wave.
- **Redis** — Memorystore for Redis (regional, with read replica) is the obvious target but was not ranked as a top-3 ADR given the lower migration risk. It is a stub candidate for a future ADR.
- **Vault / Secrets** — GCP Secret Manager replaces on-prem HashiCorp Vault for GCP-hosted workloads. Cross-environment secret propagation strategy to be finalised in Foundations phase.
- **CI/CD** — GitLab CI runners in AWS are wound down; target is Cloud Build or GitLab CI runners in GCP, with Argo CD pointing at the new GKE cluster. Detail is out of scope per the brief.
- **Compliance** — No specific regulatory constraints were enumerated. Defaults applied: private IPs only, PSC for managed services, Cloud NAT for egress, IAM least-privilege, VPC Service Controls to be evaluated during Foundations.

---

## ⚠️ 6. Risks to Raise with Stakeholders

| Risk | Likelihood | Mitigation |
|---|---|---|
| Replication lag spike at cutover causing extended maintenance window | Medium | Test DMS throughput under full write load in RC phase before prod cutover |
| Downstream Kafka consumer teams not ready to re-point to new Managed Kafka endpoint | High | Identify and schedule consumer team dependency early; run dual-topic bridge if needed |
| GKE Autopilot resource limits unexpected at launch (ephemeral storage, extended resources) | Low-Medium | Validate Autopilot pod specs in Beta/Dev environment; document any needed workarounds |
| AlloyDB re-evaluation if query performance on Cloud SQL becomes a bottleneck post-migration | Low | Instrument query latency from day 1; set a P95 latency SLA threshold as the trigger to revisit |

---

## 🗓️ 7. Week 1 Priorities

1. **Finalise the GCP region and organisation node** — confirm billing account linkage and org policies with the platform team.
2. **Provision the landing zone skeleton via Terraform** — `network-prod-project`, folder hierarchy, Shared VPC, subnets, Cloud NAT.
3. **Stand up the `orderflow-dev-project`** — deploy GKE Autopilot, Cloud SQL (small tier), Managed Kafka into the dev environment to validate the module pattern end-to-end.
4. **Establish DMS connectivity from on-prem** — test the CDC replication pipeline into the dev Cloud SQL instance with a sanitised data copy.
5. **Agree Kafka consumer migration plan** — identify all teams consuming `order.events` and confirm their migration timeline alignment.
