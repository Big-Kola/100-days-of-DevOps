# Kubernetes Day 01 — Declarative Pod Creation

- **Date:** 2 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Kubernetes
- **Day:** 01

## Business Scenario

The Nautilus DevOps team began adopting Kubernetes for application management. As
with any new platform, the first step was to establish a repeatable way to deploy
a simple workload and confirm that the cluster could schedule and run it.

The first assignment required deploying an Apache HTTP Server container inside a
Kubernetes Pod using the existing cluster. The workload was defined in a
declarative manifest so that the deployment could be version-controlled, reviewed
and reapplied.

This is my first practical Kubernetes assignment. The explanations below therefore
assume a beginner-level understanding and build the underlying concepts from the
ground up.

## Task Requirements

| Requirement | Value |
|---|---|
| Resource type | Pod |
| Pod name | `pod-httpd` |
| Container name | `httpd-container` |
| Container image | `httpd:latest` |
| Application label key | `app` |
| Application label value | `httpd_app` |
| Management utility | `kubectl` |
| Implementation method | Declarative YAML manifest |

The existing Kubernetes cluster was already configured and accessible from the
jump host. No new cluster had to be created.

## Task Interpretation

The task asks for a single Pod, not a Deployment, Service or other higher-level
object. A Pod is the smallest deployable unit in Kubernetes and wraps one or more
containers that are scheduled and managed together.

The implementation therefore needed to:

1. Confirm that `kubectl` could reach the cluster.
2. Write a valid Pod manifest with the required name, image, container name and
   label.
3. Submit the manifest to the Kubernetes API.
4. Confirm that the Pod had been accepted and that its container was running.

The requirement was deliberately minimal. No website content, Service, external
exposure or custom image was requested.

## Implementation Environment

| Component | Actual value |
|---|---|
| Management host | `jump-host` |
| User | `thor` |
| `kubectl` client | v1.34.1 |
| Kubernetes server | v1.34.1+k3s1 |
| Kustomize | v5.7.1 |
| Kubernetes distribution | K3s |
| Manifest filename | `pod-httpd.yaml` |

## Implementation

### Step 1 — Verify Kubernetes Connectivity

Before writing any configuration, the client was used to confirm that a cluster
was reachable.

```bash
kubectl version
```

Actual output:

```text
Client Version: v1.34.1
Kustomize Version: v5.7.1
Server Version: v1.34.1+k3s1
```

| Component | Meaning |
|---|---|
| Client Version | The version of the local `kubectl` binary. |
| Kustomize Version | The version of the Kustomize library bundled with `kubectl`. |
| Server Version | The version reported by the Kubernetes API server. |

A successful server version response is important. `kubectl` is only a client: it
cannot create resources unless it can authenticate to and communicate with an API
server. The presence of `Server Version` confirms that the client reached a
working API endpoint.

The `+k3s1` suffix identifies the server as a K3s-based Kubernetes distribution.

Minikube was not required because a working cluster was already available. Minikube
is a tool for creating local single-node clusters; it is not needed when a cluster
already exists and `kubectl` is configured to reach it.

### Step 2 — Create the YAML Manifest

The manifest was created with the Vi editor:

```bash
vi pod-httpd.yaml
```

The final manifest was preserved exactly as implemented:

```yaml
apiVersion: v1
kind: Pod

metadata:
  name: pod-httpd
  labels:
    app: httpd_app

spec:
  containers:
  - name: httpd-container
    image: httpd:latest
```

The optional `ports` section was deliberately omitted. A `containerPort` entry is
descriptive rather than mandatory, and the assignment did not require it.

In Vi, the file was written and saved with the `:wq` command, which writes the
buffer to disk and quits the editor. The blank lines between the top-level
sections are cosmetic and do not affect the parsed structure.

### Step 3 — Verify the Manifest File

The local file was inspected before it was submitted:

```bash
ls -l
```

```bash
cat pod-httpd.yaml
```

The manifest is an ordinary text file on the jump host's local Linux filesystem.
Creating and saving it does not create any Kubernetes resource. It is simply a
description of the desired state that has not yet been sent to the cluster.

This separation is useful: the file can be reviewed, committed to version control
and shared before anyone applies it.

### Step 4 — Apply the Manifest

The manifest was submitted to the cluster:

```bash
kubectl apply -f pod-httpd.yaml
```

Actual output:

```text
pod/pod-httpd created
```

| Component | Purpose |
|---|---|
| `kubectl` | Kubernetes command-line client. |
| `apply` | Submits the desired configuration to the API server. |
| `-f` | Specifies that the configuration comes from a file. |
| `pod-httpd.yaml` | Local manifest filename. |

`kubectl apply` sends the manifest to the API server, which validates it and
records the desired object. A `created` response confirms that the API accepted
the object and that it now exists in the cluster.

This is not the same as confirming that the application is running. Object
creation, scheduling, image retrieval, container start and container readiness are
separate stages that happen asynchronously.

### Step 5 — Verify the Pod

The Pod was inspected:

```bash
kubectl get pod
```

Actual observed output:

```text
NAME        READY   STATUS    RESTARTS   AGE
pod-httpd   1/1     Running   0          24s
```

| Column | Meaning |
|---|---|
| `NAME` | The Kubernetes Pod name. |
| `READY` | Ready containers compared with total containers. |
| `STATUS` | The displayed operational status. |
| `RESTARTS` | The recorded container restart count. |
| `AGE` | Time elapsed since the resource was created. |

A Pod may be `Running` while not all of its containers are ready. In this case the
recorded evidence showed `1/1` ready containers, `Running` status and zero
restarts at the time of inspection. That is a healthy single-container Pod.

The live container name, image and label were not separately queried, although the
successfully applied manifest contained the required values.

### Step 6 — Supplementary Verification Techniques

The following commands are reference techniques rather than commands captured in
the assignment evidence:

```bash
kubectl get pod pod-httpd --show-labels
```

```bash
kubectl describe pod pod-httpd
```

```bash
kubectl get pod pod-httpd -o yaml
```

| Command | What it can reveal |
|---|---|
| `--show-labels` | The labels attached to the Pod. |
| `describe` | Container names and images, events, conditions, volumes and scheduling details. |
| `-o yaml` | The full object as stored by the API, including current status. |

These are useful for confirming that the live object matches the manifest. Their
output is not reproduced here because it was not independently captured.

## Technical Knowledge Acquired

### 1. What Is Kubernetes?

Kubernetes is an open-source container orchestration platform. It accepts a
description of the desired state and works continuously to make the cluster match
that state.

Kubernetes supports:

- Containerised application deployment.
- Workload scheduling onto suitable machines.
- Desired-state management and reconciliation.
- Container lifecycle management.
- Application scaling.
- Networking between workloads.
- Workload recovery through appropriate controllers.

Kubernetes is not a replacement for the operating system or the container
runtime. It coordinates those layers; it does not eliminate them. A node still
runs an operating system, and a container runtime still creates and runs
containers.

### 2. Traditional Servers, Virtual Machines and Containers

Application deployment has evolved through several models:

```text
Traditional server
        ↓
Virtual machines
        ↓
Containers
        ↓
Container orchestration
```

| Technology | Primary role |
|---|---|
| Physical server | Provides hardware resources. |
| Virtual machine | Provides an isolated operating system environment. |
| Container | Provides an isolated application execution environment. |
| Kubernetes | Orchestrates containerised workloads. |

Virtual machines each run their own guest operating system kernel. Containers
generally share the host kernel and isolate the application using operating-system
features. This makes containers lighter and faster to start, but it also means the
host kernel is a shared dependency.

### 3. Why Containers Are Useful

Containers package an application together with its dependencies. This provides:

- Application portability.
- Dependency packaging.
- Consistent execution environments.
- Repeatability.
- Faster application deployment.
- Application isolation.

For example, deploying Apache across many machines by hand requires installing
dependencies, installing Apache, writing configuration and starting the service on
each machine. A container image lets the same prepared environment be retrieved and
started repeatedly with far less manual variation.

### 4. Container Image vs Container

A container image is a packaged blueprint. A container is a running instance
created from that image.

An engineering analogy helps:

- Image: an architectural drawing.
- Container: a building constructed from that drawing.

One image can be used to create many containers. Changing a container does not
change the image, and changing the image does not automatically update containers
that were already created from the previous version.

### 5. Container Image vs Amazon Machine Image

| Container image | Amazon Machine Image |
|---|---|
| Blueprint for a container. | Blueprint for an EC2 virtual machine. |
| Packages application files and dependencies. | Contains the operating system and associated image configuration. |
| Used by container runtimes. | Used to launch EC2 instances. |
| Generally shares the host kernel during execution. | The instance boots its own guest operating system. |

This relates to earlier AWS and Terraform assignments where an AMI defined the
initial state of an EC2 instance. Both are blueprints, but they operate at
different layers and have different isolation models.

### 6. Container Image Registries

A container registry stores and distributes container images. Images are usually
organised into repositories, and a repository can hold multiple tagged versions.

- Docker Hub is a common public registry and the default source for many public
  images.
- Private registries restrict access to images that should not be public.
- A node pulls an image from a registry when it needs to run a container that is
  not already present locally.

The `httpd:latest` reference identifies an Apache HTTP Server image published on a
registry.

### 7. Image Tags and Digests

The reference can be broken down as follows:

```text
httpd:latest
```

| Component | Meaning |
|---|---|
| `httpd` | Image repository name. |
| `latest` | Image tag. |

Tags can represent versions or variants, such as `2.4`, `alpine` or `latest`.
Tags are mutable: the same tag can later point to a different image. The `latest`
tag does not inherently guarantee the newest software release; it is simply a
conventional label.

More reliable approaches include:

- **Version-specific tags** — for example, a fixed version number.
- **Immutable digests** — a content hash that identifies an exact image.
- **Image pull policies** — controlling when a node re-checks the registry.

These support reproducible deployments. The assignment specifically required
`httpd:latest`, regardless of production image-pinning preferences.

### 8. What Is a Pod?

A Pod is the smallest deployable computing unit in Kubernetes. It contains one or
more containers that are scheduled together and share certain resources.

```text
Kubernetes cluster
└── Worker node
    └── Pod
        └── Container
            └── Application
```

Pods provide:

- Scheduling as a unit onto a node.
- Shared networking, including one Pod IP address.
- Shared storage through volumes.
- A shared lifecycle boundary for their containers.

Kubernetes manages Pods rather than treating each container as an independent
top-level workload. This allows closely related containers to be colocated and to
share networking and storage while remaining separately defined.

### 9. Single-Container vs Multi-Container Pods

| Single-container Pod | Multi-container Pod |
|---|---|
| Contains one application container. | Contains multiple closely related containers. |
| Common deployment pattern. | Useful for cooperating container processes. |
| Simpler lifecycle. | Shared networking and coordinated scheduling. |

Unrelated applications are generally better deployed in separate Pods. Containers
within the same Pod can communicate using `localhost`, but they also share a port
namespace. Two containers attempting to bind the same IP address and port can
therefore conflict.

### 10. Apache HTTP Server and HTTPD

HTTP is the application protocol used by web browsers and web servers to exchange
requests and responses. A web server listens for HTTP requests and returns
responses such as web pages or status codes.

Apache HTTP Server is a widely used web server. The `httpd` name refers to the HTTP
daemon, the background process that serves HTTP traffic. The conventional default
port is 80.

HTTPD fits alongside other Linux daemons previously encountered:

| Daemon | Function |
|---|---|
| `sshd` | SSH connections. |
| `crond` | Scheduled tasks. |
| `httpd` | HTTP web serving. |

A daemon cannot continue running when its host machine is powered off. In a
container, the application commonly runs in the foreground as the container's main
process, which keeps the container alive.

### 11. Why Use a Prebuilt HTTPD Image?

Manual deployment and container deployment differ in effort and consistency:

```text
Manual deployment:
Install dependencies → Install Apache → Configure → Start
```

```text
Container deployment:
Retrieve prepared image → Start container
```

A prebuilt image packages the application and its dependencies into a tested
artifact. This improves consistency and repeatability across environments. The
assignment did not require creating a website or building a custom image.

### 12. Kubernetes Architecture

| Component | Responsibility |
|---|---|
| Cluster | A group of machines and the Kubernetes management components. |
| Node | A physical or virtual machine participating in the cluster. |
| Control plane | Manages cluster state and workload decisions. |
| API server | Receives Kubernetes API requests. |
| etcd | Stores Kubernetes state in typical architectures. |
| Scheduler | Selects suitable nodes for unscheduled Pods. |
| Controller manager | Runs controllers that reconcile resource state. |
| Kubelet | Ensures assigned Pod containers are running on a node. |
| Container runtime | Manages container images and execution. |
| `kubectl` | Command-line client for Kubernetes. |

```text
                Control plane
        ┌──────────────────────────┐
        │ API server               │
        │ Scheduler                │
        │ Controller manager       │
        │ etcd (typical)           │
        └────────────┬─────────────┘
                     │
        ┌────────────┴─────────────┐
        │                          │
   Worker node                Worker node
   ┌──────────────┐           ┌──────────────┐
   │ kubelet      │           │ kubelet      │
   │ runtime      │           │ runtime      │
   │ Pod          │           │ Pod          │
   └──────────────┘           └──────────────┘
```

Kubernetes distributions can package these components differently. The lab's exact
internal datastore and node topology were not independently verified; the diagram
is a conceptual representation.

### 13. kubectl vs Minikube vs K3s

| Tool | Responsibility |
|---|---|
| `kubectl` | Communicates with a Kubernetes cluster. |
| Minikube | Creates and manages local Kubernetes clusters. |
| K3s | Lightweight Kubernetes distribution. |
| Kustomize | Customises Kubernetes resource configurations. |

The server version indicated a K3s-based environment. Because a working cluster
already existed, there was no need to create another local cluster with Minikube.

### 14. Kubernetes Pod Creation Workflow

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

The real process is asynchronous and involves ongoing reconciliation between
multiple components. The sequence above is a simplification, not a strict
single-pass pipeline.

### 15. Imperative vs Declarative Management

| Imperative | Declarative |
|---|---|
| Specifies an operation directly. | Describes the desired configuration. |
| Convenient for quick tasks. | Suitable for repeatable deployments. |
| Often uses direct CLI instructions. | Commonly uses manifests. |
| Less convenient for complex version-controlled configurations. | Supports Infrastructure as Code practices. |

The declarative approach was selected because it produces a reviewable,
version-controlled artifact. It relates directly to Terraform, where configuration
files describe the desired infrastructure and the tool works to reach that state.

### 16. Kubernetes Manifest Structure

The four main fields in this manifest are:

| Field | Purpose |
|---|---|
| `apiVersion` | Identifies the API group and version. |
| `kind` | Identifies the resource type. |
| `metadata` | Contains descriptive and identification information. |
| `spec` | Describes the desired resource configuration. |

Kubernetes also exposes a `status` field, which generally records observed state
and is populated by the system rather than by the user.

```text
metadata = Who am I?
spec = How should I operate?
status = How am I currently operating?
```

### 17. API Version and Resource Kind

```yaml
apiVersion: v1
kind: Pod
```

The Pod resource belongs to the core Kubernetes API group, which uses `v1`.
Different resources may use different API groups and versions, such as
`apps/v1` for Deployments. The pair of `apiVersion` and `kind` tells the API
server which resource type is being described.

### 18. Metadata and Labels

```yaml
metadata:
  name: pod-httpd
  labels:
    app: httpd_app
```

Labels are key-value pairs attached to Kubernetes objects. They support:

- Identification.
- Organisation.
- Grouping.
- Filtering.
- Resource selection.
- Service targeting.
- Controller relationships.

A label selector is a query used to match objects by their labels. Controllers and
Services use selectors to establish relationships between objects. No Service or
Deployment was created in this assignment, so those relationships are described
conceptually only.

### 19. Kubernetes Labels vs AWS Tags

Kubernetes labels and AWS tags are similar in that both attach metadata to
resources for organisation and selection. A key difference is that Kubernetes
labels are frequently used by controllers and Services to establish operational
relationships, not merely for reporting or billing. A selector that matches the
wrong Pods can change which workloads a Service routes to.

### 20. Pod Name vs Container Name vs Image Name vs Filename

| Component | Actual value | Responsibility |
|---|---|---|
| Filename | `pod-httpd.yaml` | Identifies the local configuration file. |
| Pod name | `pod-httpd` | Identifies the Kubernetes object. |
| Container name | `httpd-container` | Identifies the container within the Pod. |
| Image | `httpd:latest` | Selects the packaged container software. |
| Label | `app=httpd_app` | Supports identification and selection. |

These identifiers are independent. Changing the local filename does not change the
Pod name; the Pod name is determined by `metadata.name` in the manifest.

### 21. YAML Fundamentals

YAML is a human-readable data serialisation format commonly used for Kubernetes
manifests. It represents structured data using indentation and simple punctuation.

| Concept | Meaning |
|---|---|
| Mapping | A collection of key-value pairs. |
| Sequence | An ordered collection of items. |
| Scalar | An individual value such as a string or number. |
| Colon | Separates a mapping key from its value. |
| Hyphen | Introduces a block-style sequence item. |
| Indentation | Defines hierarchy. |
| Hash | Introduces a comment. |

YAML indentation uses spaces rather than tabs. Tabs can produce parser errors or an
incorrect structure.

### 22. YAML Mappings vs Sequences

A mapping represents key-value pairs:

```yaml
labels:
  app: httpd_app
  environment: development
  team: devops
```

A sequence represents a list of items:

```yaml
containers:
- name: web
  image: httpd:latest
- name: helper
  image: busybox:latest
```

These are supplementary examples, not the deployed manifest.

The `containers` field requires sequence structure even when it contains only one
item. `labels`, by contrast, is a mapping regardless of how many labels are
defined.

```text
Containers → Sequence
Labels → Mapping
```

### 23. Container Naming Rules

- Multiple containers can use the same image.
- Container names must be unique within the same Pod.
- Different Pods may contain containers with identical names.
- Container images and container names serve different purposes.

The container name is an identifier within the Pod; the image determines what
software actually runs inside it.

### 24. YAML Indentation and Hierarchy

```text
Pod manifest
├── apiVersion
├── kind
├── metadata
│   ├── name
│   └── labels
│       └── app
└── spec
    └── containers
        ├── name
        └── image
```

Indentation determines which properties belong to other properties. For example,
`name` and `image` must sit under the container item; if they are indented
incorrectly they may be associated with the wrong field. Incorrect indentation can
produce invalid YAML or a valid but incorrect Kubernetes resource structure.

### 25. Container Ports

The final manifest omitted the optional `containerPort` declaration. Apache can
still listen on port 80 because the application itself determines its actual
listening port. A `containerPort` entry is descriptive metadata that can support
other Kubernetes configuration mechanisms; it does not independently:

- Configure Apache.
- Start an application listener.
- Open a firewall.
- Publish the Pod to the internet.
- Create a Kubernetes Service.

### 26. Kubernetes Networking Fundamentals

Each Pod receives its own IP address and network namespace. Containers within the
same Pod share that network namespace, so they can communicate over `localhost`
and must avoid binding conflicting ports on the same address.

A Service provides a stable network access mechanism for a set of Pods, typically
using a label selector. Creating a Pod does not automatically expose it publicly
over the internet. No Service was created and no HTTP connectivity was tested in
this assignment.

### 27. Desired State vs Observed State

```text
Manifest → Desired state
Kubernetes runtime information → Observed state
```

It is useful to distinguish the stages:

- Writing the manifest.
- Saving the manifest to disk.
- Applying the manifest to the API.
- Creating the API resource.
- Running the containers.
- Verifying workload readiness.

Kubernetes works towards the desired configuration through its management
components. Success at one stage does not automatically prove success at the next.

### 28. Pod Status and Container Readiness

Common Pod phases and displayed statuses include:

- `Pending`.
- `Running`.
- `Succeeded`.
- `Failed`.
- `Unknown`.
- `ContainerCreating`.
- `CrashLoopBackOff`.
- `ImagePullBackOff`.

Some of these are official Pod phases, while others are reasons displayed by
`kubectl` for a container or scheduling condition. The distinction matters when
interpreting output.

| READY | Interpretation |
|---|---|
| `1/1` | One of one containers ready. |
| `2/3` | Two of three containers ready. |
| `0/1` | No ready container out of one. |

`Running` status alone does not prove application readiness or full application
functionality.

### 29. Pod Lifecycle and Failure Behaviour

| Scenario | Expected behaviour |
|---|---|
| User closes management terminal | Pod normally continues running. |
| Main container crashes | May restart according to the restart policy. |
| Standalone Pod is deleted | Not automatically recreated by a workload controller. |
| Worker node powers off | Containers on that node stop. |
| Deployment-managed Pod is lost | The controller can arrange a replacement. |
| All cluster machines power off | Applications cannot continue executing. |

The management client is separate from the cluster. Disconnecting `kubectl` does
not stop the workload, but stopping the underlying infrastructure does.

### 30. Kubernetes and Terraform

| Terraform | Kubernetes |
|---|---|
| Infrastructure provisioning. | Container workload orchestration. |
| HCL configuration. | YAML manifests commonly used. |
| Resource declarations. | Kubernetes API objects. |
| Infrastructure desired state. | Application workload desired state. |
| `terraform apply`. | `kubectl apply`. |

These technologies complement one another. Terraform can provision the cluster and
its supporting infrastructure, while Kubernetes manages the workloads that run on
it.

### 31. Kubernetes in the Wider DevOps Stack

| Technology | Primary responsibility |
|---|---|
| Linux | Operating system and server administration. |
| AWS | Cloud infrastructure. |
| Terraform | Infrastructure provisioning. |
| Ansible | Configuration management and automation. |
| Docker/container tooling | Container image creation and execution. |
| Kubernetes | Container orchestration. |
| Prometheus | Metrics collection and monitoring. |
| Grafana | Metrics visualisation. |

In a modern environment these layers work together: infrastructure is provisioned,
configuration is automated, images are built and stored, Kubernetes schedules the
workloads, and monitoring provides feedback on whether the system is behaving as
intended.

## Verification Summary

| Requirement | Result |
|---|---|
| Kubernetes cluster connectivity | Confirmed |
| Manifest created | Confirmed |
| Required Pod name | Confirmed |
| Required image in manifest | Confirmed |
| Required container name in manifest | Confirmed |
| Required label in manifest | Confirmed |
| Manifest successfully applied | Confirmed |
| Pod status | Running |
| Container readiness | 1/1 |
| Container restarts | 0 |
| Live image/name/label separately queried | Not performed |
| Public HTTP connectivity | Not tested |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- Kubernetes is a container orchestration platform that reconciles actual state
  towards a declared desired state.
- A Pod is the smallest deployable unit and can contain one or more containers.
- A manifest describes the desired object; a file on disk is not a cluster
  resource until it is applied.
- `kubectl apply -f` submits a manifest to the API server.
- A `created` response confirms object creation, not application readiness.
- `READY`, `STATUS`, `RESTARTS` and `AGE` each describe different aspects of Pod
  health and history.
- Labels are key-value pairs used for identification and selection.
- Containers are a YAML sequence; labels are a YAML mapping.
- The `containerPort` field is descriptive and does not publish an application.
- A standalone Pod is not automatically recreated if it is deleted.
- Declarative manifests support version control and repeatable deployments.

## Skills Acquired

- Kubernetes fundamentals.
- Cluster architecture awareness.
- Container orchestration concepts.
- Pod creation.
- YAML manifests.
- Declarative workload deployment.
- Kubernetes metadata and labels.
- YAML mappings and sequences.
- Container image references.
- `kubectl` fundamentals.
- Pod lifecycle inspection.
- Container readiness verification.

## Potential CV Achievement

Deployed an Apache HTTP Server workload to Kubernetes using declarative YAML
manifests, configuring application metadata, image references and container
specifications while validating Pod readiness and operational status.

## Related References

- [Kubernetes Fundamentals](../../resources/kubernetes-fundamentals.md)
- [Kubernetes Learning Track](../README.md)
- [Linux Day 08 — System-Wide Ansible Installation](../../linux-devops/day-08/README.md)
- [AWS Day 08 — Enable EC2 Stop Protection](../../aws/day-08/README.md)
- [Main Portfolio README](../../README.md)
- [Kubernetes Pods documentation](https://kubernetes.io/docs/concepts/workloads/pods/)
