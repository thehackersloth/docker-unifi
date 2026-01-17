# docker-unifi

Run UniFi Network Controller in Docker using Ubuntu and official Ubiquiti packages.

## Features

- Ubuntu 20.04 LTS base
- MongoDB 4.4 (compatible with UniFi)
- OpenJDK 17
- Auto-updates via apt
- Persistent data via host volumes

## Requirements

- Docker 20.10+
- ~1GB RAM minimum (2GB+ recommended)
- ~5GB disk space

## Quick Start

```bash
git clone https://github.com/YOUR_USERNAME/docker-unifi.git
cd docker-unifi
make run
```

Then open `https://localhost:8443` to complete the UniFi setup wizard.

## Usage

```bash
make help          # Show all commands
make run           # Build and run (first time)
make logs          # View logs
make shell         # Container shell
make status        # Check status
make stop          # Stop container
make start         # Start container
make backup        # Create backup
make reset         # Full reset (deletes data!)
```

## Ports

| Port | Protocol | Description |
|------|----------|-------------|
| 8080 | TCP | Device inform |
| 8443 | TCP | Web UI (HTTPS) |
| 8880 | TCP | HTTP portal redirect |
| 8843 | TCP | HTTPS portal redirect |
| 6789 | TCP | Speed test |
| 3478 | UDP | STUN |
| 10001 | UDP | Device discovery |

## Data Persistence

All data stored in `./data/`:

```
data/
├── unifi/    # UniFi application data
├── mongodb/  # Database
└── logs/     # Log files
```

## Device Adoption

For devices to be adopted, they need to reach the controller. Options:

### Option 1: Set Inform URL on devices
Set the inform URL to `http://<host-ip>:8080/inform`

### Option 2: DNS override
Create a DNS entry for `unifi` pointing to your Docker host

### Option 3: Host networking
Edit `docker-compose.yml` and uncomment `network_mode: host`

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `TZ` | `America/New_York` | Timezone |

### Memory Limits

Edit `entrypoint.sh` to adjust Java heap size:
```bash
-Xmx1024M  # Change to desired max memory
```

## Updating

Rebuild the container to get latest UniFi version:

```bash
make clean
make run
```

## Backups

### Create backup
```bash
make backup
```

### Restore from backup
```bash
make reset
tar -xzf ./backups/unifi-backup-YYYYMMDD-HHMMSS.tar.gz
make run
```

## Troubleshooting

### Container won't start

```bash
docker logs unifi-controller
```

### MongoDB issues

```bash
docker exec unifi-controller mongosh --eval "db.adminCommand('ping')"
```

### Reset everything

```bash
make reset
make run
```

## Project Structure

```
docker-unifi/
├── Dockerfile         # Image definition
├── docker-compose.yml # Compose config
├── run.sh             # Launcher script
├── entrypoint.sh      # Container entrypoint
├── Makefile           # Build commands
├── data/              # Persistent data (gitignored)
├── backups/           # Backup files (gitignored)
├── LICENSE
└── README.md
```

## License

MIT License - See [LICENSE](LICENSE)

**Note:** UniFi is a trademark of Ubiquiti Inc. This project is not affiliated with Ubiquiti.

## Contributing

Issues and PRs welcome.
