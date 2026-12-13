#!/bin/bash

set -e
cd "$(dirname "$0")"

echo "===== Starting Minikube ====="
minikube start --driver=docker --cpus=4 --memory=3072
kubectl config use-context minikube

echo "===== Building Webapp Image ====="
if [ ! -f target/helloworld-0.0.1-SNAPSHOT.jar ]; then
    ./mvnw -B -ntp clean package -DskipTests
fi
minikube image build -t helloworld:1.0 .

echo "===== Applying ConfigMap ====="
kubectl apply -f mysql-configmap.yaml

echo "===== Applying Persistent Storage ====="
kubectl apply -f pv.yaml
kubectl apply -f pvc.yaml

echo "===== Creating Services ====="
kubectl apply -f service.yaml

echo "===== Deploying MySQL ====="
kubectl apply -f mysql-deployment.yaml
kubectl rollout status deployment/mysql --timeout=300s

echo "===== Deploying Jenkins ====="
kubectl apply -f jenkins-deployment.yaml
kubectl rollout status deployment/jenkins --timeout=300s

echo "===== Deploying Nexus ====="
kubectl apply -f nexus-deployment.yaml
kubectl rollout status deployment/nexus --timeout=300s

echo "===== Deploying Webapp ====="
kubectl apply -f webapp-deployment.yaml
kubectl rollout status deployment/webapp --timeout=300s

echo "===== Checking ConfigMaps ====="
kubectl get configmaps

echo "===== Checking Deployments ====="
kubectl get deployments

echo "===== Checking Services ====="
kubectl get services

echo "===== Checking Persistent Storage ====="
kubectl get pv
kubectl get pvc

echo "===== Checking Pods ====="
kubectl get pods

echo "===== Deployment Completed Successfully ====="