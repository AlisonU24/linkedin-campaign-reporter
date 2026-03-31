#!/bin/bash
set -e

# Load .env
if [ ! -f .env ]; then
  echo "Error: .env not found. Copy .env.example to .env and fill in your values."
  exit 1
fi
source .env

# Validate required vars
required_vars=(HUBSPOT_ACCESS_TOKEN FEISHU_APP_ID FEISHU_APP_SECRET LARK_RECIPIENT_EMAIL)
for var in "${required_vars[@]}"; do
  if [ -z "${!var}" ]; then
    echo "Error: $var is not set in .env"
    exit 1
  fi
done

TIMEZONE="${REPORT_TIMEZONE:-America/Los_Angeles}"
TEST_DOMAINS="${TEST_EMAIL_DOMAINS:-}"
TEST_COMPANIES="${TEST_COMPANY_NAMES:-}"

MESSAGE="Run the daily LinkedIn campaign health report and send it to ${LARK_RECIPIENT_EMAIL} via Lark (Feishu).

HubSpot token: ${HUBSPOT_ACCESS_TOKEN}
Feishu app_id: ${FEISHU_APP_ID}
Feishu app_secret: ${FEISHU_APP_SECRET}
Feishu API base: https://open.feishu.cn

Steps:

1. Get a Feishu tenant_access_token via POST https://open.feishu.cn/open-apis/auth/v3/tenant_access_token/internal with {app_id, app_secret}.

2. EXCLUDE all leads where:
   - Email domain matches any of: ${TEST_DOMAINS}
   - Company name (case-insensitive) contains any of: ${TEST_COMPANIES}
   Apply this filter to all contact results before any counting.

3. SECTION 1 - Campaigns with no leads in the past 7 days:
   - Query HubSpot contacts where hs_analytics_source_data_1 CONTAINS_TOKEN 'linkedin', created in past 90 days.
   - After fetching, filter out test accounts (see step 2).
   - Group by hs_analytics_source_data_2 (campaign name). Find campaigns whose most recent non-test lead is older than 7 days.
   - Sort by most recently active first.

4. SECTION 2 - Campaigns with declining traffic:
   - For campaigns with leads in the past 30 days, compare lead count in most recent 2 weeks vs 2 weeks prior (excluding test accounts).
   - Flag campaigns where leads dropped 50% or more (only if at least 3 leads in the earlier 2-week period).
   - Sort by biggest percentage drop first.

5. Format with emoji headers and today's date in the title. Send as Lark text message:
   POST https://open.feishu.cn/open-apis/im/v1/messages?receive_id_type=email
   Body: {receive_id: '${LARK_RECIPIENT_EMAIL}', msg_type: 'text', content: JSON.stringify({text: <report>})}
   Authorization: Bearer <tenant_access_token>

Keep the report concise and actionable."

echo "Installing LinkedIn Campaign Reporter cron job..."

openclaw cron add \
  --name "Daily LinkedIn Campaign Report" \
  --cron "0 9 * * *" \
  --tz "${TIMEZONE}" \
  --session isolated \
  --timeout-seconds 120 \
  --no-deliver \
  --message "${MESSAGE}" \
  --json

echo ""
echo "✅ Cron job installed. Run 'openclaw cron list' to confirm."
echo "   To test immediately: openclaw cron run <job-id>"
