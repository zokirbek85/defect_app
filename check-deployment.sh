#!/bin/bash

# Quick deployment check script
# Run this on the server to verify everything is working

echo "🔍 Checking Deployment Status for erp.maxdoors.uz"
echo "=================================================="
echo ""

# Check if app directory exists
echo "📁 Checking application directory..."
if [ -d "/var/www/erp.maxdoors.uz" ]; then
    echo "✅ Directory exists: /var/www/erp.maxdoors.uz"
    FILE_COUNT=$(ls -1 /var/www/erp.maxdoors.uz | wc -l)
    echo "   Files/folders: $FILE_COUNT"
else
    echo "❌ Directory not found!"
    exit 1
fi

echo ""

# Check Nginx status
echo "🌐 Checking Nginx..."
if systemctl is-active --quiet nginx; then
    echo "✅ Nginx is running"
else
    echo "❌ Nginx is not running"
    echo "   Run: sudo systemctl start nginx"
fi

echo ""

# Check Nginx config
echo "⚙️  Checking Nginx configuration..."
if [ -f "/etc/nginx/sites-available/erp.maxdoors.uz" ]; then
    echo "✅ Nginx config exists"
    if [ -L "/etc/nginx/sites-enabled/erp.maxdoors.uz" ]; then
        echo "✅ Site is enabled"
    else
        echo "⚠️  Site config not enabled"
        echo "   Run: sudo ln -s /etc/nginx/sites-available/erp.maxdoors.uz /etc/nginx/sites-enabled/"
    fi
else
    echo "❌ Nginx config not found"
    echo "   Config should be at: /etc/nginx/sites-available/erp.maxdoors.uz"
fi

echo ""

# Test Nginx config
echo "🧪 Testing Nginx configuration..."
if sudo nginx -t 2>&1 | grep -q "successful"; then
    echo "✅ Nginx config is valid"
else
    echo "❌ Nginx config has errors"
    sudo nginx -t
fi

echo ""

# Check SSL certificate
echo "🔒 Checking SSL certificate..."
if [ -d "/etc/letsencrypt/live/erp.maxdoors.uz" ]; then
    echo "✅ SSL certificate found"
    CERT_EXPIRY=$(sudo openssl x509 -enddate -noout -in /etc/letsencrypt/live/erp.maxdoors.uz/cert.pem 2>/dev/null | cut -d= -f2)
    if [ -n "$CERT_EXPIRY" ]; then
        echo "   Expires: $CERT_EXPIRY"
    fi
else
    echo "⚠️  SSL certificate not found"
    echo "   Run: sudo certbot --nginx -d erp.maxdoors.uz -d www.erp.maxdoors.uz"
fi

echo ""

# Check DNS
echo "🌍 Checking DNS..."
DNS_IP=$(dig +short erp.maxdoors.uz | tail -1)
if [ -n "$DNS_IP" ]; then
    echo "✅ DNS resolves to: $DNS_IP"
else
    echo "⚠️  DNS not resolving"
fi

echo ""

# Check if site is accessible
echo "🌐 Checking website accessibility..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/ -H "Host: erp.maxdoors.uz" 2>/dev/null)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "301" ] || [ "$HTTP_CODE" = "302" ]; then
    echo "✅ Site is accessible (HTTP $HTTP_CODE)"
else
    echo "⚠️  Site returned HTTP $HTTP_CODE"
fi

echo ""

# Check file permissions
echo "🔐 Checking file permissions..."
OWNER=$(stat -c '%U:%G' /var/www/erp.maxdoors.uz 2>/dev/null)
if [ "$OWNER" = "www-data:www-data" ]; then
    echo "✅ Correct ownership: $OWNER"
else
    echo "⚠️  Ownership is: $OWNER (should be www-data:www-data)"
    echo "   Run: sudo chown -R www-data:www-data /var/www/erp.maxdoors.uz"
fi

echo ""

# Check logs
echo "📋 Recent Nginx errors (last 5):"
if [ -f "/var/log/nginx/erp.maxdoors.uz_error.log" ]; then
    tail -5 /var/log/nginx/erp.maxdoors.uz_error.log 2>/dev/null || echo "   No errors found"
else
    echo "   No error log found"
fi

echo ""
echo "=================================================="
echo "🎯 Deployment Check Complete"
echo ""
echo "🌐 Try accessing your site:"
echo "   http://erp.maxdoors.uz"
echo "   https://erp.maxdoors.uz (if SSL configured)"
echo ""
