#!/bin/bash

rsync -avz --exclude='.git' --exclude='secrets' -e 'ssh -p 2222' \
  /home/odahriz/Desktop/inception/ \
  odahriz@localhost:~/inception/

  echo "✅ Sync completed!"
  