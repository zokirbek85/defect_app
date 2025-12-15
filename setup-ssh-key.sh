#!/bin/bash

# SSH key setup script for passwordless deployment
# This script creates an SSH key and copies it to the server

SERVER_IP="45.138.159.195"
SERVER_USER="root"

echo "🔐 SSH Key Setup for Deployment"
echo "================================"
echo ""

# Check if SSH key already exists
if [ -f "$HOME/.ssh/id_rsa" ] || [ -f "$HOME/.ssh/id_ed25519" ]; then
    echo "✅ SSH key already exists"
    echo ""
    read -p "Do you want to use the existing key? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Creating new key..."
        ssh-keygen -t ed25519 -C "deployment-key"
    fi
else
    echo "Creating new SSH key..."
    ssh-keygen -t ed25519 -C "deployment-key"
fi

echo ""
echo "📤 Copying SSH key to server..."
ssh-copy-id ${SERVER_USER}@${SERVER_IP}

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ SSH key configured successfully!"
    echo ""
    echo "Testing connection..."
    ssh ${SERVER_USER}@${SERVER_IP} "echo '✅ Connection successful!'"
    echo ""
    echo "🎉 You can now deploy without entering a password!"
    echo "Run: ./quick-deploy.sh"
else
    echo ""
    echo "❌ Failed to copy SSH key"
    echo "You can manually copy the key:"
    echo "  cat ~/.ssh/id_ed25519.pub | ssh ${SERVER_USER}@${SERVER_IP} 'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'"
fi
