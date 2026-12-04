# Kubernetes Day 02 — Create an Nginx Deployment

- **Date:** 4 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Kubernetes
- **Day:** 02
- **Status:** Verified workload readiness; external HTTP connectivity, scaling, rolling updates and self-healing were not practically tested.

## Business Scenario

After the first Kubernetes assignment deployed a standalone Pod, the Nautilus
DevOps team needed a more operationally suitable way to run a web workload. A
standalone Pod is useful for learning, but it is not automatically recreated if it
is deleted and it does not provide a simple mechanism for replica management or
rolling updates.

The task was to deploy an Nginx web server as a Kubernetes Deployment named
`nginx`, using the `nginx:latest` container image. The Deployment is the
higher-level workload object that manages a ReplicaSet, which in turn manages the
Pods running the application.

## Task Objective

Create a Kubernetes Deployment named `nginx` using the `nginx:latest` container
image and verify that the workload reaches a ready state.

## Task Requirements

| Requirement | Value |
|---|---|
| Resource type | Deployment |
| Deployment name | `nginx` |
| Container image | `nginx:latest` |
| Replicas | `1` |
| Container name | `nginx` |
| Container port | `80` |
| Selector label | `app: nginx` |
| Pod template label | `app: nginx` |
| Manifest filename | `nginx.yaml` |
| Management utility | `kubectl` |
| Implementation method | Declarative YAML manifest |

The existing K3s cluster was already available. No new cluster, Service, Ingress or
external load balancer was required.

## Implementation Environment

| Component | Value |
|---|---|
| Kubernetes distribution | K3s |
| Management utility | `kubectl` |
| Configuration method | Declarative YAML |
| Manifest filename | `nginx.yaml` |
| Workload object | Deployment |
| Managed object | ReplicaSet |
| Runtime unit | Pod |
| Container image | `nginx:latest` |

The cluster connectivity and client/server versions were previously recorded in
[Kubernetes Day 01](../day-01/README.md). This assignment used the established
`kubectl` access rather than creating a new cluster.

## Task Interpretation

The task explicitly requested a **Deployment**, not a Pod. That distinction is the
main learning objective.

A Deployment is a controller-managed resource. It declares the desired number of
replicas and a Pod template. Kubernetes creates a ReplicaSet to maintain that
replica count, and the ReplicaSet creates the individual Pods. The Deployment
controller can then perform controlled changes such as scaling and rolling
updates.

The manifest therefore needed:

1. The `apps/v1` API version and `Deployment` kind.
2. Metadata with the name `nginx`.
3. A replica count of `1`.
4. A selector that matches the Pod template labels.
5. A Pod template containing the Nginx container and port declaration.
6. Submission through `kubectl apply`.

The assignment did not require a Service, so the Nginx Pod was not made available
outside the cluster as part of this task.

## Implementation

### Step 1 — Create the Manifest

```bash
vi nginx.yaml
```

The manifest was saved as
[`nginx.yaml`](nginx.yaml). The final implementation was:

```yaml
apiVersion: apps/v1
kind: Deployment

metadata:
  name: nginx

spec:
  replicas: 1

  selector:
    matchLabels:
      app: nginx

  template:
    metadata:
      labels:
        app: nginx

    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
```

### Step 2 — Understand the Manifest Structure

| Field | Purpose |
|---|---|
| `apiVersion: apps/v1` | Selects the stable API group and version for Deployments. |
| `kind: Deployment` | Declares the resource type. |
| `metadata.name: nginx` | Names the Deployment object. |
| `spec.replicas: 1` | Requests one Pod replica. |
| `spec.selector.matchLabels` | Defines which Pods the Deployment manages. |
| `spec.template.metadata.labels` | Labels applied to Pods created from the template. |
| `spec.template.spec.containers` | Defines the container or containers in each Pod. |
| `image: nginx:latest` | Selects the Nginx container image. |
| `containerPort: 80` | Documents the port on which the container listens. |

The selector and the Pod template labels must match. If they do not, the
Deployment cannot correctly identify the Pods it is supposed to manage, and the
API may reject the manifest as invalid.

### Step 3 — Apply the Manifest

```bash
kubectl apply -f nginx.yaml
```

Creation output:

```text
deployment.apps/nginx created
```

| Component | Purpose |
|---|---|
| `kubectl` | Kubernetes command-line client. |
| `apply` | Submits the desired configuration to the API server. |
| `-f` | Reads the configuration from a file. |
| `nginx.yaml` | Local manifest filename. |

The `created` response confirms that the API server accepted the object and that
the Deployment now exists in the cluster. It does not, by itself, prove that the
Pod is scheduled, the image is pulled or the container is ready.

### Step 4 — Inspect the Deployment

The Deployment and Pod resources were subsequently inspected with `kubectl`. A
typical inspection sequence is:

```bash
kubectl get deployment nginx
```

```bash
kubectl get pods
```

These commands read the observed state from the cluster. They are verification
steps, not part of the declaration itself.

## Workload Verification

| Check | Result |
|---|---|
| Deployment name | `nginx` |
| Desired replicas | `1` |
| Ready replicas | `1/1` |
| Available replicas | `1` |
| Pod status | `Running` |
| Pod readiness | `1/1` |
| Container restarts | Not independently recorded |
| External HTTP connectivity | Not tested |
| Scaling | Not tested |
| Rolling update | Not tested |
| Rollback | Not tested |
| Self-healing after Pod deletion | Not tested |
| Live image inspection from the cluster | Not performed |
| Official KodeKloud assessment | Not independently captured |

The recorded results confirm that the Deployment reached its desired replica count
and that the Pod was running and ready. They do not confirm that Nginx served an
HTTP response to an external client.

## Architecture

```mermaid
flowchart TD
    A["Kubernetes Deployment<br/>nginx"] --> B["ReplicaSet<br/>managed by the Deployment"]
    B --> C["Pod<br/>app=nginx"]
    C --> D["Nginx container<br/>nginx:latest on port 80"]
```

### Responsibilities of each layer

| Layer | Responsibility |
|---|---|
| Deployment | Declares desired replicas, Pod template and update strategy; manages ReplicaSets. |
| ReplicaSet | Ensures the requested number of matching Pods exists. |
| Pod | Smallest deployable unit; hosts the container and shares its network namespace. |
| Container | Runs the Nginx process and its dependencies. |

The Deployment does not create Pods directly. It creates and manages a ReplicaSet,
and the ReplicaSet creates the Pods. This extra layer is what enables controlled
rolling updates: a new ReplicaSet can be created while the old one is scaled down.

## Troubleshooting and Diagnostic Considerations

No runtime failure occurred during this assignment. The following are diagnostic
considerations for this kind of workload, clearly separated from what was actually
observed.

| Symptom | Useful checks |
|---|---|
| Deployment not found | Confirm the manifest was applied in the intended namespace and that `kubectl` points at the correct cluster. |
| Pods not appearing | Inspect the ReplicaSet and Deployment events. |
| Pod stuck in `Pending` | Check scheduling constraints, node resources and taints. |
| Pod in `ImagePullBackOff` | Check the image name, tag, registry access and image pull secrets. |
| Pod running but not ready | Check readiness probes, application logs and container state. |
| Selector error | Confirm `spec.selector.matchLabels` matches `spec.template.metadata.labels`. |
| Service not routing traffic | Confirm the Service selector matches the Pod labels. |

A `Running` Pod with `READY 0/1` is not the same as a healthy Pod. Readiness
reflects whether the container is prepared to receive traffic, while the Pod phase
reflects the broader lifecycle state.

## Technical Concepts and Knowledge Gained

### 1. Kubernetes Deployments

A Deployment is a declarative workload resource that manages a replicated
application. It defines:

- The desired number of replicas.
- The Pod template used to create Pods.
- The label selector used to identify managed Pods.
- The strategy used to replace Pods during updates.

Deployments are the standard choice for stateless applications because they
provide replica management, rolling updates and rollback support.

### 2. ReplicaSets

A ReplicaSet ensures that a specified number of Pods matching a selector are
running. If a Pod is deleted or fails, the ReplicaSet can create a replacement.

The Deployment manages ReplicaSets rather than Pods directly. During a rolling
update, the Deployment creates a new ReplicaSet and gradually shifts replicas from
the old one to the new one.

A standalone ReplicaSet is rarely created directly in modern practice; a
Deployment provides the higher-level lifecycle management.

### 3. Pods

A Pod is the smallest deployable unit in Kubernetes. It contains one or more
containers that are scheduled together and share a network namespace.

The Pod is ephemeral. It can be deleted, evicted or rescheduled. A
Deployment-managed Pod is replaceable; a standalone Pod is not automatically
recreated by a controller.

### 4. Containers

A container packages an application with its runtime dependencies. The Pod
provides the execution environment, and the container runtime pulls the image and
starts the process.

The Nginx container runs the Nginx web server. The image tag selects which Nginx
build is used.

### 5. Declarative Resource Management

Declarative management describes the desired end state rather than the exact
commands needed to reach it. The manifest declares a Deployment with one replica,
and Kubernetes works to make the cluster match that declaration.

This is conceptually similar to Terraform, although Terraform provisions
infrastructure while Kubernetes orchestrates workloads.

### 6. Desired State versus Actual State

```text
Manifest        → Desired state
Cluster status  → Actual state
```

Kubernetes controllers continuously compare desired and actual state and take
action to close the gap. This is called reconciliation.

A manifest on disk is only a file. The desired state exists in the cluster after
the manifest is applied and accepted by the API server.

### 7. Kubernetes Reconciliation

Reconciliation is the control loop that drives the cluster towards the declared
state. If a Pod disappears, the ReplicaSet notices the difference and creates a
replacement. If the replica count changes, the controller adjusts the number of
Pods.

Reconciliation is asynchronous. A command returning successfully does not mean
that every dependent object has already reached its target state.

### 8. Deployment Controllers and ReplicaSet Controllers

| Controller | Responsibility |
|---|---|
| Deployment controller | Manages ReplicaSets and rollout behaviour. |
| ReplicaSet controller | Maintains the requested number of matching Pods. |
| Scheduler | Assigns unscheduled Pods to nodes. |
| Kubelet | Ensures assigned Pod containers are running on a node. |

Each controller has a focused responsibility. This separation is a core part of
Kubernetes' design.

### 9. Replica Counts

`spec.replicas: 1` requests one Pod. The Deployment and ReplicaSet work together to
maintain that count.

A replica count of one provides no redundancy. If the node or Pod becomes
unavailable, the application may be interrupted until a replacement is scheduled.
Production workloads often use multiple replicas across nodes or Availability
Zones.

### 10. Pod Templates

A Pod template is embedded in the Deployment and describes how Pods should be
created. It includes the Pod metadata and specification.

Changes to the Pod template can trigger a new rollout. Changes to the Deployment's
replica count, by contrast, scale the existing ReplicaSet.

### 11. Labels and Selectors

Labels are key-value pairs attached to Kubernetes objects. Selectors use labels to
identify a set of objects.

In this manifest:

```yaml
selector:
  matchLabels:
    app: nginx
```

The Deployment selects Pods with the label `app=nginx`. The Pod template applies
the same label:

```yaml
template:
  metadata:
    labels:
      app: nginx
```

If these do not match, the Deployment cannot manage the Pods it creates. The
selector is therefore an operational relationship, not just descriptive metadata.

### 12. Why Selector Labels Must Match Pod Template Labels

The selector defines the set of Pods owned by the Deployment. The Pod template
defines the labels applied to newly created Pods. If the selector does not match
the template labels, the controller cannot associate the created Pods with the
Deployment.

In current Kubernetes API versions, the Deployment selector is immutable after
creation. A selector mistake usually requires creating a replacement Deployment
rather than editing the selector in place.

### 13. Deployment Metadata versus Pod Template Metadata

| Location | Applies to |
|---|---|
| `metadata.name` | The Deployment object. |
| `spec.template.metadata.labels` | Pods created from the template. |

The Deployment name identifies the controller object. The Pod template labels
identify the Pods. They serve different purposes and should not be confused.

### 14. Deployment Specification versus Pod Specification

| Section | Purpose |
|---|---|
| `spec.replicas` | Deployment-level replica count. |
| `spec.selector` | Deployment-level Pod selection. |
| `spec.template.spec` | Pod-level container and runtime configuration. |

The Deployment wraps the Pod specification. The container definition belongs to
the Pod template, not directly to the Deployment's top-level spec.

### 15. Self-Healing and Pod Replacement

A Deployment-managed workload can replace a Pod that is deleted or fails. The
ReplicaSet observes that the actual replica count is below the desired count and
creates a replacement Pod.

This capability was not practically tested in this assignment. It is a property of
the controller design, not something that was demonstrated by deleting a Pod.

Self-healing is not unlimited: it depends on available cluster capacity, a
working image registry, valid configuration and a healthy control plane.

### 16. Horizontal Scaling

Horizontal scaling changes the number of Pod replicas. It can be performed
imperatively or by changing `spec.replicas` in the manifest.

```bash
kubectl scale deployment nginx --replicas=3
```

This command is a reference example and was not executed during the assignment.
Scaling was not tested.

### 17. Rolling Updates

A rolling update gradually replaces Pods from an old ReplicaSet with Pods from a
new ReplicaSet. This can reduce downtime compared with stopping all old Pods at
once.

The Deployment's update strategy controls parameters such as the maximum number of
unavailable Pods and the maximum surge. The default strategy is `RollingUpdate`
for Deployments.

Rolling updates were not performed in this assignment.

### 18. Rollbacks

Kubernetes records Deployment revisions. A rollout can be rolled back to a
previous revision if a new version is unhealthy.

```bash
kubectl rollout undo deployment/nginx
```

This command is a reference example and was not executed during the assignment.
Rollback behaviour was not tested.

### 19. Container Ports

`containerPort: 80` documents that the container is expected to listen on port 80.
It does not:

- Configure Nginx to listen on port 80.
- Open a firewall.
- Publish the Pod to the internet.
- Create a Kubernetes Service.
- Guarantee that the application is ready.

Nginx listens on port 80 by default in the official image, but the declaration is
still descriptive rather than a networking configuration mechanism.

### 20. Why a Service May Be Required

A Pod has an IP address, but Pods are ephemeral and their addresses can change. A
Service provides a stable virtual address and DNS name for a set of Pods selected
by labels.

Without a Service, other workloads cannot reliably address the Nginx Pod by a
stable name, and external clients cannot reach it through a cluster-provided
endpoint. A Service was not created in this assignment, so external HTTP
connectivity was not expected or tested.

### 21. Risks of the `latest` Image Tag

The `latest` tag is mutable. It does not guarantee the newest release and can
point to a different image later. This creates risks:

- Different nodes may run different image versions.
- A redeployment may unexpectedly pull a changed image.
- Rollbacks may not restore the exact previous image.
- Auditing and reproducibility become harder.

Production deployments usually use immutable version tags or image digests and
define an explicit image pull policy.

### 22. Deployments versus Standalone Pods

| Aspect | Standalone Pod | Deployment |
|---|---|---|
| Resource hierarchy | Pod only | Deployment → ReplicaSet → Pod |
| Replica management | Manual | Declarative replica count |
| Pod replacement after deletion | Not automatic | Controller can replace |
| Scaling | Create or delete Pods manually | Change replica count |
| Rolling updates | Not provided | Supported |
| Rollbacks | Not provided | Revision history and rollback |
| Operational suitability | Learning and one-off tasks | Long-running applications |

The comparison describes capabilities. Only creation and readiness verification
were demonstrated in this assignment.

## Pod versus Deployment Comparison

This section compares the standalone HTTPD Pod from
[Kubernetes Day 01](../day-01/README.md) with today's Nginx Deployment.

| Dimension | Day 01 HTTPD Pod | Day 02 Nginx Deployment |
|---|---|---|
| Object created | `Pod` | `Deployment` |
| Controller management | None | Deployment and ReplicaSet |
| Replica count | One Pod | Declared as one replica |
| Replacement after deletion | Not automatic | Controller can reconcile |
| Scaling mechanism | Manual Pod operations | Change `replicas` |
| Rolling update | Not available | Available through Deployment strategy |
| Rollback | Not available | Deployment revision rollback |
| Labels | `app: httpd_app` | `app: nginx` |
| Container image | `httpd:latest` | `nginx:latest` |
| External exposure | No Service | No Service |
| Practical verification | Pod running and ready | Deployment ready and Pod running |

The Day 01 Pod demonstrated the smallest deployable unit. Today's Deployment
introduced the controller layer that makes long-running applications easier to
operate.

The table distinguishes conceptual capabilities from operations actually
demonstrated. Neither assignment tested external HTTP connectivity, scaling,
rolling updates, rollbacks or deliberate Pod deletion.

## Production Considerations

The following are proposed improvements, not features implemented during today's
lab.

### Immutable Image References

Replace `nginx:latest` with a specific version tag or, preferably, an image digest.
This makes deployments reproducible and rollbacks predictable.

### Multiple Replicas

Use more than one replica for availability. Spread replicas across nodes and,
where the cluster supports it, across failure domains.

### Resource Requests and Limits

Define CPU and memory requests and limits so that the scheduler can place Pods
appropriately and so that a single workload cannot consume unbounded node
resources.

### Health Probes

Add liveness, readiness and startup probes. Readiness prevents traffic from being
sent to a container that is not ready; liveness supports recovery from a stuck
process; startup probes protect slow-starting applications.

### A Kubernetes Service

Create a Service to provide stable networking and label-based Pod selection. Use
a load balancer or ingress only when external exposure is required and approved.

### Rolling Update Configuration

Review `maxUnavailable` and `maxSurge` against the application's capacity and
availability requirements. Test rollouts and rollbacks in a non-production
environment.

### Pod Disruption Budgets

Use a Pod Disruption Budget to limit voluntary disruptions during maintenance and
node draining.

### Security Context and Least Privilege

Run containers as a non-root user where possible, drop unnecessary capabilities,
use a read-only root filesystem where appropriate and apply Pod security
standards.

### Namespaces and Labelling

Place workloads in appropriate namespaces and apply consistent labels for
ownership, environment and cost allocation.

### Monitoring and Logging

Collect container logs and metrics. A running Pod does not prove that the
application is serving requests correctly.

### Configuration and Secrets Management

Use ConfigMaps and Secrets for configuration rather than baking values into
images. Manage secret access carefully.

### Supply Chain Security

Scan images for vulnerabilities, verify image signatures where supported and pull
from trusted registries.

## Verification Summary

| Requirement | Result |
|---|---|
| Deployment manifest created | Confirmed |
| Deployment name `nginx` | Confirmed |
| Container image `nginx:latest` | Confirmed in the manifest |
| Replica count | `1` |
| Ready replicas | `1/1` |
| Available replicas | `1` |
| Pod status | `Running` |
| Pod readiness | `1/1` |
| Deployment applied successfully | Confirmed: `deployment.apps/nginx created` |
| External HTTP connectivity | Not tested |
| Scaling | Not tested |
| Rolling update | Not tested |
| Rollback | Not tested |
| Self-healing after deletion | Not tested |
| Live image inspection from the cluster | Not performed |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- A Deployment manages a ReplicaSet, and the ReplicaSet manages Pods.
- Declarative manifests describe the desired state; controllers reconcile actual
  state towards it.
- `spec.selector.matchLabels` must match the Pod template labels.
- Deployment metadata and Pod template metadata describe different objects.
- A `created` response confirms API acceptance, not application readiness.
- `containerPort` is descriptive and does not expose the application.
- A Service is normally required for stable network access to Pods.
- The mutable `latest` tag is risky for reproducible production deployments.
- Deployments provide replica management, rolling updates and rollback
  capabilities, but those operations were not tested in this assignment.

## Skills Acquired

- Kubernetes Deployment creation.
- Declarative YAML manifest authoring.
- Deployment, ReplicaSet and Pod relationship understanding.
- Label selectors and Pod templates.
- `kubectl apply` and workload inspection.
- Replica readiness verification.
- Container image and port specification.
- Rolling update and rollback concepts.
- Kubernetes production hardening awareness.

## Potential CV Achievement

Deployed a containerised Nginx application on a K3s Kubernetes cluster using
declarative YAML manifests, configured label-based Pod selection and replica
management, and verified workload readiness through `kubectl`.

## Related References

- [Kubernetes Fundamentals](../../resources/kubernetes-fundamentals.md)
- [Kubernetes Day 01 — Declarative Pod Creation](../day-01/README.md)
- [Kubernetes Learning Track](../README.md)
- [Linux Day 08 — System-Wide Ansible Installation](../../linux-devops/day-08/README.md)
- [Main Portfolio README](../../README.md)
- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Kubernetes ReplicaSets](https://kubernetes.io/docs/concepts/workloads/controllers/replicaset/)
- [Kubernetes Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Container Images](https://kubernetes.io/docs/concepts/containers/images/)
- [Labels and Selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [kubectl apply](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_apply/)
- [kubectl get](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_get/)
- [K3s Documentation](https://docs.k3s.io/)
