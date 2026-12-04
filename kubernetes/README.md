# Kubernetes

This track covers Kubernetes assignments, from core workload objects through to
networking, configuration, storage and operational practices.

## Purpose

The purpose of this track is to build a practical understanding of container
orchestration using Kubernetes:

- Deploy and inspect workloads declaratively.
- Understand how Kubernetes represents desired and observed state.
- Learn how the control plane and worker nodes cooperate.
- Apply labels, selectors and metadata correctly.
- Develop confidence with `kubectl` and YAML manifests.
- Build a foundation for operating real containerised applications.

## Assignments

| Day | Assignment | Main concepts | Status |
|---|---|---|---|
| [01](day-01/README.md) | Declarative Pod Creation | Pods, YAML manifests, labels, `kubectl apply`, readiness | Verified |
| [02](day-02/README.md) | Create an Nginx Deployment | Deployments, ReplicaSets, Pod templates, selectors, readiness | Verified |

Status meanings:

- **Verified** — the configuration was confirmed by recorded terminal output.
- **Implemented** — the implementation is documented, but complete independent
  verification or the official assessment result was not available.

## Technical Concepts Covered

- Kubernetes as a container orchestration platform.
- Clusters, nodes and the control plane.
- The API server, scheduler, controller manager, kubelet and container runtime.
- Pods as the smallest deployable unit.
- Deployments, ReplicaSets and controller-managed workloads.
- Pod templates and immutable Deployment selectors.
- Containers, images, tags and registries.
- Declarative YAML manifests.
- API groups, kinds, metadata and specifications.
- Labels and label selectors.
- Pod phases, container readiness and restart counts.
- Desired state and asynchronous reconciliation.
- Rolling updates, rollbacks and horizontal scaling concepts.
- Basic Kubernetes networking concepts.

## Practical Skills Developed

- Verifying cluster connectivity with `kubectl version`.
- Writing a valid Pod manifest.
- Writing a valid Deployment manifest with a Pod template and selector.
- Applying a manifest with `kubectl apply -f`.
- Inspecting Pod and Deployment status with `kubectl get`.
- Reading the `NAME`, `READY`, `STATUS`, `RESTARTS` and `AGE` columns.
- Distinguishing object creation from workload readiness.
- Understanding the Deployment, ReplicaSet and Pod hierarchy.
- Understanding YAML mappings and sequences.

## Progress Tracking

| Day | Date | Assignment | Status |
|---|---|---|---|
| 01 | 2 December 2026 | [Declarative Pod Creation](day-01/README.md) | Verified |
| 02 | 4 December 2026 | [Create an Nginx Deployment](day-02/README.md) | Verified |

## Planned Learning Topics

The following topics are planned and are not yet completed:

- Services.
- Namespaces.
- ConfigMaps.
- Secrets.
- Persistent storage.
- Ingress.
- Resource requests and limits.
- Health probes.
- Role-Based Access Control (RBAC).
- Monitoring.
- Helm.

## Reference Material

- [Kubernetes Fundamentals](../resources/kubernetes-fundamentals.md)
- [Kubernetes Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Kubernetes ReplicaSets](https://kubernetes.io/docs/concepts/workloads/controllers/replicaset/)
- [Kubernetes Architecture](https://kubernetes.io/docs/concepts/architecture/)
- [Container Images](https://kubernetes.io/docs/concepts/containers/images/)
- [Labels and Selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)
- [Pod Lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/)
- [K3s Documentation](https://docs.k3s.io/)

## Notes

Each assignment lives in its own `day-NN/` directory with a `README.md` and any
relevant manifests. Manifests are stored beside their assignment README where they
are safe to publish. Kubeconfig files and cluster credentials are never committed.
Return to the [main README](../README.md) for the full portfolio.
