#!/bin/bash
###############################################################################
# Script Name : mysql_slow_query_diagnostic.sh
# Purpose     : MySQL Slow Query Diagnostics
###############################################################################

MYSQL_USER="root"
MYSQL_HOST="localhost"
MYSQL_PORT=3306

LOG_DIR="/var/log/mysql_monitor"
DATE=$(date '+%Y%m%d_%H%M%S')
LOG_FILE="$LOG_DIR/mysql_slow_diag_$DATE.log"

mkdir -p "$LOG_DIR"

echo "MySQL Slow Query Diagnostic started at $(date)" > "$LOG_FILE"

mysql -u"$MYSQL_USER" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -e "
SHOW VARIABLES LIKE 'slow_query_log';
SHOW VARIABLES LIKE 'slow_query_log_file';
SHOW VARIABLES LIKE 'long_query_time';
SHOW GLOBAL STATUS LIKE 'Slow_queries';
" >> "$LOG_FILE" 2>&1

echo "TOP LONG RUNNING QUERIES" >> "$LOG_FILE"

mysql -u"$MYSQL_USER" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -e "
SELECT
  DIGEST_TEXT,
  COUNT_STAR,
  ROUND(SUM_TIMER_WAIT/1000000000000,2) total_time_sec
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 10;
" >> "$LOG_FILE" 2>&1

echo "Completed at $(date)" >> "$LOG_FILE"
