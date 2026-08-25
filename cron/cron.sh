#!/bin/bash

echo "============================================"
echo "  osTicket Cron Sidecar"
echo "  Runs every 5 minutes"
echo "============================================"

# Validate required environment variables
if [ -z "$OSTICKET_URL" ]; then
    echo "ERROR: OSTICKET_URL is not set!"
    echo "Set this to your osTicket service's internal URL."
    echo "Example: http://osticket.railway.internal:8080"
    exit 1
fi

echo "Target URL: $OSTICKET_URL"
echo "Cron Key: ${CRON_KEY:+[configured]}${CRON_KEY:-[not set - will attempt unauthenticated]}"
echo ""

while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Build curl arguments
    CURL_ARGS=(-s -o /tmp/cron_response -w "%{http_code}" -X POST "${OSTICKET_URL}/api/cron.php" --max-time 60)
    
    # Add cron key if provided
    if [ -n "$CRON_KEY" ]; then
        CURL_ARGS+=(-d "cron_key=${CRON_KEY}")
    fi
    
    echo "[$TIMESTAMP] Executing cron job..."
    HTTP_CODE=$(curl "${CURL_ARGS[@]}" 2>/dev/null)
    RESPONSE=$(cat /tmp/cron_response 2>/dev/null)
    
    if [ "$HTTP_CODE" = "200" ]; then
        echo "[$TIMESTAMP] SUCCESS - HTTP $HTTP_CODE"
    elif [ "$HTTP_CODE" = "000" ]; then
        echo "[$TIMESTAMP] FAILED - Connection refused or timeout"
    else
        echo "[$TIMESTAMP] WARNING - HTTP $HTTP_CODE"
        if [ -n "$RESPONSE" ]; then
            echo "  Response: $RESPONSE"
        fi
    fi
    
    echo "[$TIMESTAMP] Next run in 5 minutes..."
    echo ""
    sleep 300
done
