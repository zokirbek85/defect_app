#!/bin/bash

# Deployment script for erp.maxdoors.uz
# Server IP: 45.138.159.195

set -e

echo "🚀 Starting deployment to erp.maxdoors.uz..."

# Configuration
SERVER_IP="45.138.159.195"
SERVER_USER="root"  # O'zingizning foydalanuvchi nomingizni kiriting
DOMAIN="erp.maxdoors.uz"
APP_DIR="/var/www/erp.maxdoors.uz"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Step 1: Build Flutter web app
echo -e "${YELLOW}📦 Building Flutter web app...${NC}"
flutter clean
flutter pub get
flutter build web --release

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Build successful!${NC}"
else
    echo -e "${RED}❌ Build failed!${NC}"
    exit 1
fi

# Step 2: Create deployment package
echo -e "${YELLOW}📂 Creating deployment package...${NC}"
cd build/web
tar -czf ../../defect_app_web.tar.gz .
cd ../..

echo -e "${GREEN}✅ Package created: defect_app_web.tar.gz${NC}"

# Step 3: Upload to server
echo -e "${YELLOW}📤 Uploading to server...${NC}"
scp defect_app_web.tar.gz ${SERVER_USER}@${SERVER_IP}:/tmp/

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Upload successful!${NC}"
else
    echo -e "${RED}❌ Upload failed!${NC}"
    exit 1
fi

# Step 4: Deploy on server
echo -e "${YELLOW}🔧 Deploying on server...${NC}"
ssh ${SERVER_USER}@${SERVER_IP} << 'ENDSSH'
    # Create app directory if not exists
    sudo mkdir -p /var/www/erp.maxdoors.uz

    # Backup existing files if any
    if [ -d "/var/www/erp.maxdoors.uz" ] && [ "$(ls -A /var/www/erp.maxdoors.uz)" ]; then
        echo "📦 Creating backup..."
        sudo tar -czf /var/www/backup_$(date +%Y%m%d_%H%M%S).tar.gz -C /var/www/erp.maxdoors.uz .
    fi

    # Clear old files
    sudo rm -rf /var/www/erp.maxdoors.uz/*

    # Extract new files
    sudo tar -xzf /tmp/defect_app_web.tar.gz -C /var/www/erp.maxdoors.uz/

    # Set permissions
    sudo chown -R www-data:www-data /var/www/erp.maxdoors.uz
    sudo chmod -R 755 /var/www/erp.maxdoors.uz

    # Clean up
    rm /tmp/defect_app_web.tar.gz

    echo "✅ Files deployed successfully!"
ENDSSH

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Deployment successful!${NC}"
else
    echo -e "${RED}❌ Deployment failed!${NC}"
    exit 1
fi

# Step 5: Reload Nginx
echo -e "${YELLOW}🔄 Reloading Nginx...${NC}"
ssh ${SERVER_USER}@${SERVER_IP} "sudo systemctl reload nginx"

echo -e "${GREEN}✅ Nginx reloaded!${NC}"

# Clean up local files
rm defect_app_web.tar.gz

echo ""
echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"
echo -e "${GREEN}🌐 Your app is now live at: https://${DOMAIN}${NC}"
echo ""
