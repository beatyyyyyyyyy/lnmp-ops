#!/bin/bash
# ============================================================
# 配置文件备份脚本
# 功能：备份 Nginx、PHP-FPM、MySQL 配置文件
# 保留策略：保留最近 10 份
# ============================================================

BACKUP_DIR="/opt/backup/config"
DATE=$(date +%Y%m%d_%H%M%S)
KEEP_COUNT=10
LOG_FILE="/opt/backup/backup_config.log"

mkdir -p "$BACKUP_DIR"

echo "===== $(date '+%Y-%m-%d %H:%M:%S') 开始备份配置文件 =====" >> "$LOG_FILE"

BACKUP_FILE="${BACKUP_DIR}/config_${DATE}.tar.gz"
tar -czf "$BACKUP_FILE" \
    /etc/nginx/ \
    /etc/opt/remi/php74/ \
    /etc/my.cnf \
    /etc/my.cnf.d/ \
    2>> "$LOG_FILE"

if [ $? -eq 0 ]; then
    FILE_SIZE=$(du -sh "$BACKUP_FILE" | awk '{print $1}')
    echo "配置备份成功: ${FILE_SIZE}" >> "$LOG_FILE"
else
    echo "配置备份失败！" >> "$LOG_FILE"
fi

# 只保留最近的 10 份
ls -t "${BACKUP_DIR}"/config_*.tar.gz 2>/dev/null | tail -n +$((KEEP_COUNT + 1)) | xargs -r rm -f
echo "配置文件已保留最近 ${KEEP_COUNT} 份" >> "$LOG_FILE"

echo "" >> "$LOG_FILE"
