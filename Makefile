# Build and push Docker image
docker-build:
	docker build -t zone4build/docs:latest .
	docker push zone4build/docs:latest

# Deploy to Kubernetes
deploy:
	kubectl apply -f k8s-deployment.yaml

# Build and deploy
build-deploy: docker-build deploy

# Local development
dev:
	npm start

# Build static site locally
build:
	npm run build

# Serve built site locally
serve:
	npm run serve

# Clean build artifacts
clean:
	rm -rf build .docusaurus

.PHONY: docker-build deploy build-deploy dev build serve clean
