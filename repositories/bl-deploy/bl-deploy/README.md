# bl-deploy
- branch: gx_ga
- version: dev
- 部署到GX GA网服务器

## 容器测试
```
# 测试redis
docker exec -it redis redis-cli -a $(cat secrets/redis_password.txt) PING
# 测试mysql
docker exec -it mysql mysql -u root -p$(cat secrets/mysql_root_password.txt)
# mysql开启root远程访问
docker exec -i mysql mysql -uroot -p$(cat secrets/mysql_root_password.txt) < sql/remote_connect.sql
docker exec -i mysql mysql -uroot -p$(cat secrets/mysql_root_password.txt) < sql/init_bl.sql
## 
grant all privileges on *.* to 'root'@'%'
flush privileges;
```
