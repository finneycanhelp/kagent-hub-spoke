# kagent Hub-and-Spoke

A centralized multi-agent architecture built entirely from kagent's declarative resources and bundled runtime capabilities.

The hub owns planning, delegation, result collection, and final synthesis. Spokes are independently runnable kagent Agents, but they cannot call one another or create additional workers.

```text
                         +-------------------+
                         |  research-worker  |
                         +---------^---------+
                                   |
User <-> hub-orchestrator -- invoke_agent --+-- implementation-worker
                                   |
                         +---------v---------+
                         |   review-worker   |
                         +-------------------+
```

## Why this uses MCP instead of `subAgent`

kagent 1.0.x supports `tools[].subAgent`, but that mechanism transfers the conversation to the selected specialist. The parent does not receive the specialist's answer and therefore cannot compare or synthesize several worker results.

This project instead binds the hub to kagent's bundled API through a project-owned
`RemoteMCPServer` named `kagent-api-hub-spoke` and exposes only `invoke_agent`.
The project resource uses the same built-in controller endpoint with a five-minute
timeout, which accommodates local model inference without modifying Helm-managed
kagent resources. Each call creates or continues a worker Session and returns the
worker's response to the hub. This preserves the intended manager-worker topology
while staying inside out-of-the-box kagent functionality.

## Version and cluster assumptions

- kagent CLI and chart: `v1.0.1` (latest stable when this project was created)
- API: `api.kagent.dev/v1alpha3`
- Namespace: `kagent`
- Existing Harness: `kagent-default`
- Existing ModelConfig: `default-model-config`
- Bundled kagent API MCP endpoint, referenced through the project-owned
  `kagent-api-hub-spoke` RemoteMCPServer

Change the referenced Harness or ModelConfig in `manifests/` if your cluster uses different names. Do not put provider credentials in this repository.

## Deploy

Confirm the dependencies exist:

```bash
kubectl get harness,modelconfig,remotemcpserver -n kagent
```

Validate and apply the resources:

```bash
make validate
make apply
make status
```

Then run the smoke test. It creates a new Session on the hub and asks it to consult two spokes:

```bash
make smoke
```

The smoke target first waits up to five minutes for every project Agent to report
`Ready=True`.

The kagent CLI expects the control plane at `http://localhost:8083` by default. If needed, start a port-forward in another terminal:

```bash
kubectl port-forward -n kagent svc/kagent-controller 8083:8083
```

## Pre-push security check

Before every push, review what Git will publish and scan the repository history
for secrets:

```bash
git status --ignored
git diff --cached
git ls-files
gitleaks git --redact .
```

The project provides the equivalent repeatable check:

```bash
make security-check
```

The automated check also runs `gitleaks dir --redact .` so uncommitted and
untracked files are scanned. This matters before the first commit, when there is
no Git history for `gitleaks git` to inspect. The command fails closed when
Gitleaks is unavailable; install it on macOS with `brew install gitleaks`.

Treat every finding as sensitive until reviewed. Do not use an allowlist merely
to make the check pass, and never commit the generated scan reports because they
can contain secret metadata.

## Resource layout

- `manifests/workers.yaml`: three specialist AgentTemplates and their runnable Agents
- `manifests/orchestrator.yaml`: the hub AgentTemplate and Agent
- `manifests/kagent-api.yaml`: project-owned access to the built-in kagent API with a local-inference-friendly timeout
- `scripts/validate.sh`: server-side schema/reference validation without persistence
- `scripts/smoke-test.sh`: end-to-end coordinator invocation
- `scripts/security-check.sh`: pre-push Git review and working-tree/history secret scans

## Current guardrail boundary

Only the hub receives `invoke_agent`; the workers have no agent-delegation tool. The hub prompt restricts delegation to the three declared workers and forbids self-invocation. kagent 1.0.1 does not provide a per-target allowlist on `invoke_agent`, so that final restriction is prompt-enforced rather than an API-level authorization boundary.

