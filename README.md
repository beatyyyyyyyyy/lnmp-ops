# LNMP 环境部署与自动化运维

> 基于 CentOS 7 的 LNMP 生产环境搭建，配套自动化备份与巡检脚本，实现从部署到运维的全流程覆盖。

## 实验截图

<details>
<summary>📷 点击展开完整实验截图（28张）</summary>

### 一、安装 Nginx
![Nginx安装](docs/screenshots/step1.png)
![Nginx配置](docs/screenshots/step2.png)
![Nginx启动验证](docs/screenshots/step3.png)

### 二、安装 MySQL
![MySQL安装](docs/screenshots/step4.png)
![MySQL密码重置](docs/screenshots/step5.png)
![MySQL服务启动](docs/screenshots/step6.png)
![MySQL登录测试](docs/screenshots/step7.png)
![创建数据库](docs/screenshots/step8.png)

### 三、安装 PHP
![PHP安装](docs/screenshots/step9.png)
![PHP-FPM配置](docs/screenshots/step10.png)
![Nginx对接PHP](docs/screenshots/step11.png)
![PHP验证](docs/screenshots/step12.png)
![浏览器访问phpinfo](docs/screenshots/step13.png)

### 四、LNMP环境汇总
![环境信息](docs/screenshots/step14.png)
![服务状态](docs/screenshots/step15.png)

### 五、Shell自动化备份
![备份脚本](docs/screenshots/step16.png)
![网站备份](docs/screenshots/step17.png)
![数据库备份](docs/screenshots/step18.png)
![配置文件备份](docs/screenshots/step19.png)
![备份测试](docs/screenshots/step20.png)
![crontab定时任务](docs/screenshots/step21.png)

### 六、服务器巡检脚本
![巡检脚本](docs/screenshots/step22.png)
![巡检执行](docs/screenshots/step23.png)
![巡检报告](docs/screenshots/step24.png)
![巡检结果](docs/screenshots/step25.png)
![定时巡检](docs/screenshots/step26.png)
![快捷方式](docs/screenshots/step27.png)
![完整巡检输出](docs/screenshots/step28.png)

</details>

---

## 项目概述

| 模块 | 说明 |
|------|------|
| LNMP 部署 | Nginx 1.24 + MySQL 5.7 + PHP 7.4 生产环境搭建 |
| 自动化备份 | 网站目录 / 数据库 / 配置文件三套备份脚本 |
| 服务器巡检 | CPU / 内存 / 磁盘 / 服务状态 / SSH安全 自动采集与告警 |
| 定时任务 | crontab 驱动备份与巡检，实现无人值守运维 |

## 环境信息

| 项目 | 版本 / 路径 |
|------|-------------|
| 操作系统 | CentOS 7 |
| Nginx | 1.24.0 |
| MySQL | 5.7.44 |
| PHP | 7.4.33（remi 源） |
| 网站目录 | `/usr/share/nginx/html/` |
| Nginx 配置 | `/etc/nginx/` |
| PHP-FPM 配置 | `/etc/opt/remi/php74/` |
| MySQL root 密码 | `Root@123456` |
| 备份数据库 | `ledoushu` |
| PHP-FPM 服务名 | `php74-php-fpm` |

## 目录结构

```
lnmp-ops/
├── README.md
├── scripts/
│   ├── backup_web.sh          # 网站目录备份脚本
│   ├── backup_db.sh           # MySQL 数据库备份脚本
│   ├── backup_config.sh       # 配置文件备份脚本
│   ├── check_backup.sh        # 备份状态一键查看
│   └── daily_check.sh         # 服务器每日巡检脚本
└── docs/
    └── lnmp-deploy-guide.md   # LNMP 部署完整记录
```

## 脚本说明

### 1. 备份脚本

| 脚本 | 功能 | 保留策略 |
|------|------|----------|
| `backup_web.sh` | 打包压缩 `/usr/share/nginx/html/` 目录 | 保留 30 天 |
| `backup_db.sh` | mysqldump 导出数据库并 gzip 压缩 | 保留 30 天 |
| `backup_config.sh` | 备份 Nginx / PHP-FPM / MySQL 配置文件 | 保留最近 10 份 |

**使用方法：**

```bash
# 赋予执行权限
chmod +x /opt/scripts/backup_web.sh
chmod +x /opt/scripts/backup_db.sh
chmod +x /opt/scripts/backup_config.sh

# 手动执行测试
/opt/scripts/backup_web.sh
echo $?    # 返回 0 表示成功

# 配置 crontab 定时任务（每日凌晨 2 点执行）
crontab -e
# 添加以下内容：
0 2 * * * /opt/scripts/backup_web.sh
0 2 * * * /opt/scripts/backup_db.sh
0 2 * * * /opt/scripts/backup_config.sh
```

### 2. 巡检脚本

`daily_check.sh` 自动采集以下指标并生成报告：

| 巡检项 | 采集内容 | 告警阈值 |
|--------|----------|----------|
| CPU 使用率 | top 采样 | > 80% |
| 内存使用率 | free 采样 | > 85% |
| 磁盘使用率 | df 采样 | > 90% |
| 系统负载 | uptime 采样 | 1分钟负载 > CPU核数 |
| 核心服务状态 | nginx / mysqld / php74-php-fpm / sshd / crond | 非 active |
| 网络连接数 | ss 采样 | - |
| SSH 登录失败 | lastb 采样 | > 10 次 |

**使用方法：**

```bash
# 赋予执行权限
chmod +x /opt/scripts/daily_check.sh

# 创建报告目录
mkdir -p /opt/ops/reports

# 手动执行
/opt/scripts/daily_check.sh

# 配置每日 9 点自动巡检
crontab -e
# 添加：
0 9 * * * /opt/scripts/daily_check.sh

# 配置快捷方式
echo "alias chk='/opt/scripts/daily_check.sh'" >> ~/.bashrc
source ~/.bashrc
```

## 部署流程（快速参考）

### 一、安装 Nginx

```bash
# EPEL + Nginx 官方源
yum install -y epel-release
cat > /etc/yum.repos.d/nginx.repo << 'EOF'
[nginx-stable]
name=nginx stable repo
baseurl=http://nginx.org/packages/centos/7/$basearch/
gpgcheck=1
enabled=1
gpgkey=https://nginx.org/keys/nginx_signing.key
module_hotfixes=true
EOF
yum clean all && yum makecache
yum install -y nginx

# 启动并验证
systemctl start nginx && systemctl enable nginx
nginx -v    # nginx/1.24.0
curl -I http://localhost    # 200 OK
```

### 二、安装 MySQL 5.7

```bash
# 添加 MySQL 源
yum install -y https://dev.mysql.com/get/mysql80-community-release-el7-7.noarch.rpm
yum-config-manager --disable mysql80-community
yum-config-manager --enable mysql57-community
yum install -y mysql-community-server

# 启动并查看临时密码
systemctl start mysqld && systemctl enable mysqld
grep 'temporary password' /var/log/mysqld.log

# 首次登录后修改密码
mysql -u root -p
ALTER USER 'root'@'localhost' IDENTIFIED BY 'Root@123456';
```

### 三、安装 PHP 7.4

```bash
# Remi 源
yum install -y https://rpms.remirepo.net/enterprise/remi-release-7.rpm
yum-config-manager --enable remi-php74
yum install -y php74-php-fpm php74-php-mysqlnd php74-php-gd --skip-broken

# 启动 PHP-FPM
systemctl start php74-php-fpm && systemctl enable php74-php-fpm

# Nginx 对接 PHP-FPM（修改 /etc/nginx/conf.d/default.conf）
# 取消注释 PHP location 块，修改：
#   root /usr/share/nginx/html;
#   fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;

# 验证
echo "<?php phpinfo(); ?>" > /usr/share/nginx/html/index.php
nginx -t && systemctl restart nginx
# 浏览器访问 http://<IP>/index.php
```

## 注意事项

- MySQL 磁盘满会导致启动失败，定期清理 yum 缓存：`yum clean all`
- PHP-FPM 服务名为 `php74-php-fpm`，不是 `php-fpm`
- 备份脚本中的数据库密码请根据实际环境修改
- 建议部署完成后对虚拟机做快照，方便故障回滚
