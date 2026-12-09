# Project guidance

This repository defines a centralized hub-and-spoke agent system for kagent.

- Target the latest stable kagent 1.0.x API: `api.kagent.dev/v1alpha3`.
- Prefer declarative Kubernetes resources and bundled kagent capabilities.
- Keep all worker-to-worker communication disabled. Workers report only to the hub.
- Do not replace `kagent-api` MCP delegation with `tools[].subAgent`; in kagent 1.0.x that field performs a persistent conversation handoff and does not return results to the parent for synthesis.
- Validate manifest changes with `make validate` before applying them.
- Run `make security-check` before every push and resolve every finding.
- Never commit model-provider secrets.

