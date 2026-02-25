#!/bin/bash

# 定义目标文件
target_file="./mysql-init.d/init.sql"

# 创建目标文件所在目录（确保目录存在）
mkdir -p "$(dirname "$target_file")"

# 清空目标文件并添加指定的 SQL 语句，包含 USE 语句
echo "初始化 init.sql，写入默认数据库指定语句..."
cat << EOF > "$target_file"
USE \`ry-cloud\`;
EOF

# ==================== 第一步：导入 ry_yyyyMMdd.sql（日期格式） ====================
echo "开始处理 ry_yyyyMMdd.sql 格式文件..."
ry_date_files_found=false
# 遍历 ry_*.sql，筛选仅 ry_8位数字.sql 格式的文件
for file in ../sql/ry_*.sql; do
    # 跳过通配符本身（无匹配文件时）
    if [ ! -f "$file" ]; then
        continue
    fi

    # 提取文件名，匹配 ry_yyyyMMdd.sql 格式
    filename=$(basename "$file")
    if [[ $filename =~ ^ry_[0-9]{8}\.sql$ ]]; then
        echo "  注入文件: $file"
        cat "$file" >> "$target_file"
        echo -e "\n\n" >> "$target_file"  # 增加空行避免SQL粘连
        ry_date_files_found=true
    else
        echo "  跳过非日期格式文件: $file"
    fi
done
if [ "$ry_date_files_found" = false ]; then
    echo "  未找到符合 ry_yyyyMMdd.sql 格式的文件，跳过该步骤。"
fi

# ==================== 第二步：导入 quartz.sql（固定文件） ====================
echo "开始处理 quartz.sql 文件..."
quartz_file="../sql/quartz.sql"
if [ -f "$quartz_file" ]; then
    echo "  注入文件: $quartz_file"
    cat "$quartz_file" >> "$target_file"
    echo -e "\n\n" >> "$target_file"
else
    echo "  文件 $quartz_file 不存在，跳过。"
fi

# ==================== 第三步：导入 ry_config_*.sql ====================
echo "开始处理 ry_config_*.sql 文件..."
ry_config_files_found=false
for file in ../sql/ry_config_*.sql; do
    if [ -f "$file" ]; then
        echo "  注入文件: $file"
        cat "$file" >> "$target_file"
        echo -e "\n\n" >> "$target_file"
        ry_config_files_found=true
    fi
done
if [ "$ry_config_files_found" = false ]; then
    echo "  未找到符合模式的 ry_config_*.sql 文件，跳过。"
fi

# ==================== 第四步：导入 ry_seata_*.sql ====================
echo "开始处理 ry_seata_*.sql 文件..."
ry_seata_files_found=false
for file in ../sql/ry_seata_*.sql; do
    if [ -f "$file" ]; then
        echo "  注入文件: $file"
        cat "$file" >> "$target_file"
        echo -e "\n\n" >> "$target_file"
        ry_seata_files_found=true
    fi
done
if [ "$ry_seata_files_found" = false ]; then
    echo "  未找到符合模式的 ry_seata_*.sql 文件，跳过。"
fi

echo "=================================================="
echo "✅ SQL 文件按顺序注入完成！结果保存在 $target_file。"