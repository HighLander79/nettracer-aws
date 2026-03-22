# nettracer-aws

NetTracer was a lawful interception platform built for Spanish ISPs. The legal framework requires operators to retain network flow data and make it queryable on demand by law enforcement. I designed and built the original system on-premise — hardware spec included — to handle that requirement for a group of small and medium operators across Spain.

This repo is the AWS translation of that architecture using Terraform.

---

## What the system does

Each ISP operator runs routers that export NetFlow or IPFIX to a collection endpoint. NetTracer receives those flows, normalises them through a Logstash pipeline, and indexes them into Elasticsearch partitioned by operator and date. Kibana sits on top for query access.

The on-prem cluster was 7 nodes: 2 ingest, 3 data, 2 dedicated master. At peak it was handling several million flows per day across 30+ operators.

## Architecture

```
ISP Operators
│
│  UDP 4739–4780  (dedicated port per operator)
▼
NLB
│
├── ingest-0  (Logstash + ES data/ingest)   eu-west-1a
└── ingest-1  (Logstash + ES data/ingest)   eu-west-1b
      │
      └── ES cluster transport (9300)
            │
            ├── data-0   r5.2xlarge  2TB gp3
            ├── data-1   r5.2xlarge  2TB gp3
            ├── data-2   r5.2xlarge  2TB gp3
            ├── master-0 t3.medium
            └── master-1 t3.medium

Kibana → ALB (HTTPS)
```

## A few things worth explaining

**Per-operator port isolation.** Each operator gets a fixed UDP port. Logstash tags every event at input with the operator identifier, which flows through to the index name: `nettracer-flow-{operator}-{date}`. This gives you per-operator retention policies, access control, and cleaner data at no extra cost.

On-prem this was managed with keepalived VRRP — a virtual IP per operator, floating between the two ingest nodes. In AWS that becomes an NLB, which is cleaner and removes the dependency on a stateful daemon for HA.

**Ingest nodes carry data role too.** A flow goes in through Logstash, gets parsed, and lands in the local Elasticsearch node on the same machine. No extra network hop for the hot write path. The tradeoff is that ingest nodes need more RAM than a pure Logstash box — but it's the right call at this scale.

**Dedicated masters.** Master nodes do nothing but cluster coordination. No data, no ingest. On a busy indexing cluster, mixing roles causes master instability under load. Learned that the hard way before separating them.

**`gateway.recover_after_nodes: 3`.** After a full cluster restart, Elasticsearch waits until at least 3 nodes are up before recovering. Without this, the cluster can promote a shard as primary before all copies are available, potentially losing writes. Particularly important in a regulated environment where losing data is not an option.

## On-prem vs AWS

| | On-prem | AWS |
|---|---|---|
| HA for ingestion | keepalived VRRP | NLB |
| Storage | Hardware RAID | EBS gp3 (encrypted) |
| Network HA | bonded NICs (bond0) | ENA, handled by AWS |
| Access control | Firewall rules | Security Groups per role |

## Terraform

```bash
cd terraform/
terraform init
terraform plan
terraform apply
```

Remote state is configured with S3 + DynamoDB locking. Replace the bucket and table names in `main.tf` with your own before running.
