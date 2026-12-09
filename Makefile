.PHONY: validate security-check apply wait status smoke delete

validate:
	./scripts/validate.sh

security-check:
	./scripts/security-check.sh

apply:
	kubectl apply -k .

wait:
	kubectl wait --for=condition=Ready agents.api.kagent.dev -n kagent \
		-l app.kubernetes.io/part-of=kagent-hub-spoke --timeout=5m

status:
	kubectl get agents.api.kagent.dev -n kagent \
		-l app.kubernetes.io/part-of=kagent-hub-spoke

smoke: wait
	./scripts/smoke-test.sh

delete:
	kubectl delete -k .

