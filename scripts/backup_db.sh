#!/bin/bash
# ============================================================
# MySQL 数据库备份脚本
# 功能：使用 mysqldump 备份数据库
# 保留策略：自动删除 30 天前的备份
# ============================================================

# 配置项
BACKUP_DIR="/opt/backup/db"
DATE=$(date +%Y%m%d_%H%M%S)
KEEP_DAYS=30
LOG_FILE="/opt/backup/backup_db.log"

# MySQL 连接信息
MYSQL_USER="root"
MYSQL_PASS="Root@123456"
MYSQL_HOST="localhost"

# 需要备份的数据库列表（空格分隔）
DATABASES="ledoushu"

mkdir -p "$BACKUP_DIR"
echo "===== $(date '+%Y-%m-%d %H:%M:%S') 开始备份数据库 =====" >> "$LOG_FILE"

for DB_NAME in $DATABASES; do
    DUMP_FILE="${BACKUP_DIR}/${DB_NAME}_${DATE}.sql.gz"

    mysqldump -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" \
        --single-transaction \
        --routines \
        --triggers \
        "$DB_NAME" 2>> "$LOG_FILE" | gzip > "$DUMP_FILE"

    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        FILE_SIZE=$(du -sh "$DUMP_FILE" | awk '{print $1}')
        echo "${DB_NAME} 备份成功: ${DUMP_FILE} (${FILE_SIZE})" >> "$LOG_FILE"
    else
        echo "${DB_NAME} 备份失败！" >> "$LOG_FILE"
    fi
done

# 清理过期备份
DELETED=$(find "$BACKUP_DIR" -name "*.sql.gz" -mtime +${KEEP_DAYS} -delete -print | wc -l)
echo "已清理 ${DELETED} 个过期备份文件" >> "$LOG_FILE"

echo "===== 数据库备份完成 =====" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
