# LinkedIn Campaign Reporter

A daily OpenClaw cron job that sends a LinkedIn campaign health report to a Lark (Feishu) user every morning at 9am.

## What It Does

Every day at 9am (your local timezone), this job:

1. **Queries HubSpot** for all LinkedIn-sourced contacts
2. **Section 1 — Stalled campaigns:** Lists any campaigns that haven't generated a lead in the past 7 days
3. **Section 2 — Declining campaigns:** Flags campaigns where lead volume dropped 50%+ comparing the most recent 2 weeks vs the prior 2 weeks (minimum 3 leads in prior period to count)
4. **Sends a Lark message** to the configured recipient

Test/internal accounts (by email domain or company name) are excluded from all counts.

## Requirements

- [OpenClaw](https://openclaw.ai) with the Feishu channel configured
- A [HubSpot Private App](https://developers.hubspot.com/docs/api/private-apps) token with CRM read scopes
- A Feishu/Lark app with **Bot** capability enabled

## Setup

### 1. Copy the env file

```bash
cp .env.example .env
```

Fill in your values:

```
HUBSPOT_ACCESS_TOKEN=pat-na1-xxxxxxxxxxxxxxxxxxxxxxxxxxxx
FEISHU_APP_ID=cli_xxxxxxxxxxxxxxxx
FEISHU_APP_SECRET=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
LARK_RECIPIENT_EMAIL=you@yourcompany.com
REPORT_TIMEZONE=America/Los_Angeles
TEST_EMAIL_DOMAINS=yourinternaldomain.com
TEST_COMPANY_NAMES=YourCompanyName
```

### 2. Install the cron job

```bash
./install.sh
```

This reads your `.env` and registers the cron with your local OpenClaw gateway.

### 3. Test it

```bash
openclaw cron run <job-id>
```

## HubSpot Scopes Required

Your Private App needs at minimum:
- `crm.objects.contacts.read`
- `crm.objects.owners.read`

## Feishu App Requirements

In your Feishu app console ([open.feishu.cn](https://open.feishu.cn)):
- Enable **Bot** capability under Features
- The bot must be added to the target user's DM (or they must have messaged it first)

## Customization

Edit `install.sh` to change:
- Schedule (default: `0 9 * * *`)
- Timezone
- Report thresholds (7-day stall window, 50% decline threshold)
