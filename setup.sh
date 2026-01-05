#!/bin/bash

# Docker Monitoring Stack Setup Script
# This script helps you set up and deploy the monitoring stack

set -e

echo "================================================"
echo "  Docker Monitoring Stack Setup"
echo "================================================"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Error: Docker is not installed"
    echo "Please install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Error: Docker Compose is not installed"
    echo "Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

echo "✅ Docker and Docker Compose are installed"
echo ""

# Check if .env file exists
if [ ! -f .env ]; then
    echo "⚠️  No .env file found. Creating from example.env..."
    cp example.env .env
    echo "✅ Created .env file"
    echo ""
    echo "⚠️  IMPORTANT: Please edit .env and set secure passwords!"
    echo "   Especially change GRAFANA_ADMIN_PASSWORD"
    echo ""
    read -p "Press Enter to continue after editing .env, or Ctrl+C to exit..."
else
    echo "✅ Found existing .env file"
fi

echo ""

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p prometheus
mkdir -p grafana/provisioning/datasources
mkdir -p grafana/provisioning/dashboards

echo "✅ Directories created"
echo ""

# Pull latest images
echo "📦 Pulling latest Docker images..."
docker-compose pull

echo ""
echo "✅ Images pulled successfully"
echo ""

# Start the stack
echo "🚀 Starting monitoring stack..."
docker-compose up -d

echo ""
echo "⏳ Waiting for services to start..."
sleep 10

# Check service status
echo ""
echo "📊 Service Status:"
docker-compose ps

echo ""
echo "================================================"
echo "  Setup Complete!"
echo "================================================"
echo ""
echo "Access your monitoring stack:"
echo ""
echo "  Grafana:         http://localhost:3000"
echo "  Prometheus:      http://localhost:9090"
echo "  Node Exporter:   http://localhost:9100/metrics"
echo "  cAdvisor:        http://localhost:8080"
echo ""
echo "Next steps:"
echo "  1. Log in to Grafana (default: admin/admin)"
echo "  2. Import dashboards:"
echo "     - Node Exporter: Dashboard ID 1860"
echo "     - cAdvisor: Dashboard ID 14282"
echo ""
echo "View logs: docker-compose logs -f"
echo "Stop stack: docker-compose down"
echo ""
echo "For more info, see README.md"
echo "================================================"
