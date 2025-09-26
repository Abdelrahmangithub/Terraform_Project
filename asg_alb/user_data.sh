#!/bin/bash
apt update -y
apt install nginx -y

# Create a simple HTML file to verify the setup 
# /usr/share/nginx/index.html is the default path for nginx on Amazon Linux and CentOS
# For Ubuntu, it's /var/www/html/index.html

mkdir -p /var/www/html
echo "Hello, World from $(hostname -f)" > /var/www/html/index.html
echo "<h1>Deployed via Terraform</h1>" >> /var/www/html/index.html

systemctl enable nginx
systemctl start nginx


