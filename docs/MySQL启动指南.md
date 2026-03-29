# MySQL 启动指南

## 方式1：启动MySQL服务（推荐）

### 步骤1：以管理员身份打开CMD或PowerShell

右键点击"命令提示符"或"PowerShell" → 选择"以管理员身份运行"

### 步骤2：启动MySQL服务

```bash
# 尝试启动MySQL80服务（MySQL 8.0默认名称）
net start MySQL80

# 如果上面失败，尝试MySQL（5.x版本）
net start MySQL

# 查看MySQL服务状态
sc query MySQL80
```

**成功示例**：
```
MySQL80 服务正在启动 .
MySQL80 服务已经启动成功。
```

### 步骤3：验证MySQL是否运行

```bash
# 查看3306端口是否被占用
netstat -an | findstr :3306
```

应该看到类似：
```
TCP    0.0.0.0:3306           0.0.0.0:0              LISTENING
```

---

## 方式2：使用服务管理器

### 步骤1：打开服务管理器

按 `Win + R` → 输入 `services.msc` → 回车

### 步骤2：找到MySQL服务

在服务列表中查找：
- **MySQL80** （MySQL 8.0）
- **MySQL57** （MySQL 5.7）
- 或类似名称

### 步骤3：启动服务

- 右键点击MySQL服务
- 选择"启动"

### 步骤4：设置为自动启动

- 右键点击MySQL服务 → "属性"
- 启动类型：选择"自动"
- 点击"应用"和"确定"

---

## 方式3：手动启动mysqld（如果服务安装失败）

### 步骤1：找到MySQL安装目录

常见位置：
```
C:\Program Files\MySQL\MySQL Server 8.0\bin\
C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin\
```

### 步骤2：打开CMD，进入bin目录

```bash
cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"
```

### 步骤3：启动MySQL

```bash
# 后台启动
mysqld --console

# 或安装为Windows服务
mysqld --install MySQL80
net start MySQL80
```

---

## 验证MySQL连接

### 使用MySQL命令行

```bash
# 进入MySQL bin目录
cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"

# 连接MySQL
mysql -u root -p123456
```

**成功示例**：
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

### 测试SQL命令

```sql
-- 显示所有数据库
SHOW DATABASES;

-- 退出
exit;
```

---

## 创建项目数据库

MySQL启动成功后，执行以下命令创建数据库：

### 方式1：使用命令行

```bash
# 进入MySQL bin目录
cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"

# 登录MySQL
mysql -u root -p123456

-- 创建数据库
CREATE DATABASE IF NOT EXISTS user_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 查看数据库
SHOW DATABASES;

-- 退出
exit;
```

### 方式2：使用项目SQL脚本

```bash
# 进入MySQL bin目录
cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"

# 执行初始化脚本
mysql -u root -p123456 < E:\learn\javaDeveloper\demo\docs\init_database.sql
```

---

## 启动Spring Boot项目

### MySQL启动成功后，启动项目：

```bash
# 进入项目目录
cd E:\learn\javaDeveloper\demo

# 启动项目
.\mvnw.cmd spring-boot:run
```

**成功示例**：
```
Started DemoApplication in 3.456 seconds (JVM running for 3.789)
```

### 或使用IDE启动

1. 打开IDEA或Eclipse
2. 导入项目（Maven项目）
3. 找到 `DemoApplication.java`
4. 右键 → Run 'DemoApplication'

---

## 测试项目

### 1. 测试用户注册

打开浏览器或使用Postman：

```bash
curl -X POST http://localhost:8080/api/users/register \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"test\",\"password\":\"123456\",\"email\":\"test@example.com\"}"
```

### 2. 测试用户登录

```bash
curl -X POST http://localhost:8080/api/users/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"admin\",\"password\":\"password123\"}"
```

### 3. 测试查询用户列表

```bash
curl "http://localhost:8080/api/users/list?pageNum=1&pageSize=10"
```

或直接访问：http://localhost:8080/api/users/list

---

## 常见问题

### Q1: net start MySQL80 提示"服务名无效"

**原因**: MySQL服务未安装或名称不同

**解决**:
1. 查看所有服务：`sc query type= service state= all | findstr -i mysql`
2. 找到MySQL服务的真实名称
3. 使用真实名称启动：`net start 实际的服务名`

### Q2: mysql命令找不到

**原因**: MySQL未添加到系统PATH

**解决**:
1. 找到MySQL安装目录的bin文件夹
2. 完整路径执行：`"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql" -u root -p`
3. 或添加到PATH环境变量

### Q3: 密码错误

**解决**:
1. 停止MySQL服务：`net stop MySQL80`
2. 跳过权限表启动：
   ```bash
   cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"
   mysqld --skip-grant-tables --shared-memory
   ```
3. 新开窗口，重置密码：
   ```bash
   mysql -u root
   FLUSH PRIVILEGES;
   ALTER USER 'root'@'localhost' IDENTIFIED BY '123456';
   ```
4. 正常启动MySQL

### Q4: 端口3306被占用

**检查**:
```bash
netstat -ano | findstr :3306
```

**解决**: 停止占用端口的程序或修改MySQL端口

---

## MySQL常用命令

### 服务管理
```bash
# 启动服务
net start MySQL80

# 停止服务
net stop MySQL80

# 重启服务
net stop MySQL80 && net start MySQL80

# 查看服务状态
sc query MySQL80
```

### 数据库操作
```bash
# 连接MySQL
mysql -u root -p123456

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

## 配置MySQL自动启动

### 设置服务自动启动

```bash
# 以管理员身份运行
sc config MySQL80 start= auto
```

### 或使用服务管理器

1. `Win + R` → `services.msc`
2. 找到MySQL80
3. 右键 → 属性 → 启动类型：自动

---

## 快速启动检查清单

- [ ] MySQL服务已启动（`net start MySQL80`）
- [ ] 3306端口被监听（`netstat -an | findstr :3306`）
- [ ] 可以连接MySQL（`mysql -u root -p123456`）
- [ ] 数据库已创建（`SHOW DATABASES;`）
- [ ] 项目配置正确（`application.properties`）
- [ ] 启动Spring Boot项目（`.\mvnw.cmd spring-boot:run`）
- [ ] 访问 http://localhost:8080 测试

---

## 需要帮助？

如果遇到问题，请提供：
1. 错误信息截图
2. MySQL版本
3. Windows版本
4. 已执行的命令

祝使用愉快！
