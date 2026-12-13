# ADR 0001: Workload type for orders-api

- **Status:** Accepted
- **Date:** 2026-12-13
- **Episode:** 1

## Context

orders-api is a stateless REST API.

Requirements:

- Survive pod and node failure without manual restarts.
- Support rolling updates and rollback (Episode 6).
- Scale horizontally later (Episode 5).

## Options

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| Bare Pod | Simplest YAML | No self-healing, no rollouts, no scaling | Rejected: fails requirement 1 |
| Deployment | Self-heals via ReplicaSet. Rolling update and rollback built in. Pods are interchangeable | App must be stateless | **Chosen** |
| StatefulSet | Stable pod names, storage per pod | Ordered start/stop overhead. Built for databases | Rejected: we need no per-pod identity |
| DaemonSet | One pod per node | Wrong scaling model for an API. Built for agents (logs, metrics) | Rejected |

## Decision

Run orders-api as a **Deployment** with **3 replicas**.

## Consequences

- The app must stay stateless: no local file storage, no in-memory sessions.
- Any pod can die at any time. Clients must call the Service name, never a pod IP.
- Postgres runs separately (StatefulSet or managed DB), decided in a later ADR.

## Revisit when

The app needs per-instance identity or local persistent storage.
