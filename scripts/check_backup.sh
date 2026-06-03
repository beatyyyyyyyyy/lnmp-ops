#!/bin/bash
# 一键查看备份状态
echo "================== 最新备份状态 =================="
echo "--- 网站备份 ---"
tail -5 /opt/backup/backup_web.log | grep -E "备份成功|备份失败|开始备份"
echo "--- 数据库备份 ---"
tail -5 /opt/backup/backup_db.log | grep -E "备份成功|备份失败|开始备份"
echo "--- 配置备份 ---"
tail -5 /opt/backup/backup_config.log | grep -E "备份成功|备份失败|开始备份"
echo "================================================="
echo "备份文件列表："
ls -lh /opt/backup/web/ | tail -2
ls -lh /opt/backup/db/ | tail -2
ls -lh /opt/backup/config/ | tail -2
