#!/bin/bash
set -euo pipefail
REGION=eu-north-1
cd /opt/helpdesk

# 1. Dependances Python dans un environnement virtuel
if [ ! -d venv ]; then python3 -m venv venv; fi
venv/bin/pip install --quiet -r requirements.txt

# 2. Secrets recuperes depuis SSM Parameter Store (jamais dans Git)
mkdir -p /etc/helpdesk
DB=$(aws ssm get-parameter --region "$REGION" --name /helpdesk/DATABASE_URL --with-decryption --query Parameter.Value --output text)
SK=$(aws ssm get-parameter --region "$REGION" --name /helpdesk/SECRET_KEY --with-decryption --query Parameter.Value --output text)
umask 077
printf 'SECRET_KEY=%s\nDATABASE_URL=%s\n' "$SK" "$DB" > /etc/helpdesk/helpdesk.env
chown root:root /etc/helpdesk/helpdesk.env
chmod 600 /etc/helpdesk/helpdesk.env

# 3. Creation des tables (sans effet si elles existent deja)
set -a; . /etc/helpdesk/helpdesk.env; set +a
venv/bin/python init_db.py

# 4. Fichiers de service systemd et Nginx
cp deploy/helpdesk.service /etc/systemd/system/helpdesk.service
cp deploy/nginx-helpdesk.conf /etc/nginx/conf.d/helpdesk.conf
chown -R ec2-user:ec2-user /opt/helpdesk
