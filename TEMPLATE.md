# osTicket Helpdesk - Railway Template

## Template Metadata

- **Name**: osTicket Helpdesk
- **Category**: Support / Helpdesk
- **Version**: 1.18.4
- **Last Updated**: 2026-08-25

## Services

### osTicket Web
- **Image**: `hlhd/osticket:v1.18.4`
- **Port**: 8080
- **Healthcheck**: `/scp/login.php`
- **Resources**: 512MB RAM, shared CPU

### MariaDB Database
- **Image**: `mariadb:11.4`
- **Port**: 3306
- **Volume**: `/var/lib/mysql` (1GB)
- **Resources**: 512MB RAM, shared CPU

### Cron Sidecar
- **Build**: `./cron`
- **Schedule**: Every 5 minutes
- **Resources**: 128MB RAM, shared CPU

## Environment Variables

### Required (User must set)
- `INSTALL_NAME` - Helpdesk name
- `INSTALL_EMAIL` - System email
- `ADMIN_USER` - Admin username
- `ADMIN_PASS` - Admin password
- `ADMIN_EMAIL` - Admin email

### Auto-configured (Reference variables)
- `DB_HOST` - References MariaDB service
- `DB_PORT` - References MariaDB service
- `DB_NAME` - References MariaDB service
- `DB_USER` - References MariaDB service
- `DB_PASS` - References MariaDB service

### Optional
- `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM`, `SMTP_TLS`
- `TZ`, `PHP_MEMORY_LIMIT`, `PHP_UPLOAD_MAX_SIZE`

## Deployment Notes

1. First deployment takes 2-5 minutes (database initialization)
2. Default admin login: `ostadmin` / (ADMIN_PASS value)
3. Admin panel URL: `<service-url>/scp/`
4. Customer portal: `<service-url>/`
