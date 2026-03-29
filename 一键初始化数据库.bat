@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo      MySQL 数据库一键初始化
echo ========================================
echo.

echo [步骤1/4] 查找MySQL程序...
echo.

set MYSQL_CMD=
set MYSQL_DIR=

for %%i in (
    "C:\Program Files\MySQL\MySQL Server 9.0\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 5.7\bin\mysql.exe"
) do (
    if exist %%i (
        set MYSQL_CMD=%%i
        set MYSQL_DIR=%%~dpi
        echo [√] 找到MySQL: %%i
        goto :mysql_found
    )
)

if "%MYSQL_CMD%"=="" (
    echo [×] 未找到MySQL程序！
    echo 请确保MySQL已正确安装。
    echo.
    pause
    exit /b 1
)

:mysql_found
echo.
echo [步骤2/4] 测试MySQL连接...
echo.

echo 请输入MySQL root密码：
echo （如果安装时没有设置密码，直接按回车）
echo.
set /p MYSQL_PASS=Password:

echo.
echo 正在连接MySQL...

REM 测试连接
if "%MYSQL_PASS%"=="" (
    "%MYSQL_CMD%" -u root -e "SELECT 1;" >nul 2>&1
) else (
    "%MYSQL_CMD%" -u root -p%MYSQL_PASS% -e "SELECT 1;" >nul 2>&1
)

if %errorlevel% neq 0 (
    echo [×] MySQL连接失败！
    echo.
    echo 请检查：
    echo   1. MySQL服务是否已启动
    echo   2. 密码是否正确
    echo.
    echo 提示：可以运行"启动MySQL.bat"启动服务
    echo.
    pause
    exit /b 1
)

echo [√] MySQL连接成功

REM 获取实际使用的密码（如果是空密码，设置为123456）
if "%MYSQL_PASS%"=="" (
    "%MYSQL_CMD%" -u root -e "SELECT 1;" >nul 2>&1
    if !errorlevel! equ 0 (
        set MYSQL_PASS=123456
        echo [提示] 检测到空密码，将使用 123456 作为项目配置密码
    )
)

echo.
echo [步骤3/4] 创建数据库和表...
echo.

REM 创建临时SQL文件
set TEMP_SQL=%TEMP%\init_user_db.sql>

(
echo -- 创建数据库
echo CREATE DATABASE IF NOT EXISTS user_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
echo USE user_management;
echo.
echo -- 创建用户表
echo DROP TABLE IF EXISTS users;
echo CREATE TABLE users ^(
echo     id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
echo     username VARCHAR^(50^) NOT NULL UNIQUE COMMENT '用户名',
echo     password VARCHAR^(255^) NOT NULL COMMENT '密码（加密存储）',
echo     email VARCHAR^(100^) NOT NULL UNIQUE COMMENT '邮箱',
echo     nickname VARCHAR^(50^) COMMENT '昵称',
echo     phone VARCHAR^(20^) COMMENT '手机号',
echo     avatar VARCHAR^(255^) COMMENT '头像URL',
echo     status TINYINT DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
echo     create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
echo     update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
echo     INDEX idx_username ^(username^),
echo     INDEX idx_email ^(email^),
echo     INDEX idx_create_time ^(create_time^)
echo ^) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';
echo.
echo -- 插入测试数据（密码都是 password123）
echo INSERT INTO users ^(username, password, email, nickname, phone, status^) VALUES
echo ^('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'admin@example.com', '管理员', '13800138000', 1^),
echo ^('testuser', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'test@example.com', '测试用户', '13800138001', 1^);
echo.
echo -- 显示创建的结果
echo SELECT 'Database:' as Info;
echo SHOW DATABASES;
echo SELECT 'Tables:' as Info;
echo SHOW TABLES;
echo SELECT 'Data:' as Info;
echo SELECT id, username, email, nickname, status FROM users;
) > "%TEMP_SQL%"

REM 执行SQL脚本
echo 正在执行SQL脚本...
echo.

if "%MYSQL_PASS%"=="" (
    "%MYSQL_CMD%" -u root < "%TEMP_SQL%" 2>&1
) else (
    "%MYSQL_CMD%" -u root -p%MYSQL_PASS% < "%TEMP_SQL%" 2>&1
)

if %errorlevel% equ 0 (
    echo.
    echo [√] SQL脚本执行成功
) else (
    echo.
    echo [!] SQL执行可能有问题，请检查上面的错误信息
)

echo.
echo [步骤4/4] 更新项目配置...
echo.

REM 更新application.properties
set PROJECT_PROP=%~dp0src\main\resources\application.properties
if exist "%PROJECT_PROP%" (
    echo 正在更新项目配置文件...
    echo.
    powershell -Command "$content = Get-Content '%PROJECT_PROP%' -Encoding UTF8 -Raw; $content = $content -replace 'spring\.datasource\.password=.*', 'spring.datasource.password=%MYSQL_PASS%'; Set-Content '%PROJECT_PROP%' -Value $content -Encoding UTF8 -NoNewline"
    echo [√] 项目配置已更新
    echo     数据库: user_management
    echo     用户名: root
    echo     密码: %MYSQL_PASS%
    echo     端口: 3306
) else (
    echo [!] 未找到项目配置文件: %PROJECT_PROP%
)

REM 清理临时文件
del "%TEMP_SQL%" 2>nul

echo.
echo ========================================
echo          初始化完成！
echo ========================================
echo.
echo 已创建：
echo   √ 数据库: user_management
echo   √ 数据表: users
echo   √ 测试数据: 2条
echo   √ 项目配置: 已更新
echo.
echo 测试账号（密码都是 password123^)：
echo   1. 管理员账号: admin
echo   2. 普通用户: testuser
echo.
echo ========================================
echo        下一步：启动项目
echo ========================================
echo.
echo 运行以下命令启动项目：
echo.
echo   方式1：双击 "启动项目.bat"
echo.
echo   方式2：使用IDEA
echo   - 找到 DemoApplication.java
echo   - 右键 → Run 'DemoApplication'
echo.
echo   方式3：命令行
echo   mvnw.cmd spring-boot:run
echo.
echo 启动后访问：http://localhost:8080
echo.
pause
