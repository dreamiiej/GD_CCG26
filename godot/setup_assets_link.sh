# 在 godot/ 目录下执行，创建 assets 软链
if [ ! -e assets ]; then
  ln -s ../assets assets
  echo "已创建 godot/assets -> ../assets"
else
  echo "godot/assets 已存在"
fi
