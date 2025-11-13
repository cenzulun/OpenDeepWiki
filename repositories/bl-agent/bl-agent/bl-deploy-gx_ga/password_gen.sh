mkdir -p secrets
# 生成 Redis 密码
openssl rand -base64 30 | tr -dc '[:alnum:]' | head -c 32 > secrets/redis_password.txt
# 生成 MySQL root 密码
openssl rand -base64 30 | tr -dc '[:alnum:]' | head -c 32 > secrets/mysql_root_password.txt
# 生成 MySQL 用户密码
openssl rand -base64 30 | tr -dc '[:alnum:]' | head -c 32 > secrets/mysql_password.txt