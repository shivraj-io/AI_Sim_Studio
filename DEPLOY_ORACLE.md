# Deploy AI Sim Studio on Oracle Cloud

Use an Ubuntu 24.04 Ampere A1 VM with at least 2 OCPUs, 12 GB RAM, and enough persistent disk for rendered video. Point a domain A record at its public IP. Open TCP 80 and 443 in the OCI subnet security list or NSG and in the VM firewall.

Install Docker Engine and the Compose plugin. Copy this repository to the VM. Create `.env` containing at least:

```dotenv
STUDIO_DOMAIN=studio.example.com
PUBLIC_BASE_URL=https://studio.example.com
ADMIN_USERNAME=admin
ADMIN_PASSWORD_HASH=<bcrypt or argon2 hash>
JWT_SECRET=<long random secret>
STUDIO_MASTER_KEY=<Fernet key>
POSTGRES_DB=studio
POSTGRES_USER=studio
POSTGRES_PASSWORD=<database password>
STUDIO_DATABASE_URL=postgresql://studio:<URL-encoded database password>@postgres:5432/studio
GEMINI_API_KEY=<optional first key>
```

Generate the password hash with `python3 -c "import bcrypt; print(bcrypt.hashpw(input('Password: ').encode(), bcrypt.gensalt()).decode())"`. Generate the encryption key with `python3 -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"`. Generate JWT_SECRET with `openssl rand -hex 32`. Keep `.env` outside version control and back up the master key separately; losing it makes encrypted keys unreadable.

Run `docker compose up -d --build`, then open `https://studio.example.com`. Check `docker compose logs -f studio caddy` and `curl https://studio.example.com/api/health`. Caddy obtains the TLS certificate once DNS and both inbound ports are working. OCI Ubuntu images may have host iptables rules even when the VCN allows traffic; inspect and persist an appropriate INPUT accept rule for TCP 80 and 443 with your system firewall tooling.

The container volumes persist episodes, exports, approved videos, mixed audio, and PostgreSQL data. Back these up before upgrades. `STUDIO_DATABASE_URL` must match the PostgreSQL credentials; URL-encode special characters in the password. YouTube and Instagram credentials are optional at startup.
