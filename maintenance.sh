#!/bin/bash

# Docker Monitoring Stack Maintenance Script
# Provides common maintenance operations

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

show_menu() {
    echo ""
    echo "================================================"
    echo "  Docker Monitoring Stack - Maintenance"
    echo "================================================"
    echo ""
    echo "1)  Start stack"
    echo "2)  Stop stack"
    echo "3)  Restart stack"
    echo "4)  View status"
    echo "5)  View logs (all services)"
    echo "6)  View logs (specific service)"
    echo "7)  Update images"
    echo "8)  Backup Prometheus data"
    echo "9)  Clean up (remove stopped containers)"
    echo "10) Reset everything (WARNING: deletes all data)"
    echo "11) Check disk usage"
    echo "12) Reload Prometheus config"
    echo "0)  Exit"
    echo ""
    read -p "Select an option: " choice
    echo ""
    handle_choice "$choice"
}

handle_choice() {
    case $1 in
        1)
            echo -e "${BLUE}Starting stack...${NC}"
            docker-compose up -d
            echo -e "${GREEN}✅ Stack started${NC}"
            ;;
        2)
            echo -e "${BLUE}Stopping stack...${NC}"
            docker-compose down
            echo -e "${GREEN}✅ Stack stopped${NC}"
            ;;
        3)
            echo -e "${BLUE}Restarting stack...${NC}"
            docker-compose restart
            echo -e "${GREEN}✅ Stack restarted${NC}"
            ;;
        4)
            echo -e "${BLUE}Service Status:${NC}"
            docker-compose ps
            ;;
        5)
            echo -e "${BLUE}Showing logs (Ctrl+C to exit)...${NC}"
            docker-compose logs -f
            ;;
        6)
            echo "Available services: prometheus, grafana, node-exporter, cadvisor"
            read -p "Enter service name: " service
            echo -e "${BLUE}Showing logs for $service (Ctrl+C to exit)...${NC}"
            docker-compose logs -f "$service"
            ;;
        7)
            echo -e "${BLUE}Pulling latest images...${NC}"
            docker-compose pull
            echo -e "${YELLOW}Images updated. Run 'Restart stack' to apply changes.${NC}"
            ;;
        8)
            backup_prometheus
            ;;
        9)
            echo -e "${BLUE}Cleaning up...${NC}"
            docker system prune -f
            echo -e "${GREEN}✅ Cleanup complete${NC}"
            ;;
        10)
            reset_everything
            ;;
        11)
            check_disk_usage
            ;;
        12)
            reload_prometheus
            ;;
        0)
            echo -e "${GREEN}Goodbye!${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option${NC}"
            ;;
    esac

    read -p "Press Enter to continue..."
    show_menu
}

backup_prometheus() {
    echo -e "${BLUE}Creating Prometheus backup...${NC}"
    BACKUP_DIR="./backups"
    mkdir -p "$BACKUP_DIR"
    BACKUP_FILE="$BACKUP_DIR/prometheus-backup-$(date +%Y%m%d-%H%M%S).tar.gz"

    echo "Stopping Prometheus..."
    docker-compose stop prometheus

    echo "Creating backup..."
    docker run --rm \
        -v monitor-stack_prometheus_data:/data \
        -v "$(pwd)/$BACKUP_DIR:/backup" \
        alpine tar czf "/backup/$(basename $BACKUP_FILE)" -C /data .

    echo "Starting Prometheus..."
    docker-compose start prometheus

    echo -e "${GREEN}✅ Backup created: $BACKUP_FILE${NC}"
}

reset_everything() {
    echo -e "${RED}⚠️  WARNING: This will delete ALL data including:${NC}"
    echo "  - All Prometheus metrics"
    echo "  - All Grafana dashboards and settings"
    echo "  - All Docker volumes"
    echo ""
    read -p "Are you sure? Type 'yes' to confirm: " confirm

    if [ "$confirm" == "yes" ]; then
        echo -e "${BLUE}Removing everything...${NC}"
        docker-compose down -v
        echo -e "${GREEN}✅ Everything removed${NC}"
    else
        echo -e "${YELLOW}Cancelled${NC}"
    fi
}

check_disk_usage() {
    echo -e "${BLUE}Disk Usage:${NC}"
    echo ""
    echo "Docker volumes:"
    docker volume ls | grep "prometheus\|grafana"
    echo ""
    docker system df -v | grep "prometheus\|grafana" || true
    echo ""
    echo "Local directories:"
    du -sh prometheus/ grafana/ 2>/dev/null || true
}

reload_prometheus() {
    echo -e "${BLUE}Reloading Prometheus configuration...${NC}"

    # Check if prometheus is running
    if ! docker ps | grep -q prometheus; then
        echo -e "${RED}❌ Prometheus is not running${NC}"
        return 1
    fi

    # Reload config
    curl -X POST http://localhost:9090/-/reload 2>/dev/null

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Prometheus configuration reloaded${NC}"
    else
        echo -e "${YELLOW}⚠️  Could not reload via API. Restarting container...${NC}"
        docker-compose restart prometheus
    fi
}

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Error: docker-compose is not installed${NC}"
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "docker-compose.yml" ]; then
    echo -e "${RED}❌ Error: docker-compose.yml not found${NC}"
    echo "Please run this script from the monitor-stack directory"
    exit 1
fi

# Show menu
show_menu
