#依次进入bl-algorithms  bl-backend  bl-deploy  gx-bl-fe这目录，执行git pull
set -e
echo "==================================pull bl-algorithms=================================="
cd bl-algorithms && git pull
echo "==================================pull bl-backend=================================="
cd ../bl-backend && git pull
echo "==================================pull bl-deploy=================================="
cd ../bl-deploy && git pull
echo "==================================pull gx-bl-fe=================================="
cd ../gx-bl-fe && git pull