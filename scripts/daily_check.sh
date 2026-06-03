#!/bin/bash
# ============================================================
# 服务器每日巡检脚本
# 功能：采集系统状态，生成巡检报告，异常项高亮告警
# 用法：手动执行 或 crontab 定时执行
# ============================================================

# 配置项
REPORT_DIR="/opt/ops/reports"
REPORT_FILE="${REPORT_DIR}/check_$(date +%Y%m%d).txt"
ALERT_FILE="${REPORT_DIR}/alert_$(date +%Y%m%d).txt"
HOSTNAME=$(hostname)
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# 告警标记
WARN="[WARN]"
OK="[OK]"

mkdir -p "$REPORT_DIR"

# 初始化报告文件
echo "======================================" > "$REPORT_FILE"
echo " 服务器巡检报告" >> "$REPORT_FILE"
echo " 主机: ${HOSTNAME}" >> "$REPORT_FILE"
echo " 时间: ${DATE}" >> "$REPORT_FILE"
echo "======================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 初始化告警文件
> "$ALERT_FILE"

# ---------- 1. CPU 使用率 ----------
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{printf "%.1f", $2 + $4}')
echo "【1. CPU 使用率】${CPU_USAGE}%" >> "$REPORT_FILE"
if (( $(echo "$CPU_USAGE > 80" | bc -l) )); then
    echo "${WARN} CPU 使用率过高: ${CPU_USAGE}% (阈值: 80%)" >> "$ALERT_FILE"
    echo "  状态: ${WARN} 异常" >> "$REPORT_FILE"
else
    echo "  状态: ${OK} 正常" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

# ---------- 2. 内存使用率 ----------
MEM_TOTAL=$(free -m | awk '/Mem:/{print $2}')
MEM_USED=$(free -m | awk '/Mem:/{print $3}')
MEM_PERCENT=$(awk "BEGIN{printf \"%.1f\", ${MEM_USED}/${MEM_TOTAL}*100}")
echo "【2. 内存使用率】${MEM_USED}MB / ${MEM_TOTAL}MB (${MEM_PERCENT}%)" >> "$REPORT_FILE"
if (( $(echo "$MEM_PERCENT > 85" | bc -l) )); then
    echo "${WARN} 内存使用率过高: ${MEM_PERCENT}% (阈值: 85%)" >> "$ALERT_FILE"
    echo "  状态: ${WARN} 异常" >> "$REPORT_FILE"
else
    echo "  状态: ${OK} 正常" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

# ---------- 3. 磁盘使用率 ----------
echo "【3. 磁盘使用情况】" >> "$REPORT_FILE"
df -h | grep -vE '^Filesystem|tmpfs|cdrom|overlay' | while read line; do
    PART=$(echo "$line" | awk '{print $6}')
    USAGE=$(echo "$line" | awk '{print $5}' | tr -d '%')
    echo "  ${line}" >> "$REPORT_FILE"
    if [ "$USAGE" -gt 90 ]; then
        echo "${WARN} 磁盘 ${PART} 使用率 ${USAGE}% (阈值: 90%)" >> "$ALERT_FILE"
    fi
done
echo "" >> "$REPORT_FILE"

# ---------- 4. 系统负载 ----------
LOAD=$(uptime | awk -F'load average:' '{print $2}')
CPU_CORES=$(nproc)
LOAD_1=$(echo "$LOAD" | awk '{print $1}' | tr -d ',')
echo "【4. 系统负载】${LOAD} (CPU核数: ${CPU_CORES})" >> "$REPORT_FILE"
if (( $(echo "$LOAD_1 > $CPU_CORES" | bc -l) )); then
    echo "${WARN} 1分钟负载 ${LOAD_1} 超过CPU核数 ${CPU_CORES}" >> "$ALERT_FILE"
    echo "  状态: ${WARN} 异常" >> "$REPORT_FILE"
else
    echo "  状态: ${OK} 正常" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

# ---------- 5. 核心服务状态 ----------
echo "【5. 核心服务状态】" >> "$REPORT_FILE"
for SERVICE in nginx mysqld php74-php-fpm sshd crond; do
    STATUS=$(systemctl is-active "$SERVICE" 2>/dev/null)
    if [ "$STATUS" = "active" ]; then
        echo "  ${SERVICE}: ${OK} ${STATUS}" >> "$REPORT_FILE"
    else
        echo "  ${SERVICE}: ${WARN} ${STATUS}" >> "$REPORT_FILE"
        echo "${WARN} 服务 ${SERVICE} 状态异常: ${STATUS}" >> "$ALERT_FILE"
    fi
done
echo "" >> "$REPORT_FILE"

# ---------- 6. 网络连接数 ----------
CONN=$(ss -s | grep 'estab' | awk '{print $4}')
echo "【6. 网络连接】已建立连接: ${CONN}" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# ---------- 7. 最近登录失败 ----------
FAILED_LOGINS=$(lastb 2>/dev/null | wc -l)
echo "【7. SSH登录失败】最近失败次数: ${FAILED_LOGINS}" >> "$REPORT_FILE"
if [ "$FAILED_LOGINS" -gt 10 ]; then
    echo "${WARN} SSH 登录失败次数过多: ${FAILED_LOGINS} (阈值: 10)" >> "$ALERT_FILE"
    echo "  状态: ${WARN} 异常" >> "$REPORT_FILE"
else
    echo "  状态: ${OK} 正常" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

# ---------- 8. 告警汇总 ----------
if [ -s "$ALERT_FILE" ]; then
    ALERT_COUNT=$(grep -c "\[WARN\]" "$ALERT_FILE")
    echo "======================================" >> "$REPORT_FILE"
    echo " ${WARN} 发现 ${ALERT_COUNT} 项告警！" >> "$REPORT_FILE"
    echo "======================================" >> "$REPORT_FILE"
    cat "$ALERT_FILE" >> "$REPORT_FILE"
else
    echo "======================================" >> "$REPORT_FILE"
    echo " ${OK} 巡检完成，一切正常" >> "$REPORT_FILE"
    echo "======================================" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"
echo "--- 巡检结束 $(date '+%Y-%m-%d %H:%M:%S') ---" >> "$REPORT_FILE"

# 输出报告到屏幕
cat "$REPORT_FILE"
