# osTicket Helpdesk - Railway Template

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/template/osticket)

## What is osTicket?

**osTicket** is a widely-used, open-source support ticket system. It seamlessly routes inquiries created via email, phone and web-based forms into a simple, easy-to-use online support center. With over 10,000+ organizations worldwide, it's one of the most popular helpdesk solutions available.

### Key Features
- **Email integration** - Automatically convert emails into tickets
- **Customer portal** - Self-service for end users
- **Agent panel** - Powerful ticket management for support staff
- **Custom fields** - Tailor the system to your needs
- **Rich text editor** - For ticket responses and articles
- **Reports & statistics** - Track performance metrics
- **Custom workflows** - Automate ticket routing and escalation
- **Plugins** - LDAP, OAuth, Slack, Teams integrations available

## What's Included

| Service | Image | Description |
|---------|-------|-------------|
| **osTicket Web** | `hlhd/osticket:v1.18.4` | Main application with PHP 8.3 + Nginx |
| **MariaDB** | `mariadb:11.4` | Database backend with persistent storage |
| **Cron Sidecar** | Custom Alpine | Background task processor for email fetching |

## Estimated Cost

Runs within Railway's **Hobby plan** (~$5/month credit included):

| Service | Resources | Est. Cost |
|---------|-----------|-----------|
| osTicket Web | 512MB RAM, shared CPU | ~$1-2/month |
| MariaDB | 512MB RAM, 1GB volume | ~$1-2/month |
| Cron Sidecar | 128MB RAM, shared CPU | ~$0.50/month |
| **Total** | | **~$3-5/month** |

> Fits within Railway's free Hobby credit for most usage levels.

## Quick Deploy

### Option 1: One-Click Template (Recommended)
1. Click the **Deploy on Railway** button above
2. Fill in the required variables (pre-filled with safe defaults)
3. Wait 2-5 minutes for first deployment
4. Access your helpdesk at the generated URL

### Option 2: Manual Setup
1. Create a new Railway project
2. Add a **MySQL** database service (from "Add → Database")
3. Add a new service and deploy this repository
4. Configure environment variables (see below)
5. Attach a volume to MariaDB at `/var/lib/mysql`

## Post-Deployment Steps

### Step 1: Access Admin Panel

Navigate to: `https://<your-generated-url>.up.railway.app/scp/`

**Default credentials:**
- **Username:** `ostadmin`
- **Password:** The `ADMIN_PASS` value you set during deployment

### Step 2: Find Your Cron Key (Important!)

The cron sidecar needs a cron key to authenticate with osTicket:

1. Login to the admin panel
2. Go to **Admin Panel → Manage → API → API Keys**
3. You'll see a cron key listed (or create one)
4. Copy the key and add it as `CRON_KEY` environment variable in Railway

### Step 3: Configure Email (Recommended)

To receive tickets via email:

1. Go to **Admin Panel → Manage → Emails**
2. Click **New Email Address**
3. Configure IMAP/POP3 for incoming mail
4. Configure SMTP for outgoing mail
5. Set SMTP environment variables in Railway if needed

### Step 4: Configure Helpdesk Settings

1. Go to **Admin Panel → Manage → Settings**
2. Set your helpdesk name, URL, and preferences
3. Configure ticket priorities and statuses
4. Set up departments and staff accounts

## Environment Variables

### Required Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `INSTALL_NAME` | Your helpdesk name | `Acme Support` |
| `INSTALL_EMAIL` | System email address | `support@acme.com` |
| `ADMIN_USER` | Admin username | `admin` |
| `ADMIN_PASS` | Admin password | `SecureP@ss123!` |
| `ADMIN_EMAIL` | Admin email | `admin@acme.com` |

### Database Variables (Auto-configured)

When you add a MySQL database in Railway, these are auto-provisioned:

| osTicket Variable | Maps To |
|-------------------|---------|
| `DB_HOST` | `${{MySQL.MYSQLHOST}}` |
| `DB_PORT` | `${{MySQL.MYSQLPORT}}` |
| `DB_NAME` | `${{MySQL.MYSQLDATABASE}}` |
| `DB_USER` | `${{MySQL.MYSQLUSER}}` |
| `DB_PASS` | `${{MySQL.MYSQLPASSWORD}}` |

### Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `SMTP_HOST` | SMTP server host | (empty) |
| `SMTP_PORT` | SMTP port | `587` |
| `SMTP_USER` | SMTP username | (empty) |
| `SMTP_PASSWORD` | SMTP password | (empty) |
| `SMTP_FROM` | From email address | (empty) |
| `SMTP_TLS` | Enable TLS | `1` |
| `TZ` | Timezone | `UTC` |
| `PHP_MEMORY_LIMIT` | PHP memory limit | `256M` |
| `PHP_UPLOAD_MAX_SIZE` | Max upload size | `25M` |
| `CRON_KEY` | API key for cron jobs | (empty) |

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                    Railway                          │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────────┐         ┌──────────────┐         │
│  │   osTicket   │ ◄─────► │   MariaDB    │         │
│  │   (Web)      │  MySQL  │   (Database) │         │
│  │   Port 8080  │  3306   │   Port 3306  │         │
│  └──────┬───────┘         └──────────────┘         │
│         │                    ▲                      │
│         │                    │ Persistent Volume    │
│  ┌──────▼───────┐            │                      │
│  │   Cron       │            │                      │
│  │   (Sidecar)  │            │                      │
│  │   Every 5min │            │                      │
│  └──────────────┘            │                      │
│                              │                      │
└─────────────────────────────────────────────────────┘
```

## Troubleshooting

### "Database connection failed"
- Ensure MariaDB service is healthy (check Railway logs)
- Verify all DB_* environment variables are set
- Check that the database service is running

### First deployment takes 2-5 minutes
osTicket needs to initialize the database schema on first boot. This is normal.

### "Permission denied" errors
- The osTicket container runs as non-root (uid 1000)
- This is normal and expected for security

### Cron not executing
- Verify `CRON_KEY` is set in environment variables
- Check cron sidecar logs for connection errors
- Ensure `OSTICKET_URL` points to the correct internal URL

### Email not working
- Configure SMTP in Admin Panel → Manage → Emails
- Ensure SMTP credentials are correct
- Check Railway logs for SMTP connection errors

### Slow initial load
- First deployment builds the database (2-5 min)
- Subsequent deployments are faster
- Healthcheck ensures service is ready before traffic switches

## Upgrading

osTicket upgrades should be done through the admin panel:
1. Go to **Admin Panel → Manage → Upgrade**
2. Follow the upgrade wizard
3. **Backup your database before upgrading**

## Security Notes

- Change the default admin password immediately
- Use strong, unique passwords for all services
- Enable SSL/TLS for your custom domain
- Regular database backups are recommended
- Keep osTicket updated to the latest version

## Links

- [osTicket Official Website](https://osticket.com/)
- [osTicket Documentation](https://docs.osticket.com/)
- [osTicket GitHub](https://github.com/osTicket/osTicket)
- [Railway Documentation](https://docs.railway.com/)

## License

osTicket is released under the [GNU General Public License v2](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html).
This template wrapper is released under the MIT License.
