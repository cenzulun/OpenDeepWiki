mkdir -p bl_deploy_history
date=$(date +%Y%m%d)
bash download_patch_code.sh
md5=$(md5sum patch.tar | awk '{print $1}')
echo ${md5} > md5.txt
tar_file_name=bl_deploy_${date}.tar
tar -cf ${tar_file_name} --exclude="bl_deploy_history" --exclude="patch" .
mv ${tar_file_name} bl_deploy_history
rm -rf patch.tar
rm -rf md5.txt