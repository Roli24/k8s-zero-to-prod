# From `docker run` to Production-Ready Kubernetes

Demo repo for the YouTube series by **Roli** ([@learnwithroli24](https://instagram.com/learnwithroli24)).

One small Spring Boot app. 12 episodes. Every episode starts with something broken, makes a decision (ADR), then fixes it.

## Episodes

| # | Episode | Branch | Status |
|---|---|---|---|
| 1 | Your first deploy: Pod, Deployment, Service, Namespace | `ep01-first-deploy` | ✅ |
| 2 | Expose it: Service types and Ingress | `ep02-ingress` | Coming |
| 3 | Health checks: liveness, readiness, startup probes | `ep03-probes` | Coming |
| 4 | Config and Secrets (+ Postgres) | `ep04-config-secrets` | Coming |
| 5 | Resources and autoscaling | `ep05-resources-hpa` | Coming |
| 6 | Zero-downtime deploys | `ep06-rollouts` | Coming |
| 7 | Hack your own cluster | `ep07-attack` | Coming |
| 8 | Lock down identity: RBAC | `ep08-rbac` | Coming |
| 9 | Lock down network: NetworkPolicy | `ep09-network-policy` | Coming |
| 10 | Lock down the pod: SecurityContext, Pod Security | `ep10-pod-security` | Coming |
| 11 | Lock down the image: scanning, distroless, signing | `ep11-image-security` | Coming |
| 12 | TLS everywhere: cert-manager | `ep12-tls` | Coming |

## What you need

All free. Runs on your laptop.

| Tool | Why | Install |
|---|---|---|
| Docker | Builds the image, runs kind | https://docs.docker.com/get-docker/ |
| kind | Kubernetes cluster inside Docker | https://kind.sigs.k8s.io/docs/user/quick-start/#installation |
| kubectl | Talks to the cluster | https://kubernetes.io/docs/tasks/tools/ |
| k9s (optional) | Live terminal UI, great for demos | https://k9scli.io/topics/install/ |

Give Docker at least 4 GB RAM.

## The app

| Endpoint | What it does |
|---|---|
| `GET /api/orders` | Sample orders + which pod answered |
| `GET /api/orders/{id}` | One order, 404 if unknown |
| `GET /api/whoami` | Pod name, version, start time |
| `GET /actuator/health` | Health check |

`STARTUP_DELAY_SECONDS` simulates a slow warm-up. The pod is "Running" but port 8080 is not open yet. That's what makes the chaos test fail in Episode 1, and what probes fix in Episode 3.

Run it without Kubernetes:

```bash
mvn spring-boot:run
curl localhost:8080/api/orders
```

## Episode 1: step by step

```bash
# 1. Cluster + image + namespace
./scripts/setup.sh

# 2. Bare Pod: delete it, it stays dead
kubectl apply -f k8s/01-pod.yaml
kubectl get pods -w            # Ctrl+C when Running
kubectl logs orders-api
kubectl delete pod orders-api
kubectl get pods               # nothing

# 3. Deployment: delete a pod, it comes back
kubectl apply -f k8s/02-deployment.yaml
kubectl get deploy,rs,pods
kubectl delete pod <any-orders-api-pod>
kubectl get pods -w
kubectl scale deploy orders-api --replicas=5
kubectl scale deploy orders-api --replicas=3

# 4. Service: one fixed name in front of changing pods
kubectl get pods -o wide       # note the IPs
kubectl apply -f k8s/03-service.yaml
kubectl get svc,endpoints
kubectl run curl --rm -it --restart=Never --image=curlimages/curl -- \
  curl -s http://orders-api.orders.svc.cluster.local:8080/api/whoami
kubectl port-forward svc/orders-api 8080:8080
# new terminal: curl localhost:8080/api/orders

# 5. Chaos test (two terminals)
./scripts/traffic.sh           # terminal 1
./scripts/chaos.sh             # terminal 2
# Expect: DOWN for several seconds, then 200s return. Episode 3 fixes this.

# Cleanup
kubectl delete pod traffic
./scripts/teardown.sh
```

## Repo layout

```
.
├── src/                     Spring Boot app (Java 21)
├── Dockerfile               Multi-stage build
├── k8s/
│   ├── 00-namespace.yaml
│   ├── 01-pod.yaml          Bare Pod (Beat 3)
│   ├── 02-deployment.yaml   Deployment, 3 replicas (Beat 4)
│   └── 03-service.yaml      ClusterIP Service (Beat 5)
├── scripts/
│   ├── setup.sh             kind cluster + build + load image
│   ├── traffic.sh           Request loop from inside the cluster
│   ├── chaos.sh             Delete all pods at once
│   └── teardown.sh          Delete the cluster
└── docs/adr/
    └── 0001-workload-type.md
```

## What's intentionally missing

Each gap is a future episode. Don't use this branch in production.

| Missing | Fixed in |
|---|---|
| Outside access (Ingress) | Ep 2 |
| Readiness / liveness probes | Ep 3 |
| Secrets, database | Ep 4 |
| CPU / memory limits | Ep 5 |
| Rollout strategy, PodDisruptionBudget | Ep 6 |
| RBAC, NetworkPolicy, SecurityContext | Ep 8 to 10 |
| Non-root, distroless image | Ep 11 |
| TLS | Ep 12 |

## Troubleshooting

| Symptom | Fix |
|---|---|
| `ErrImagePull` / `ImagePullBackOff` | Image not loaded into kind. Re-run `kind load docker-image learnwithroli/orders-api:1.0 --name roli-lab` |
| Pods stuck `Pending` | Docker has too little RAM. Give it 4 GB+ |
| `port-forward` stops after deleting pods | Expected. It's pinned to one pod. Restart it, or use `scripts/traffic.sh` |
| Service has no endpoints | Labels don't match. Check `kubectl get pods --show-labels` |
