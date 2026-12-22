# ADR 0002: How outside traffic reaches our apps

- **Status:** Accepted
- **Date:** 2026-12-19
- **Episode:** 2

## Context

orders-api is only reachable through `kubectl port-forward`, which works on one laptop only.
We now have two apps (orders-api, payments-api) and will add more.

Requirements:

- One stable public entry point for many services.
- Route by hostname (and later by path).
- Use a maintained, standard API, not controller-specific annotations.
- Room for TLS (Episode 12) and traffic splitting later.

## Options

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| NodePort per service | No extra components | High random ports, exposes nodes, one port per service | Rejected |
| LoadBalancer per service | Simple, works everywhere | One cloud load balancer per service, each billed separately; no shared routing | Rejected |
| Ingress + Ingress NGINX | Familiar, huge community knowledge | Ingress NGINX retired in March 2026: no more releases or security fixes; advanced features live in annotations | Rejected |
| Ingress + another controller | Keeps the Ingress API | Controller-specific annotations; Ingress API is feature-frozen | Possible, not chosen |
| **Gateway API** | Official successor to Ingress; roles split (GatewayClass / Gateway / HTTPRoute); portable across implementations | More objects to learn | **Chosen** |

## Decision

Use **Gateway API**: one `Gateway` as the entry point, one `HTTPRoute` per app.
Locally we use the `cloud-provider-kind` GatewayClass. In a cloud cluster we swap only the GatewayClass.

## Consequences

- Teams own their own `HTTPRoute`; the platform owns the `Gateway`.
- One load balancer for the whole cluster instead of one per service.
- New contributors must learn three objects instead of one.
- The local GatewayClass (cloud-provider-kind) is for learning only, not production.

## Revisit when

We need protocol support our implementation lacks, or move to a service mesh.
