#!/bin/bash

# Quick deployment script with SSH key authentication
# Usage: ./quick-deploy.sh

set -e

# Configuration
SERVER_IP="45.138.159.195"
SERVER_USER="root"
DOMAIN="erp.maxdoors.uz"
APP_DIR="/var/www/erp.maxdoors.uz"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

clear
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Quick Deploy - erp.maxdoors.uz${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter not found!${NC}"
    echo -e "${YELLOW}Please install Flutter first: https://flutter.dev${NC}"
    exit 1
fi

# Step 1: Clean and build
echo -e "${YELLOW}[1/5] Building Flutter web app...${NC}"
flutter clean > /dev/null 2>&1
flutter pub get > /dev/null 2>&1
flutter build web --release

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Build successful${NC}"
else
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi

# Step 2: Create archive
echo -e "${YELLOW}[2/5] Creating deployment package...${NC}"
cd build/web
tar -czf ../../app.tar.gz .
cd ../..
FILE_SIZE=$(du -h app.tar.gz | cut -f1)
echo -e "${GREEN}✅ Package created (${FILE_SIZE})${NC}"

# Step 3: Upload
echo -e "${YELLOW}[3/5] Uploading to server...${NC}"
scp -o StrictHostKeyChecking=no -o ConnectTimeout=10 app.tar.gz ${SERVER_USER}@${SERVER_IP}:/tmp/ 2>&1 | grep -v "Warning"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Upload complete${NC}"
else
    echo -e "${RED}❌ Upload failed${NC}"
    echo -e "${YELLOW}Check SSH connection: ssh ${SERVER_USER}@${SERVER_IP}${NC}"
    exit 1
fi

# Step 4: Deploy on server
echo -e "${YELLOW}[4/5] Deploying on server...${NC}"
ssh -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} bash << 'ENDSSH'
    # Backup
    if [ -d "/var/www/erp.maxdoors.uz" ] && [ "$(ls -A /var/www/erp.maxdoors.uz)" ]; then
        BACKUP_FILE="/var/www/backup_$(date +%Y%m%d_%H%M%S).tar.gz"
        sudo tar -czf $BACKUP_FILE -C /var/www/erp.maxdoors.uz . 2>/dev/null
        echo "  📦 Backup: $BACKUP_FILE"
    fi

    # Deploy
    sudo mkdir -p /var/www/erp.maxdoors.uz
    sudo rm -rf /var/www/erp.maxdoors.uz/*
    sudo tar -xzf /tmp/app.tar.gz -C /var/www/erp.maxdoors.uz/
    sudo chown -R www-data:www-data /var/www/erp.maxdoors.uz
    sudo chmod -R 755 /var/www/erp.maxdoors.uz
    rm /tmp/app.tar.gz
ENDSSH

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Deployment successful${NC}"
else
    echo -e "${RED}❌ Deployment failed${NC}"
    exit 1
fi

# Step 5: Reload Nginx
echo -e "${YELLOW}[5/5] Reloading web server...${NC}"
ssh ${SERVER_USER}@${SERVER_IP} "sudo systemctl reload nginx" 2>&1 | grep -v "Warning"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Server reloaded${NC}"
else
    echo -e "${YELLOW}⚠️  Manual reload may be needed: sudo systemctl reload nginx${NC}"
fi

# Cleanup
rm app.tar.gz

# Final message
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}🎉 Deployment Complete!${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${GREEN}🌐 Live at:${NC}"
echo -e "   HTTP:  http://${DOMAIN}"
echo -e "   HTTPS: https://${DOMAIN}"
echo ""
echo -e "${YELLOW}📊 Deployment Info:${NC}"
echo -e "   Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo -e "   Server: ${SERVER_IP}"
echo -e "   Path: ${APP_DIR}"
echo ""
