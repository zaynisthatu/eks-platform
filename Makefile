.PHONY: test up addons gitops destroy
test:
	terraform -chdir=infra init -backend=false && terraform -chdir=infra test
up:
	terraform -chdir=infra init && terraform -chdir=infra apply
addons:
	aws eks update-kubeconfig --name platform
	terraform -chdir=addons init && terraform -chdir=addons apply
gitops:
	kubectl apply -f gitops/root-app.yaml
destroy:
	-kubectl delete ns shop --wait=true
	terraform -chdir=addons destroy
	terraform -chdir=infra destroy
