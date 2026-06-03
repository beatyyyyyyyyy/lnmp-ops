#!/bin/bash
# ============================================================
# 网站目录备份脚本
# 功能：打包压缩 /usr/share/nginx/html/ 目录
# 保留策略：自动删除 30 天前的备份
# ============================================================

# 配置项
BACKUP_DIR="/opt/backup/web"
SOURCE_DIR="/usr/share/nginx/html"
DATE=$(date +%Y%m%d_%H%M%S)
KEEP_DAYS=30
LOG_FILE="/opt/backup/backup_web.log"

# 确保备份目录存在
mkdir -p "$BACKUP_DIR"

echo "===== $(date '+%Y-%m-%d %H:%M:%S') 开始备份网站目录 =====" >> "$LOG_FILE"

# 开始备份
BACKUP_FILE="${BACKUP_DIR}/web_${DATE}.tar.gz"
tar -czf "$BACKUP_FILE" "$SOURCE_DIR" 2>> "$LOG_FILE"

if [ $? -eq 0 ]; then
    FILE_SIZE=$(du -sh "$BACKUP_FILE" | awk '{print $1}')
    echo "备份成功: $BACKUP_FILE (${FILE_SIZE})" >> "$LOG_FILE"
else
    echo "备份失败！" >> "$LOG_FILE"
    exit 1
fi

# 清理过期备份
DELETED=$(find "$BACKUP_DIR" -name "web_*.tar.gz" -mtime +${KEEP_DAYS} -delete -print | wc -l)
echo "已清理 ${DELETED} 个过期备份文件" >> "$LOG_FILE"

echo "===== 备份完成 =====" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
