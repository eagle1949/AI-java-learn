@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo      数据库初始化工具
echo ========================================
echo.

echo [步骤1/3] 查找MySQL程序...
echo.

REM 查找mysql.exe
set MYSQL_CMD=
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
    echo.
    echo 请确保MySQL已安装。
    echo.
    pause
    exit /b 1
)

:mysql_found
echo.
echo [步骤2/3] 测试MySQL连接...
echo.

echo 请输入MySQL root密码：
echo （如果安装时没有设置密码，直接按回车）
echo.
set /p MYSQL_PASS=Password:

echo.
echo 正在连接MySQL...
echo.

REM 测试连接
if "%MYSQL_PASS%"=="" (
    "%MYSQL_CMD%" -u root -e "SELECT VERSION();" >nul 2>&1
) else (
    "%MYSQL_CMD%" -u root -p%MYSQL_PASS% -e "SELECT VERSION();" >nul 2>&1
)

if %errorlevel% neq 0 (
    echo [×] MySQL连接失败！
    echo.
    echo 请检查：
    echo   1. MySQL服务是否已启动（运行"启动MySQL.bat"）
    echo   2. 密码是否正确
    echo   3. root用户是否存在
    echo.
    pause
    exit /b 1
)

echo [√] MySQL连接成功
echo.

REM 创建临时SQL文件
echo [步骤3/3] 创建数据库和导入数据...
echo.

set TEMP_SQL=%TEMP%\init_user_db.sql

REM 生成SQL脚本
(
echo -- 创建数据库
echo CREATE DATABASE IF NOT EXISTS user_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
echo USE user_management;
echo.
echo -- 创建用户表
echo CREATE TABLE IF NOT EXISTS users ^(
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
echo INSERT INTO users ^(username, password, email, nickname, phone^) VALUES
echo ^('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'admin@example.com', '管理员', '13800138000'^),
echo ^('testuser', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'test@example.com', '测试用户', '13800138001'^)
echo ON DUPLICATE KEY UPDATE email=VALUES^(email^);
echo.
echo -- 显示创建的表
echo SHOW TABLES;
echo.
echo -- 查看测试数据
echo SELECT id, username, email, nickname, status FROM users;
) > "%TEMP_SQL%"

REM 执行SQL脚本
if "%MYSQL_PASS%"=="" (
    "%MYSQL_CMD%" -u root < "%TEMP_SQL%"
) else (
    "%MYSQL_CMD%" -u root -p%MYSQL_PASS% < "%TEMP_SQL%"
)

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo          数据库初始化完成！
    echo ========================================
    echo.
    echo 已创建：
    echo   数据库: user_management
    echo   数据表: users
    echo   测试数据: 2条
    echo.
    echo 测试账号（密码都是 password123^)：
    echo   管理员: admin
    echo   普通用户: testuser
    echo.
) else (
    echo.
    echo [!] 数据库初始化可能失败
)

REM 更新项目配置
echo.
echo 更新项目配置...
set PROJECT_PROP=%~dp0src\main\resources\application.properties
if exist "%PROJECT_PROP%" (
    powershell -Command "(gc '%PROJECT_PROP%' -encoding UTF8) -replace 'spring.datasource.password=.*', 'spring.datasource.password=%MYSQL_PASS%' | Out-File -encoding UTF8 '%PROJECT_PROP%'"
    echo [√] 项目配置已更新（密码: %MYSQL_PASS%^）
)

REM 清理临时文件
del "%TEMP_SQL%" 2>nul

echo.
echo 下一步：运行"启动项目.bat"启动Spring Boot项目
echo.
pause
