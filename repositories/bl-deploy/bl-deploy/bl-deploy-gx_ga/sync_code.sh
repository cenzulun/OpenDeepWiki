set -e
mkdirs() {
  mkdir -p patch/back/app
  mkdir -p patch/back/sqls
  mkdir -p patch/back/scripts
  mkdir -p patch/back/test
  mkdir -p patch/algo/src
  mkdir -p patch/algo/data
  mkdir -p patch/front
}
get_combined_version() {
  local back=$(cat "patch/back.version")
  local algo=$(cat "patch/algo.version")
  local front=$(cat "patch/front.version")
  echo "${back}|${algo}|${front}"
}

sync_front_dist(){
  local tag=$1

  if [ -z "$tag" ]; then
    echo "后端算法代码同步完成，前端没有进行同步！！"
    return 0
  fi
  echo "开始同步前端镜像TAG: $tag .... "

  ssh nanjia.liu@172.18.1.136 "docker run --rm -v /data1/nanjia.liu/gx/fe-dist:/dist --entrypoint /bin/bash ${tag} -c 'cd / && ls && tar -cf /dist/dist.tar opt nginx.conf '"
  scp nanjia.liu@172.18.1.136:/data1/nanjia.liu/gx/fe-dist/dist.tar ./patch/front/dist.tar
  $(cd patch/front && rm -rf opt && tar -xf dist.tar && rm -rf dist.tar)
  echo "前端镜像同步完成"
  echo "pwd && ls -al patch/front"
  pwd && ls -al patch/front
  echo "$tag" > patch/front.version
}

# 创建目录
mkdirs
# 同步bl-backend代码
rsync -avz --delete --exclude='.git' --exclude='**/__pycache__/' ../bl-backend/app/ ../bl-deploy/patch/back/app/
rsync -avz --delete --exclude='.git' --exclude='**/__pycache__/' ../bl-backend/sqls/ ../bl-deploy/patch/back/sqls/
rsync -avz --delete --exclude='.git' --exclude='**/__pycache__/' ../bl-backend/scripts/ ../bl-deploy/patch/back/scripts/
rsync -avz --delete --exclude='.git' --exclude='**/__pycache__/' ../bl-backend/test/ ../bl-deploy/patch/back/test/
cp ../bl-backend/run.sh ../bl-deploy/patch/back/run.sh
cp ../bl-backend/run_celery_base.sh ../bl-deploy/patch/back/run_celery_base.sh
cp ../bl-backend/run_celery_fast.sh ../bl-deploy/patch/back/run_celery_fast.sh
backend_git_info=$(git -C ../bl-backend rev-parse --abbrev-ref HEAD)-$(git -C ../bl-backend rev-parse --short HEAD)
echo "$backend_git_info" > ../bl-deploy/patch/back.version

# 同步bl-algorithms代码
rsync -avz --delete --exclude='.git' --exclude='**/__pycache__/' ../bl-algorithms/src/ ../bl-deploy/patch/algo/src/
rsync -avz --exclude='.git' ../bl-algorithms/data/ ../bl-deploy/patch/algo/data/
cp ../bl-algorithms/run.sh ../bl-deploy/patch/algo/run.sh
algorithms_git_info=$(git -C ../bl-algorithms rev-parse --abbrev-ref HEAD)-$(git -C ../bl-algorithms rev-parse --short HEAD)
echo "$algorithms_git_info" > ../bl-deploy/patch/algo.version

# 同步bl-fe代码
sync_front_dist $1
version=$(get_combined_version)
echo "同步代码完成，当前版本号为 $version"
sed -i "s#version: str.*#version: str = \"${version}\"#" ../bl-deploy/patch/back/app/config.py
