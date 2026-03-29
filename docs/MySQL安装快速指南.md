# MySQL 快速安装指南

## 方式1：使用自动化脚本（推荐）

### 选项A：PowerShell脚本（最简单）

1. **以管理员身份运行PowerShell脚本**

   右键点击 `docs/setup_mysql.ps1` → 选择"使用PowerShell运行"或"以管理员身份运行"

   如果提示执行策略错误，先运行：
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

2. **如果提示MySQL未安装**

   脚本会自动打开MySQL官网下载页面：
   - 点击 "mysql-installer-community-8.0.40.0.msi" 下载
   - 安装时设置root密码为：`123456`
   - 端口：`3306`
   - 勾选启动Windows服务

3. **脚本会自动完成以下操作**
   - ✅ 启动MySQL服务
   - ✅ 创建 `user_management` 数据库
   - ✅ 创建 `users` 表
   - ✅ 导入测试数据
   - ✅ 验证安装

### 选项B：批处理脚本

1. **以管理员身份运行批处理文件**

   右键点击 `docs/MySQL快速安装.bat` → "以管理员身份运行"

2. **按提示操作即可**

---

## 方式2：手动安装（3步完成）

### 步骤1：下载并安装MySQL

1. 访问：https://dev.mysql.com/downloads/installer/
2. 下载：**mysql-installer-community-8.0.40.0.msi**
3. 双击安装
4. 选择安装类型：**Developer Default** 或 **Server only**
5. **重要设置**：
   - Root密码：`123456`
   - 端口：`3306`
   - ✅ 启动Windows服务

### 步骤2：运行初始化脚本

打开PowerShell或CMD，执行：

```bash
cd E:\learn\javaDeveloper\demo\docs
mysql -u root -p123456 < init_database.sql
```

### 步骤3：验证安装

```bash
mysql -u root -p123456
```

进入MySQL后：

```sql
USE user_management;
SELECT * FROM users;
```

应该看到两条测试数据。

---

## 验证安装成功

### 1. 检查MySQL服务

```powershell
# PowerShell
Get-Service -Name MySQL80

# 或CMD
sc query MySQL80
```

状态应该是 `Running`

### 2. 测试连接

```bash
mysql -u root -p123456
```

看到欢迎信息说明成功！

### 3. 查看数据库

```sql
SHOW DATABASES;
-- 应该看到 user_management

USE user_management;
SHOW TABLES;
-- 应该看到 users 表

SELECT id, username, email, nickname FROM users;
-- 应该看到2条测试数据
```

---

## 项目配置已就绪

项目的 `application.properties` 已配置好：

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/user_management
spring.datasource.username=root
spring.datasource.password=123456
```

无需修改，直接运行项目即可！

---

## 常用MySQL命令

```bash
# 启动服务
net start MySQL80

# 停止服务
net stop MySQL80

# 连接MySQL
mysql -u root -p123456

# 直接执行SQL
mysql -u root -p123456 -e "SHOW DATABASES;"

# 导入SQL文件
mysql -u root -p123456 database_name < file.sql
```

---

## 测试账号

MySQL已配置好，测试账号密码都是 `password123`：

- 管理员：`admin`
- 普通用户：`testuser`

---

## 下一步

安装配置完成后，运行项目：

```bash
cd E:\learn\javaDeveloper\demo
.\mvnw.cmd spring-boot:run
```

访问：http://localhost:8080

使用Postman测试API：
- POST http://localhost:8080/api/users/register
- POST http://localhost:8080/api/users/login
- GET http://localhost:8080/api/users/list

---

## 故障排除

### 问题1：无法连接MySQL

**检查服务是否启动**：
```powershell
Get-Service -Name MySQL80
```

如果未运行：
```bash
net start MySQL80
```

### 问题2：密码错误

重置密码（在MySQL命令行）：
```sql
ALTER USER 'root'@'localhost' IDENTIFIED BY '123456';
FLUSH PRIVILEGES;
```

### 问题3：端口被占用

查看占用端口的程序：
```bash
netstat -ano | findstr :3306
```

---

## 需要帮助？

如果遇到问题，请查看：
1. `docs/MySQL安装指南.md` - 详细安装指南
2. `docs/MySQL安装快速指南.md` - 本文档
3. `README.md` - 项目说明
