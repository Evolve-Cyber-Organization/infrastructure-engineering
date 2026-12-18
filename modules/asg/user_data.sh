#!/bin/bash
# Installs WordPress on Amazon Linux 2023 and connects it to the RDS database.
set -euo pipefail

dnf install -y httpd php php-mysqlnd php-fpm php-gd php-mbstring php-xml
systemctl enable --now httpd php-fpm

# Download WordPress
curl -sL https://wordpress.org/latest.tar.gz | tar -xz -C /tmp
cp -r /tmp/wordpress/* /var/www/html/
cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php

# Read the database password from Secrets Manager (RDS created it)
SECRET=$(aws secretsmanager get-secret-value --region "${region}" \
  --secret-id "${db_secret}" --query SecretString --output text)

# Put the database settings into wp-config.php
SECRET="$SECRET" python3 - <<'PY'
import json, os
s = json.loads(os.environ["SECRET"])
php = lambda v: v.replace("\\", "\\\\").replace("'", "\\'")
path = "/var/www/html/wp-config.php"
c = open(path).read()
c = c.replace("database_name_here", "wordpress")
c = c.replace("username_here", php(s["username"]))
c = c.replace("password_here", php(s["password"]))
c = c.replace("'localhost'", "'${db_host}'")
open(path, "w").write(c)
PY

chown -R apache:apache /var/www/html
systemctl restart httpd
