# Kubernetes and Container Fundamentals

A cumulative reference for Kubernetes, containers, YAML and workload manifests.
Detailed implementations remain in the assignment READMEs.

## Containers and Images

A container packages an application with its dependencies into an isolated
execution environment. Containers generally share the host kernel, while virtual
machines run their own guest operating system kernel.

| Technology | Primary role |
|---|---|
| Physical server | Provides hardware resources. |
| Virtual machine | Provides an isolated operating system environment. |
| Container | Provides an isolated application execution environment. |
| Kubernetes | Orchestrates containerised workloads. |

An **image** is a packaged blueprint. A **container** is a running instance created
from an image. One image can produce many containers.

A container image is similar in purpose to an Amazon Machine Image, but operates at
a different layer: an AMI boots a virtual machine with its own operating system,
while a container image packages an application and generally shares the host
kernel.

### Registries, tags and digests

A container registry stores and distributes images. Images are organised into
repositories, and a repository can hold multiple tags.

```text
httpd:latest
```

| Component | Meaning |
|---|---|
| `httpd` | Image repository name. |
| `latest` | Image tag. |

Tags are mutable and may later point to a different image. The `latest` tag does
not guarantee the newest release. Immutable digests identify an exact image and
support reproducible deployments. Image pull policies control when a node checks
the registry.

## Kubernetes Architecture

| Component | Responsibility |
|---|---|
| Cluster | A group of machines and Kubernetes management components. |
| Node | A physical or virtual machine participating in the cluster. |
| Control plane | Manages cluster state and workload decisions. |
| API server | Receives Kubernetes API requests. |
| etcd | Stores Kubernetes state in typical architectures. |
| Scheduler | Selects suitable nodes for unscheduled Pods. |
| Controller manager | Runs controllers that reconcile resource state. |
| Kubelet | Ensures assigned Pod containers are running on a node. |
| Container runtime | Manages container images and execution. |
| `kubectl` | Command-line client for Kubernetes. |

Kubernetes distributions package these components differently. K3s is a
lightweight distribution; Minikube creates local clusters; `kubectl` only
communicates with a cluster and does not itself create one.

## Pods

A Pod is the smallest deployable unit in Kubernetes. It contains one or more
containers that are scheduled together and share networking and optionally storage.

```text
Kubernetes cluster
└── Worker node
    └── Pod
        └── Container
            └── Application
```

| Single-container Pod | Multi-container Pod |
|---|---|
| Contains one application container. | Contains multiple closely related containers. |
| Common deployment pattern. | Useful for cooperating processes. |
| Simpler lifecycle. | Shared networking and coordinated scheduling. |

Containers within a Pod share a network namespace and can communicate over
`localhost`, but they also share a port namespace. Unrelated applications are
generally better deployed in separate Pods.

## Deployments and ReplicaSets

A Deployment is a controller-managed workload resource for replicated
applications. It declares the desired replica count and a Pod template, and it
manages one or more ReplicaSets.

```text
Deployment
    ↓
ReplicaSet
    ↓
Pod
    ↓
Container
```

| Layer | Responsibility |
|---|---|
| Deployment | Desired replicas, Pod template, update strategy and revision history. |
| ReplicaSet | Maintains the requested number of matching Pods. |
| Pod | Smallest deployable unit; hosts the container. |
| Container | Runs the application process. |

The Deployment does not create Pods directly. It creates a ReplicaSet, and the
ReplicaSet creates the Pods. This extra layer enables controlled rolling updates:
a new ReplicaSet can be created while the old one is scaled down.

### Selectors and Pod templates

A Deployment uses `spec.selector.matchLabels` to identify the Pods it manages. The
labels in `spec.template.metadata.labels` are applied to the Pods created from the
template.

The selector and the template labels must match. If they do not, the controller
cannot associate the created Pods with the Deployment, and the API may reject the
manifest. In current API versions the Deployment selector is immutable after
creation.

| Field | Applies to |
|---|---|
| `metadata.name` | The Deployment object. |
| `spec.replicas` | The Deployment's desired replica count. |
| `spec.selector` | The Deployment's Pod selection rule. |
| `spec.template.metadata.labels` | Pods created from the template. |
| `spec.template.spec` | Pod and container configuration. |

### Scaling, rolling updates and rollbacks

- Changing `spec.replicas` scales the number of Pods.
- A rolling update gradually replaces Pods from an old ReplicaSet with Pods from a
  new ReplicaSet, reducing downtime.
- A rollback returns the Deployment to a previous revision.
- These are capabilities of the Deployment controller. They should not be claimed
  as tested unless the operations were actually performed.

### Self-healing

A ReplicaSet can replace a Pod that is deleted or fails, provided the cluster has
capacity, the image can be pulled and the configuration is valid. A standalone Pod
is not automatically recreated by a controller.

### Image tag risks

The `latest` tag is mutable and does not guarantee the newest release. A
redeployment may pull a different image, different nodes may run different
versions and rollbacks may not restore the exact previous image. Production
deployments usually use immutable version tags or image digests.

## Manifests and YAML

Kubernetes resources are commonly described in YAML manifests.

| Field | Purpose |
|---|---|
| `apiVersion` | Identifies the API group and version. |
| `kind` | Identifies the resource type. |
| `metadata` | Contains identification and descriptive information. |
| `spec` | Describes the desired configuration. |
| `status` | Records observed state, generally populated by Kubernetes. |

```text
metadata = Who am I?
spec = How should I operate?
status = How am I currently operating?
```

### YAML mappings and sequences

| Concept | Meaning |
|---|---|
| Mapping | A collection of key-value pairs. |
| Sequence | An ordered collection of items. |
| Scalar | An individual value such as a string or number. |
| Colon | Separates a mapping key from its value. |
| Hyphen | Introduces a block-style sequence item. |
| Indentation | Defines hierarchy. |
| Hash | Introduces a comment. |

YAML indentation uses spaces, not tabs.

```yaml
labels:
  app: httpd_app
```

```yaml
containers:
- name: web
  image: httpd:latest
```

Labels are a mapping regardless of how many keys they contain. Containers are a
sequence even when there is only one item.

### Labels and selectors

Labels are key-value pairs attached to Kubernetes objects. They support
identification, organisation, grouping, filtering and selection.

Controllers and Services use label selectors to establish relationships between
objects. A selector that matches the wrong Pods can change which workloads a
Service routes to. Kubernetes labels are therefore operational metadata, not merely
descriptive tags.

### Container ports

A `containerPort` entry is descriptive. It does not configure the application,
start a listener, open a firewall, publish the Pod to the internet or create a
Service. The application determines its actual listening port.

## Desired State and Reconciliation

```text
Manifest → Desired state
Kubernetes runtime information → Observed state
```

Submitting a manifest creates an API object. Scheduling, image retrieval,
container start and readiness are separate asynchronous stages. A `created`
response or a `Running` status does not prove that the application is fully ready.

```text
User writes YAML manifest
           ↓
kubectl submits API request
           ↓
API server validates and records resource
           ↓
Scheduler selects suitable node
           ↓
Kubelet observes assigned Pod
           ↓
Container runtime retrieves image
           ↓
Container starts
           ↓
Pod state becomes observable
```

## Pod Status and Readiness

Common phases and displayed statuses include `Pending`, `Running`, `Succeeded`,
`Failed`, `Unknown`, `ContainerCreating`, `CrashLoopBackOff` and
`ImagePullBackOff`. Some are official Pod phases; others are reasons displayed by
`kubectl` for a container or scheduling condition.

| READY | Interpretation |
|---|---|
| `1/1` | One of one containers ready. |
| `2/3` | Two of three containers ready. |
| `0/1` | No ready container out of one. |

`Running` status alone does not prove application readiness or functionality.

## Imperative vs Declarative Management

| Imperative | Declarative |
|---|---|
| Specifies an operation directly. | Describes the desired configuration. |
| Convenient for quick tasks. | Suitable for repeatable deployments. |
| Often uses direct CLI instructions. | Commonly uses manifests. |
| Less convenient for complex version-controlled configurations. | Supports Infrastructure as Code practices. |

Declarative manifests can be reviewed, version-controlled and reapplied. This is
conceptually similar to Terraform, although Terraform provisions infrastructure
while Kubernetes orchestrates workloads.

## Kubernetes Networking

- Each Pod receives its own IP address and network namespace.
- Containers within a Pod share that namespace and can use `localhost`.
- Container ports must not conflict within the same Pod.
- A Service provides a stable network access mechanism for a set of Pods, usually
  selected by labels.
- Creating a Pod does not automatically expose it publicly over the internet.
- Connectivity should be tested rather than assumed.

## Related Assignments

- [Kubernetes Day 01 — Declarative Pod Creation](../kubernetes/day-01/README.md)
- [Kubernetes Day 02 — Create an Nginx Deployment](../kubernetes/day-02/README.md)
- [AWS Day 06 — EC2 Instance Provisioning](../aws/day-06/README.md)
- [Terraform Day 07 — EC2 Provisioning with an RSA Key Pair](../terraform/day-07/README.md)
