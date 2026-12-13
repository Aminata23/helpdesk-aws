#!/bin/bash
set -e
systemctl daemon-reload
systemctl enable helpdesk nginx
systemctl restart helpdesk
systemctl restart nginx
