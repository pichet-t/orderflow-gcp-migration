# ADR 03 — Target Event Streaming Infrastructure for OrderFlow

**Status:** Proposed  
**Decider:** Solution Architect  
**Date:** 2025-Q3 (Foundations & Planning phase)

---

## Context & Problem Statement

The OrderFlow API is an event producer. Every order state change triggers an asynchronous event message published to the `order.events` topic. These events are strictly required by downstream analytics and consumer services (including the Airflow/Spark batch platform managed by the data team).

The current on-premises setup uses a **shared, 5-broker Apache Kafka 3.x cluster**.

The target event messaging tier must:
- Provide regional zonal redundancy
- Require zero cluster management overhead
- Minimise downstream consumer code refactoring
- Set a repeatable standard for the remaining portfolio migration

---

## Decision Drivers

| Driver | Description |
|---|---|
| **API Protocol & Code Impact** | Can existing Go/Python Kafka producers keep using native Kafka libraries, or must they be rewritten? |
| **Operational Overhead** | Eliminate broker provisioning, partition rebalancing, and OS disk space management |
| **Ecosystem Portability** | Choice must set a repeatable standard for remaining portfolio workloads |
| **Security & Governance** | Must integrate with GCP IAM and remain on private network (no public internet exposure) |

---

## Considered Options

| Option | Description |
|---|---|
| **Option 1: Google Cloud Pub/Sub** | Google's native, fully global, serverless real-time messaging service |
| **Option 2: Self-Managed Kafka on GKE Autopilot** | Deploying open-source Apache Kafka stateful brokers directly into our own GKE cluster |
| **Option 3: Google Cloud Managed Service for Apache Kafka** | Google's native, fully-managed, zero-ops Apache Kafka cluster deployment |

---

## Decision Outcome

**Chosen: Option 3 — Google Cloud Managed Service for Apache Kafka**

---

## Rationale & Trade-off Analysis

| Criteria | Cloud Pub/Sub | Self-Managed on GKE | Managed Kafka ✅ |
|---|---|---|---|
| **Code Refactoring** | High — rewrite producers/consumers to Pub/Sub SDKs | None — uses existing Kafka configs | None — drop-in Kafka 3.x protocol compatibility |
| **Operational Maintenance** | Zero — fully managed serverless | Very High — manage StatefulSets, storage, partition balance | Near Zero — Google automates broker provisioning, scaling, upgrades |
| **GCP Ecosystem Integration** | Native — IAM, Cloud Logging, Monitoring | Isolated — requires custom metrics agents | Native — IAM, Cloud Monitoring, and PSC integration |
| **Zonal Resiliency** | Automatic global/regional distribution | Manual — node anti-affinity rules required | Automatic — distributed across 3 zones within the region by default |
| **Downstream Consumer Impact** | High — all consumers must adopt Pub/Sub SDKs | None | None |

### Why Managed Service for Apache Kafka Wins for OrderFlow

**1. Preserves the 12-month migration timeline**
Choosing Cloud Pub/Sub would force a complete rewiring of OrderFlow's producer code libraries AND every downstream consumer service (including the data team's Airflow/Spark ingestion pipelines). Using Managed Kafka means **zero application code changes** — we update environment variables to point to the new GCP broker endpoint, nothing more.

**2. Zero-ops infrastructure**
Unlike Option 2, the infrastructure team will never receive a pager alert for a failed Kafka storage volume or broken broker node. Google handles broker health, security patching, and scaling natively.

**3. Seamless enterprise security & governance**
The service integrates natively with GCP IAM and is provisioned via Private Service Connect (PSC). All event messaging traffic stays within private subnets — consistent with the landing zone's no-public-IP requirement.

**4. Future optionality preserved**
The migration team can evaluate a native Pub/Sub architectural shift in Phase 6 (Operations & Handover), once all workloads are safely off on-premises hardware and there is bandwidth for code refactoring.

---

## Consequences

- **Shared cluster migration:** The on-prem Kafka cluster is shared across multiple applications. OrderFlow gets a dedicated Managed Kafka cluster in GCP. A dual-topic bridge (mirror maker or MirrorMaker 2) may be needed during the transition to keep downstream consumers reading from the old cluster until they migrate to the new GCP endpoint.
- **Consumer team coordination:** All teams consuming `order.events` must be identified and scheduled as a dependency before the production cutover. This is flagged as a high-likelihood risk in the README.
