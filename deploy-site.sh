#!/bin/bash
# Deploy hugo site.
# Stolen from https://github.com/twistedpair/lustforge.com

set -euo pipefail

DISTRIBUTION_ID=E1RAYN0OXLBCSZ
BUCKET_NAME=www.mcclimon.org

hugo --logLevel info

# Copy over pages - not static js/img/css
aws s3 sync --acl "public-read" --sse "AES256" public/ s3://$BUCKET_NAME/ \
    --exclude 'js/*' --exclude 'css/*'

# Ensure static files are set to cache forever - cache for a month --cache-control "max-age=2592000"
aws s3 sync --cache-control "max-age=2592000" --acl "public-read" --sse "AES256" \
     public/css s3://$BUCKET_NAME/css/
aws s3 sync --cache-control "max-age=2592000" --acl "public-read" --sse "AES256" \
     public/js s3://$BUCKET_NAME/js/

# Invalidate everything; this is not really necessary, but the site gets so
# little traffic that it doesn't actually matter.
aws cloudfront create-invalidation --distribution-id $DISTRIBUTION_ID --paths "/*" --no-cli-pager
