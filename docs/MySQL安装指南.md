# MySQL 8.0 安装指南（Windows）

## 方式1：官方安装包（推荐）

### 步骤1：下载MySQL

1. 访问MySQL官网下载页面：https://dev.mysql.com/downloads/mysql/

2. 向下滚动找到"MySQL Installer for Windows"

3. 选择版本：
   - 点击"Download"下载
   - 选择：mysql-installer-community-8.0.40.0.msi（或最新版本）
   - 无需登录，点击"No thanks, just start my download"

### 步骤2：运行安装程序

1. 双击下载的 `.msi` 文件

2. 选择安装类型：
   - **Developer Default**（推荐）：包含MySQL Server、Workbench、开发工具
   - **Server only**：只安装MySQL服务器
   - **Custom**：自定义安装

3. 点击"Next"开始安装

### 步骤3：配置MySQL Server

安装完成后会进入配置界面：

1. **Config Type**：选择`Development Computer`
2. **Port**：保持默认 `3306`
3. **Advanced Configuration**：
   - ✅ 勾选"Open Windows Firewall port for network access"

### 步骤4：设置密码

1. **Accounts and Roles**：
   - 设置root密码：`123456`（或你自己的密码）
   - 记住这个密码！

2. **Windows Service**：
   - ✅ 勾选"Configure MySQL Server as a Windows Service"
   - Service Name：保持默认 `MySQL80`
   - ✅ 勾选"Start the MySQL Server at System Startup"（开机自启）

3. 点击"Execute"完成配置

### 步骤5：验证安装

1. 打开命令提示符（CMD）或PowerShell

2. 测试连接：
```bash
mysql -u root -p
```

3. 输入密码，看到欢迎信息说明安装成功：

```
Welcome to the MySQL monitor.  Commands end with ; or \g.
Your MySQL connection id is 8
Server version: 8.0.40 MySQL Community Server - GPL

Copyright (c) 2000, 2024, Oracle and/or its affiliates.

Oracle is a registered trademark of Oracle Corporation and/or its
affiliates. Other names may be trademarks of their respective
owners.

Type 'help;' or '\h' for help. Type '\c' to clear the current input.

mysql>
```

4. 退出MySQL：
```sql
exit
```

---

## 方式2：使用Chocolatey（需要管理员权限）

如果你有管理员权限，可以更快安装：

1. **以管理员身份打开PowerShell**
   - 右键点击PowerShell
   - 选择"以管理员身份运行"

2. **安装MySQL**
```powershell
choco install mysql -y
```

3. **安装MySQL Workbench（可选）**
```powershell
choco install mysql.workbench -y
```

4. **启动MySQL服务**
```powershell
net start MySQL80
```

---

## 方式3：使用Scoop（轻量级）

如果不喜欢Chocolatey，可以用Scoop：

1. **安装Scoop**（如果还没有）
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
```

2. **添加bucket并安装MySQL**
```powershell
scoop bucket add extras
scoop install mysql
```

3. **初始化数据库**
```bash
mysqld --initialize-insecure --console
```

4. **启动MySQL服务**
```bash
mysqld --console
```

---

## 安装后配置

### 1. 创建项目数据库

打开CMD或PowerShell，连接到MySQL：

```bash
mysql -u root -p
```

输入密码后，执行：

```sql
-- 创建数据库
CREATE DATABASE IF NOT EXISTS user_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 查看数据库
SHOW DATABASES;

-- 退出
exit;
```

### 2. 导入项目SQL

```bash
cd E:\learn\javaDeveloper\demo
mysql -u root -p user_management < sql\01_create_database.sql
mysql -u root -p user_management < sql\02_create_user_table.sql
```

或在MySQL命令行中：

```sql
USE user_management;
source E:/learn/javaDeveloper/demo/sql/02_create_user_table.sql;
```

---

## 常用MySQL命令

### 服务管理

```bash
# 启动MySQL服务
net start MySQL80

# 停止MySQL服务
net stop MySQL80

# 重启MySQL服务
net stop MySQL80 && net start MySQL80
```

### 数据库操作

```bash
# 连接MySQL
mysql -u root -p

# 显示所有数据库
SHOW DATABASES;

# 使用数据库
USE database_name;

# 显示所有表
SHOW TABLES;

# 退出
exit;
```

---

## 修改root密码

如果忘记或需要修改密码：

### 方法1：在MySQL命令行

```sql
ALTER USER 'root'@'localhost' IDENTIFIED BY '新密码';
FLUSH PRIVILEGES;
```

### 方法2：使用mysqladmin

```bash
mysqladmin -u root -p password 新密码
```

---

## 卸载MySQL

如果需要完全卸载：

1. **停止服务**：`net stop MySQL80`

2. **控制面板卸载**：
   - 设置 → 应用 → 安装的应用
   - 找到MySQL Server，卸载

3. **删除残留文件**：
   - C:\ProgramData\MySQL
   - C:\Program Files\MySQL

4. **清理注册表**（可选）

---

## 故障排除

### 问题1：服务启动失败

**解决方案**：
```bash
# 检查错误日志
type "C:\ProgramData\MySQL\MySQL Server 8.0\Data\*.err"

# 或在MySQL安装目录查找
dir "C:\Program Files\MySQL\MySQL Server 8.0\data\*.err"
```

### 问题2：无法连接到MySQL

**检查**：
```bash
# 服务是否运行
sc query MySQL80

# 端口是否被占用
netstat -an | findstr :3306
```

### 问题3：密码错误

**重置密码**（需要停止服务）：
```bash
# 1. 停止服务
net stop MySQL80

# 2. 跳过权限表启动
mysqld --skip-grant-tables --shared-memory

# 3. 新开窗口，连接MySQL
mysql -u root

# 4. 修改密码
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '新密码';

# 5. 退出并正常启动MySQL
```

---

## 安装验证清单

- [ ] MySQL服务运行正常
- [ ] 可以使用root用户登录
- [ ] 已创建user_management数据库
- [ ] 已导入用户表和测试数据
- [ ] 项目application.properties配置正确

---

## 下一步

安装完成后：

1. 修改项目的数据库密码配置
2. 运行项目测试连接
3. 使用Postman测试API

祝你安装顺利！
