#!/usr/bin/env bash
set -euo pipefail

# Run this script in the project directory on Parrot OS / Linux.
# It downloads the same sample dataset referenced in the lab report
# and generates the three analysis output files.

URL="https://raw.githubusercontent.com/elastic/examples/master/Common%20Data%20Formats/apache_logs/apache_logs"

wget -O access.log "$URL"

awk '{print $1}' access.log | sort -u > unique_ips.txt
grep -iE '(nikto|union|select|<script|\.\./)' access.log \
  | awk '{print $1}' | sort -u > suspicious_ips.txt
awk '{print $7}' access.log | sort -u > urls.txt

echo "Generated files:"
wc -l unique_ips.txt suspicious_ips.txt urls.txt
ls -lh access.log unique_ips.txt suspicious_ips.txt urls.txt
