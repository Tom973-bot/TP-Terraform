#!/bin/bash
apt-get update
apt-get install -y apache2
echo "<h1>Serveur Terraform Operationnel</h1>" > /var/www/html/index.html