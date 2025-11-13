set -e

# 检测系统架构并复制对应的docker-compose文件
ARCH=$(uname -m)
case $ARCH in
    x86_64)
        COMPOSE_FILE="docker-compose_x86.yml"
        echo "检测到 x86_64 架构，使用 $COMPOSE_FILE"
        ;;
    aarch64|arm64)
        COMPOSE_FILE="docker-compose_arm64.yml"
        echo "检测到 ARM64 架构，使用 $COMPOSE_FILE"
        ;;
    *)
        echo "不支持的架构: $ARCH，默认使用 x86 配置"
        COMPOSE_FILE="docker-compose_x86.yml"
        ;;
esac

# 复制对应架构的docker-compose文件
if [ -f "$COMPOSE_FILE" ]; then
    cp "$COMPOSE_FILE" docker-compose.yml
    echo "已复制 $COMPOSE_FILE 到 docker-compose.yml"
else
    echo "错误：找不到 $COMPOSE_FILE 文件"
    exit 1
fi

# 检测可用的compose命令形式
if docker compose version > /dev/null 2>&1; then
    COMPOSE_CMD="docker compose"
elif command -v docker-compose > /dev/null 2>&1; then
    COMPOSE_CMD="docker-compose"
else
    echo "错误：未找到docker compose或docker-compose命令"
    exit 1
fi

# bash password_gen.sh
redispwd=$(cat secrets/redis_password.txt)
mysqlpwd=$(cat secrets/mysql_root_password.txt)
sed -i "s/requirepass.*/requirepass ${redispwd}/g" config/redis/redis.conf
sed -i "s|:[^:]*@redis|:${redispwd}@redis|" docker-compose.yml
sed -i "s|:[^:]*@mysql|:${mysqlpwd}@mysql|" docker-compose.yml
# 如果不存在./data/redis目录，则创建
if [ ! -d "./data/redis" ]; then
  mkdir -p ./data/redis
  chmod -R 777 ./data/redis
fi
# 如果不存在./data/mysql目录，则创建
if [ ! -d "./data/mysql" ]; then
  mkdir -p ./data/mysql
  chmod -R 777 ./data/mysql
fi
# 如果不存在./data/minio目录，则创建
if [ ! -d "./data/minio" ]; then
  mkdir -p ./data/minio
  chmod -R 777 ./data/minio
fi
# 如果$1==force，则强制重建
if [ "$1" == "force" ]; then
  echo "force recreate"
  $COMPOSE_CMD up -d --force-recreate
  exit 0
fi
$COMPOSE_CMD up -d mysql --build
# 等待mysql容器启动完成
while ! docker exec mysql mysql -u root -p$(cat secrets/mysql_root_password.txt) -e "select 1" > /dev/null 2>&1; do
  echo "Waiting for MySQL to start..."
  sleep 5
done
docker exec -it mysql mysql -u root -p$(cat secrets/mysql_root_password.txt) -e "create database IF NOT EXISTS gx_bl charset utf8mb4 collate utf8mb4_general_ci;"
$COMPOSE_CMD up --build -d