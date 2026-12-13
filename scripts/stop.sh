#!/bin/bash
# Arrete l'application si elle tourne deja (sans erreur au premier deploiement)
systemctl stop helpdesk || true
