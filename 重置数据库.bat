@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo        重置数据库工具
echo ========================================
echo.
echo 此工具将：
echo   1. 删除现有的users表
echo   2. 重新创建users表
echo   3. 插入测试数据
echo.
echo 注意：这将删除现有数据！
echo.
pause

echo.
echo [步骤1/3] 查找MySQL程序...
echo.

set MYSQL_CMD=
for %%i in (
    "C:\Program Files\MySQL\MySQL Server 9.0\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 5.7\bin\mysql.exe"
) do (
    if exist %%i (
        set MYSQL_CMD=%%i
        echo [√] 找到MySQL: %%i
        goto :mysql_found
    )
)

echo [×] 未找到MySQL
pause
exit /b 1

:mysql_found
echo.
echo [步骤2/3] 连接MySQL...
echo.

echo 请输入MySQL root密码：
set /p MYSQL_PASS=Password:

echo.
echo [步骤3/3] 重置数据库...
echo.

REM 创建重置SQL
set TEMP_SQL=%TEMP%\reset_db.sql
(
echo USE user_management;
echo.
echo -- 删除现有表
echo DROP TABLE IF EXISTS users;
echo.
echo -- 创建表
echo CREATE TABLE users ^(
echo     id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
echo     username VARCHAR^(50^) NOT NULL UNIQUE COMMENT '用户名',
echo     password VARCHAR^(255^) NOT NULL COMMENT '密码',
echo     email VARCHAR^(100^) NOT NULL UNIQUE COMMENT '邮箱',
echo     nickname VARCHAR^(50^) COMMENT '昵称',
echo     phone VARCHAR^(20^) COMMENT '手机号',
echo     avatar VARCHAR^(255^) COMMENT '头像URL',
echo     status TINYINT DEFAULT 1 COMMENT '状态',
echo     create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
echo     update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
echo     INDEX idx_username ^(username^),
echo     INDEX idx_email ^(email^)
echo ^) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
echo.
echo -- 插入测试数据
echo INSERT INTO users ^(username, password, email, nickname, phone^) VALUES
echo ^('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'admin@example.com', '管理员', '13800138000'^),
echo ^('testuser', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'test@example.com', '测试用户', '13800138001'^);
echo.
echo -- 显示结果
echo SELECT '重置完成！' as Message;
echo SELECT id, username, email, nickname FROM users;
) > "%TEMP_SQL%"

REM 执行SQL
if "%MYSQL_PASS%"=="" (
    "%MYSQL_CMD%" -u root < "%TEMP_SQL%"
) else (
    "%MYSQL_CMD%" -u root -p%MYSQL_PASS% < "%TEMP_SQL%"
)

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo          重置成功！
    echo ========================================
    echo.
    echo 数据已重置：
    echo   - users表已重新创建
    echo   - 测试数据已插入
    echo.
    echo 测试账号：
    echo   用户名: admin
    echo   密码: password123
    echo.
    echo   用户名: testuser
    echo   密码: password123
    echo.
) else (
    echo.
    echo [!] 重置可能失败，请检查错误信息
)

del "%TEMP_SQL%" 2>nul
echo.
pause
