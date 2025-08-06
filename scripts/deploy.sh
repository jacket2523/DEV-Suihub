#!/bin/bash

# SUI Move Project Deployment Script

echo "🚀 Starting SUI Move project deployment..."

# Check if SUI CLI is installed
if ! command -v sui &> /dev/null; then
    echo "❌ SUI CLI not found. Please install it first:"
    echo "cargo install --locked --git https://github.com/MystenLabs/sui.git --branch devnet sui"
    exit 1
fi

# Build the project
echo "📦 Building the project..."
sui move build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
else
    echo "❌ Build failed!"
    exit 1
fi

# Run tests
echo "🧪 Running tests..."
sui move test

if [ $? -eq 0 ]; then
    echo "✅ Tests passed!"
else
    echo "❌ Tests failed!"
    exit 1
fi

# Check if we want to deploy
read -p "Do you want to deploy to testnet? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🌐 Deploying to testnet..."
    sui client publish --gas-budget 10000000
else
    echo "📋 Deployment skipped. You can deploy later with:"
    echo "sui client publish --gas-budget 10000000"
fi

echo "�� Setup complete!" 