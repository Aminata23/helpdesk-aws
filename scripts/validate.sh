#!/bin/bash
# Le deploiement reussit seulement si /health repond (20 essais, 3 s d'intervalle)
for i in $(seq 1 20); do
  curl -fsS http://127.0.0.1/health && exit 0
  sleep 3
done
exit 1
