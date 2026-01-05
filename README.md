# Docker Monitoring Stack

A complete, production-ready monitoring stack for Docker environments using Prometheus, Grafana, Node Exporter, and cAdvisor.

## Overview

This monitoring stack provides comprehensive metrics collection and visualization for your Docker host and containers:

- **Prometheus**: Time-series database for metrics collection and storage
- **Grafana**: Powerful visualization and dashboarding platform
- **Node Exporter**: Host system metrics (CPU, memory, disk, network, temperature)
- **cAdvisor**: Container-level resource usage and performance metrics

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                     Docker Host                         │
│                                                         │
│  ┌──────────────┐    ┌──────────────┐                 │
│  │ Node Exporter│    │   cAdvisor   │                 │
│  │   :9100      │    │    :8080     │                 │
│  │(host network)│    │(host network)│                 │
│  └──────┬───────┘    └──────┬───────┘                 │
│         │                   │                          │
│         │    Scrapes        │                          │
│         └────────┬──────────┘                          │
│                  │                                      │
│         ┌────────▼────────┐                            │
│         │   Prometheus    │                            │
│         │     :9090       │                            │
│         │  (monitoring)   │                            │
│         └────────┬────────┘                            │
│                  │                                      │
│                  │ Data Source                          │
│                  │                                      │
│         ┌────────▼────────┐                            │
│         │    Grafana      │                            │
│         │     :3000       │                            │
│         │  (monitoring)   │                            │
│         └─────────────────┘                            │
└─────────────────────────────────────────────────────────┘
```

## Features

- **Host Monitoring**: CPU, memory, disk, network, filesystem, and hardware temperature metrics
- **Container Monitoring**: Per-container CPU, memory, network, and disk I/O metrics
- **Data Persistence**: Named volumes for Prometheus and Grafana data
- **Security**: Configurable credentials via environment variables
- **Production Ready**: Proper user permissions, restart policies, and resource isolation
- **Easy Setup**: Single command deployment with Docker Compose

## Prerequisites

- Docker Engine 20.10+ or later
- Docker Compose 1.29+ or later
- At least 2GB of available RAM
- At least 10GB of available disk space for metrics storage

## Quick Start

### 1. Clone or Download

```bash
cd /path/to/monitor-stack
```

### 2. Configure Environment Variables

Copy the example environment file and customize it:

```bash
cp example.env .env
```

Edit `.env` and set your values:

```env
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=your_secure_password_here
PROMETHEUS_RETENTION=15d
TZ=America/New_York
```

**IMPORTANT**: Change the default Grafana password before deploying to production!

### 3. Deploy the Stack

```bash
docker-compose up -d
```

### 4. Verify Services

Check that all services are running:

```bash
docker-compose ps
```

You should see all 4 services in the "Up" state.

## Accessing Services

### Grafana Dashboard

- **URL**: http://localhost:3000
- **Default Username**: `admin` (or your custom value from `.env`)
- **Default Password**: `admin` (or your custom value from `.env`)

### Prometheus Web UI

- **URL**: http://localhost:9090
- **Use Cases**: Query metrics, check targets, view alerts

### Node Exporter Metrics

- **URL**: http://localhost:9100/metrics
- **Note**: Raw metrics endpoint (for debugging)

### cAdvisor Web UI

- **URL**: http://localhost:8080
- **Use Cases**: View container metrics, inspect resource usage

## Setting Up Grafana Dashboards

After logging into Grafana, follow these steps to set up pre-built dashboards:

### 1. Add Prometheus Data Source

1. Navigate to **Configuration** → **Data Sources**
2. Click **Add data source**
3. Select **Prometheus**
4. Configure:
   - **URL**: `http://prometheus:9090`
   - **Access**: Server (default)
5. Click **Save & Test**

### 2. Import Dashboards

#### Node Exporter Dashboard (Host Metrics)

1. Go to **Dashboards** → **Import**
2. Enter Dashboard ID: **1860**
3. Click **Load**
4. Select your Prometheus data source
5. Click **Import**

**Dashboard Features**:
- CPU usage and load average
- Memory and swap usage
- Disk space and I/O
- Network traffic
- System uptime
- Hardware temperature (if hwmon sensors available)

#### cAdvisor Dashboard (Container Metrics)

1. Go to **Dashboards** → **Import**
2. Enter Dashboard ID: **14282**
3. Click **Load**
4. Select your Prometheus data source
5. Click **Import**

**Dashboard Features**:
- Per-container CPU usage
- Per-container memory usage
- Container network I/O
- Container filesystem usage
- Container count and status

### Alternative Dashboard Options

If the above dashboards don't meet your needs, try these alternatives:

- **Node Exporter Full**: Dashboard ID `1860` or `11074`
- **Docker Monitoring**: Dashboard ID `893` or `179`
- **cAdvisor Prometheus**: Dashboard ID `19792` or `14282`

Browse more at: https://grafana.com/grafana/dashboards/

## Configuration

### Prometheus Configuration

Edit [prometheus/prometheus.yml](prometheus/prometheus.yml) to:
- Adjust scrape intervals
- Add new scrape targets
- Configure alerting rules
- Modify metric relabeling

After changes, reload Prometheus:

```bash
docker-compose restart prometheus
```

Or use the hot-reload endpoint:

```bash
curl -X POST http://localhost:9090/-/reload
```

### Grafana Configuration

Grafana configuration can be customized via:
- Environment variables in [docker-compose.yml](docker-compose.yml)
- Provisioning files in `grafana/provisioning/` (optional)

### Data Retention

Prometheus data retention is controlled by the `PROMETHEUS_RETENTION` environment variable:

```env
PROMETHEUS_RETENTION=15d  # Keep 15 days of data
PROMETHEUS_RETENTION=4w   # Keep 4 weeks of data
PROMETHEUS_RETENTION=1y   # Keep 1 year of data
```

Adjust based on your storage capacity and monitoring needs.

## Management Commands

### Start the Stack

```bash
docker-compose up -d
```

### Stop the Stack

```bash
docker-compose down
```

### View Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f prometheus
docker-compose logs -f grafana
docker-compose logs -f node-exporter
docker-compose logs -f cadvisor
```

### Restart Services

```bash
# All services
docker-compose restart

# Specific service
docker-compose restart prometheus
```

### Update Images

```bash
docker-compose pull
docker-compose up -d
```

### Remove Everything (including volumes)

```bash
docker-compose down -v
```

**WARNING**: This will delete all Prometheus metrics and Grafana dashboards!

## Troubleshooting

### Services Not Starting

Check logs for errors:

```bash
docker-compose logs
```

### Prometheus Targets Down

1. Access Prometheus at http://localhost:9090/targets
2. Check which targets are down
3. Verify network connectivity:

```bash
docker exec -it prometheus ping node-exporter
```

### Node Exporter Not Accessible

Node Exporter uses host network mode. Verify it's running:

```bash
docker ps | grep node-exporter
curl http://localhost:9100/metrics
```

### cAdvisor Permission Issues

cAdvisor requires privileged mode to access container metrics. Ensure your Docker host allows privileged containers.

### Temperature Monitoring Not Working

Temperature monitoring requires hwmon sensors. Check if your system has them:

```bash
ls /sys/class/hwmon/
```

If empty, your hardware may not expose temperature sensors to the OS.

### Grafana Dashboard Blank

1. Verify Prometheus data source is configured correctly
2. Check that Prometheus is scraping metrics:
   - Go to http://localhost:9090/targets
   - Ensure all targets are "UP"
3. Verify time range in Grafana (top-right corner)
4. Check Grafana logs: `docker-compose logs grafana`

## Security Considerations

### Production Deployment

1. **Change Default Passwords**: Update `GRAFANA_ADMIN_PASSWORD` in `.env`
2. **Use HTTPS**: Put Grafana behind a reverse proxy (Nginx, Traefik) with TLS
3. **Restrict Access**: Use firewall rules to limit access to monitoring ports
4. **Enable Authentication**: Configure Prometheus with basic auth if exposed
5. **Regular Updates**: Keep all images up to date with security patches

### Firewall Configuration

If using a firewall, allow these ports:

```bash
# Grafana
sudo ufw allow 3000/tcp

# Prometheus (optional - restrict to internal network)
sudo ufw allow from 192.168.1.0/24 to any port 9090

# Node Exporter (optional - only if accessing externally)
sudo ufw allow from 192.168.1.0/24 to any port 9100
```

## Performance Tuning

### Resource Limits

Add resource limits in [docker-compose.yml](docker-compose.yml):

```yaml
services:
  prometheus:
    # ... existing config ...
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G
```

### Prometheus Optimization

For high-volume environments:

1. Increase `scrape_interval` in [prometheus/prometheus.yml](prometheus/prometheus.yml)
2. Use metric relabeling to drop unnecessary metrics
3. Adjust `storage.tsdb.retention.time` based on needs
4. Enable remote write to external storage for long-term retention

## Backup and Restore

### Backup Grafana Dashboards

```bash
# Export all dashboards
docker exec grafana grafana-cli admin export-dashboards /var/lib/grafana/dashboards
docker cp grafana:/var/lib/grafana/dashboards ./grafana-backup/
```

### Backup Prometheus Data

```bash
# Stop Prometheus
docker-compose stop prometheus

# Create backup
docker run --rm -v prometheus_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/prometheus-backup-$(date +%Y%m%d).tar.gz /data

# Start Prometheus
docker-compose start prometheus
```

### Restore from Backup

```bash
# Stop services
docker-compose down

# Restore volume
docker run --rm -v prometheus_data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/prometheus-backup-YYYYMMDD.tar.gz -C /

# Start services
docker-compose up -d
```

## Monitoring Best Practices

1. **Set Up Alerts**: Configure Prometheus alerting rules for critical metrics
2. **Dashboard Organization**: Create folders in Grafana to organize dashboards
3. **Regular Reviews**: Review and optimize dashboard queries for performance
4. **Document Custom Metrics**: Keep track of custom metrics and their purpose
5. **Test Backups**: Regularly test your backup and restore procedures

## Advanced Configuration

### Adding Custom Exporters

To add more exporters (e.g., MySQL exporter, Redis exporter):

1. Add the exporter service to [docker-compose.yml](docker-compose.yml)
2. Add scrape config to [prometheus/prometheus.yml](prometheus/prometheus.yml)
3. Restart the stack: `docker-compose up -d`

### Grafana Provisioning

Create provisioning files for automated setup:

```bash
mkdir -p grafana/provisioning/datasources
mkdir -p grafana/provisioning/dashboards
```

Add datasource YAML and dashboard JSON files to auto-configure Grafana on startup.

### Remote Storage

For long-term metrics storage, configure Prometheus remote write:

```yaml
remote_write:
  - url: "https://your-remote-storage/api/v1/write"
    basic_auth:
      username: "user"
      password: "pass"
```

## Support and Contributing

### Getting Help

- Check the [Troubleshooting](#troubleshooting) section
- Review logs: `docker-compose logs`
- Prometheus documentation: https://prometheus.io/docs/
- Grafana documentation: https://grafana.com/docs/

### Useful Resources

- [Prometheus Configuration](https://prometheus.io/docs/prometheus/latest/configuration/configuration/)
- [Grafana Dashboard Gallery](https://grafana.com/grafana/dashboards/)
- [Node Exporter Metrics](https://github.com/prometheus/node_exporter)
- [cAdvisor Metrics](https://github.com/google/cadvisor)

## License

This monitoring stack uses open-source components:
- Prometheus: Apache 2.0 License
- Grafana: AGPL-3.0 License
- Node Exporter: Apache 2.0 License
- cAdvisor: Apache 2.0 License

## Changelog

### Version 1.0.0
- Initial release with Prometheus, Grafana, Node Exporter, and cAdvisor
- Production-ready configuration
- Comprehensive documentation
