#!/bin/bash

# Server setup script for erp.maxdoors.uz
# Run this script on your server (45.138.159.195) as root or with sudo

set -e

echo "🚀 Setting up server for erp.maxdoors.uz..."

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

DOMAIN="erp.maxdoors.uz"
APP_DIR="/var/www/erp.maxdoors.uz"
EMAIL="admin@maxdoors.uz"  # SSL sertifikat uchun email

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ Please run as root or with sudo${NC}"
    exit 1
fi

# Step 1: Update system
echo -e "${YELLOW}📦 Updating system packages...${NC}"
apt update && apt upgrade -y

# Step 2: Install Nginx
echo -e "${YELLOW}🔧 Installing Nginx...${NC}"
apt install -y nginx

# Enable and start Nginx
systemctl enable nginx
systemctl start nginx

echo -e "${GREEN}✅ Nginx installed and started${NC}"

# Step 3: Install Certbot for SSL
echo -e "${YELLOW}🔒 Installing Certbot for SSL...${NC}"
apt install -y certbot python3-certbot-nginx

echo -e "${GREEN}✅ Certbot installed${NC}"

# Step 4: Create app directory
echo -e "${YELLOW}📁 Creating application directory...${NC}"
mkdir -p ${APP_DIR}
chown -R www-data:www-data ${APP_DIR}
chmod -R 755 ${APP_DIR}

echo -e "${GREEN}✅ Directory created: ${APP_DIR}${NC}"

# Step 5: Configure firewall
echo -e "${YELLOW}🔥 Configuring firewall...${NC}"
if command -v ufw &> /dev/null; then
    ufw allow 'Nginx Full'
    ufw allow OpenSSH
    echo "y" | ufw enable
    echo -e "${GREEN}✅ Firewall configured${NC}"
else
    echo -e "${YELLOW}⚠️  UFW not installed, skipping firewall configuration${NC}"
fi

# Step 6: Create Nginx configuration
echo -e "${YELLOW}⚙️  Creating Nginx configuration...${NC}"

# Temporary HTTP-only config for initial setup
cat > /etc/nginx/sites-available/erp.maxdoors.uz << 'EOF'
server {
    listen 80;
    listen [::]:80;
    server_name erp.maxdoors.uz www.erp.maxdoors.uz;

    root /var/www/erp.maxdoors.uz;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    access_log /var/log/nginx/erp.maxdoors.uz_access.log;
    error_log /var/log/nginx/erp.maxdoors.uz_error.log;
}
EOF

# Enable the site
ln -sf /etc/nginx/sites-available/erp.maxdoors.uz /etc/nginx/sites-enabled/

# Remove default site if exists
rm -f /etc/nginx/sites-enabled/default

# Test Nginx configuration
nginx -t

# Reload Nginx
systemctl reload nginx

echo -e "${GREEN}✅ Nginx configuration created and loaded${NC}"

# Step 7: Check DNS
echo -e "${YELLOW}🌐 Checking DNS configuration...${NC}"
DNS_IP=$(dig +short ${DOMAIN} | tail -1)

if [ -z "$DNS_IP" ]; then
    echo -e "${RED}❌ DNS not configured!${NC}"
    echo -e "${YELLOW}Please configure your DNS:${NC}"
    echo "  Type: A Record"
    echo "  Name: erp"
    echo "  Value: $(curl -s ifconfig.me)"
    echo "  TTL: 3600"
    echo ""
    echo -e "${YELLOW}After DNS is configured, run:${NC}"
    echo "  sudo certbot --nginx -d erp.maxdoors.uz -d www.erp.maxdoors.uz"
else
    echo -e "${GREEN}✅ DNS configured: ${DOMAIN} -> ${DNS_IP}${NC}"

    # Step 8: Obtain SSL certificate
    echo -e "${YELLOW}🔒 Obtaining SSL certificate...${NC}"
    echo -e "${YELLOW}Note: Make sure DNS is propagated before proceeding${NC}"
    read -p "Continue with SSL setup? (y/n) " -n 1 -r
    echo

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        certbot --nginx -d erp.maxdoors.uz -d www.erp.maxdoors.uz --non-interactive --agree-tos --email ${EMAIL} --redirect

        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ SSL certificate obtained and configured${NC}"
        else
            echo -e "${RED}❌ SSL certificate failed${NC}"
            echo -e "${YELLOW}You can run it manually later:${NC}"
            echo "  sudo certbot --nginx -d erp.maxdoors.uz -d www.erp.maxdoors.uz"
        fi
    fi
fi

# Step 9: Setup auto-renewal for SSL
echo -e "${YELLOW}🔄 Setting up SSL auto-renewal...${NC}"
systemctl enable certbot.timer
systemctl start certbot.timer

echo -e "${GREEN}✅ SSL auto-renewal configured${NC}"

# Step 10: Create backup directory
echo -e "${YELLOW}💾 Creating backup directory...${NC}"
mkdir -p /var/www/backups
chown -R www-data:www-data /var/www/backups

echo -e "${GREEN}✅ Backup directory created${NC}"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  🎉 Server setup completed!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Deploy your Flutter app using deploy.sh script"
echo "2. Check site: http://${DOMAIN}"
echo "3. If SSL configured: https://${DOMAIN}"
echo ""
echo -e "${YELLOW}Useful commands:${NC}"
echo "  Check Nginx status: systemctl status nginx"
echo "  Reload Nginx: systemctl reload nginx"
echo "  View logs: tail -f /var/log/nginx/erp.maxdoors.uz_error.log"
echo "  Renew SSL manually: certbot renew"
echo ""
