# Server Setup Script

This Bash script automates the setup of a Debian/Ubuntu server with essential utilities, monitoring tools, web-based administration, and Tailscale for secure tunneling. All services are configured to be **accessible only through Tailscale**.

---

## Features

* Installs essential utilities: `curl`, `wget`, `git`, `nano`, `ufw`, `fail2ban`.
* Configures **Fail2ban** for SSH protection with strict limits.
* Installs and sets up:

  * **Cockpit** (web-based server management, port `9090`)
  * **Netdata** (real-time monitoring, port `19999`)
  * **Webmin** (web-based admin interface, port `10000`)
  * **Tailscale** (secure VPN, restricts service access)
* Configures **UFW firewall**:

  * Denies all incoming traffic by default
  * Allows outgoing connections
  * Allows SSH (port 22)
  * Allows all traffic over Tailscale interface (`tailscale0`)
* Binds web services to Tailscale IP only.

---

## Requirements

* Debian or Ubuntu server
* Root privileges (run with `sudo`)
* A valid **Tailscale auth key**

---

## Usage

1. Clone or download the script to your server.
2. Edit the script and replace the `TAILSCALE_KEY` variable with your Tailscale auth key:

```bash
TAILSCALE_KEY="your-tailscale-auth-key"
```

3. Make the script executable:

```bash
chmod +x setup-server.sh
```

4. Run the script as root or with `sudo`:

```bash
sudo ./setup-server.sh
```

The script will:

* Install all necessary packages
* Configure Fail2ban, UFW, and Tailscale
* Install and configure Cockpit, Netdata, and Webmin to be accessible only via Tailscale

---

## Accessing Services

After the script completes, you can access the services via the Tailscale IP assigned to your server:

* **Webmin:** `http://<TAILSCALE_IP>:10000/`
* **Cockpit:** `http://<TAILSCALE_IP>:9090/`
* **Netdata:** `http://<TAILSCALE_IP>:19999/`

---

## Notes

* The script ensures that `dpkg` locks are handled properly before installing Tailscale.
* All temporary files are stored in `/tmp/setup` and removed after completion.
* Services are automatically enabled and started.

---

## Security

* Fail2ban limits SSH login attempts to 2 retries with a 20-minute ban.
* Firewall allows access to services only through Tailscale network.
* It is recommended **not to expose services directly to the public internet**.

---

## License

This script is provided as-is without warranty. Use at your own risk.
