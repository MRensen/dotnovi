#!/usr/bin/env bash

# Deploy de database
kubectl apply -f ./psql-deployment.yaml
kubectl apply -f ./psql-service.yaml

# Initialiseer de database

kubectl create configmap dotnovi-db-init --from-file=init.sql=../src/db/init.sql --dry-run=client -o yaml | kubectl apply -f -

# wacht tot de database is gestart

kubectl wait --for=condition=Ready pod -l app=dotnovi-db --timeout=120s
#PODNAME=$(kubectl get pods --no-headers  | grep "dotnovi-db" | awk '{print $1}')
#echo "$PODNAME"
#
#while ! kubectl logs $PODNAME | grep -q 'ready for start up'; do
#  echo "Database pod is nog niet ready..."
#  sleep 2
#done



# Deploy de applicatie
kubectl apply -f ./deployment.yaml
kubectl apply -f ./service.yaml

# Wacht tot de deploy klaar is

kubectl wait --for=condition=Ready pod -l app=dotnovi --timeout=120s
#POD=$(kubectl get pods --no-headers | grep 'dotnovi-backend' | awk 'NR==1 {print $1}')
#
#while [[ "$(kubectl get pod "$POD" -o jsonpath='{.status.phase}')" != "Running" ]]; do
#    echo "Applicatie pod is nog niet ready..."
#    sleep 2
#  done

# Open de port
kubectl port-forward svc/dotnovi-backend 3000:80