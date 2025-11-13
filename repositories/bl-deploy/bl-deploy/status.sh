server=$1
# 检测可用的compose命令形式
if docker compose version > /dev/null 2>&1; then
    COMPOSE_CMD="docker compose"
elif command -v docker-compose > /dev/null 2>&1; then
    COMPOSE_CMD="docker-compose"
else
    echo "错误：未找到docker compose或docker-compose命令"
    exit 1
fi
if [ -z "$server" ]; then
    $COMPOSE_CMD ps -a
    exit 0
fi
if [ "$server" == "celery" ]; then
  $COMPOSE_CMD logs -f --tail 100 celery_b celery_f
  exit 0
fi
$COMPOSE_CMD logs -f --tail 1000 $server