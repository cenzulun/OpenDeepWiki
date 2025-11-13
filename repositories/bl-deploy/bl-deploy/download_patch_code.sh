ssh root@10.2.10.228 "cd /root/gx/bl-deploy && tar -cf patch.tar patch"
scp root@10.2.10.228:/root/gx/bl-deploy/patch.tar ./
ssh root@10.2.10.228 "cd /root/gx/bl-deploy && rm -rf patch.tar"
