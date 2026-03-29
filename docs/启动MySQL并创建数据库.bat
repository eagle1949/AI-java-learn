@echo off
chcp 65001 > nul
echo ========================================
echo MySQL 服务启动和配置工具
echo ========================================
echo.

REM 检查是否以管理员身份运行
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 请以管理员身份运行此脚本！
    echo.
    echo 操作步骤：
    echo 1. 右键点击此文件
    echo 2. 选择"以管理员身份运行"
    echo.
    pause
    exit /b 1
)

echo [步骤1/6] 查找MySQL安装路径...
echo.

REM 查找MySQL安装路径
set MYSQL_PATH=
for %%i in (
    "C:\Program Files\MySQL\MySQL Server 9.0\bin"
    "C:\Program Files\MySQL\MySQL Server 8.4\bin"
    "C:\Program Files\MySQL\MySQL Server 8.0\bin"
    "C:\Program Files\MySQL\MySQL Server 5.7\bin"
    "D:\Program Files\MySQL\MySQL Server 8.0\bin"
    "E:\MySQL\MySQL Server 8.0\bin"
) do (
    if exist %%i\mysqld.exe (
        set MYSQL_PATH=%%i
        echo [√] 找到MySQL安装路径: %%i
        goto :found_mysql
    )
)

if "%MYSQL_PATH%"=="" (
    echo [×] 未找到MySQL安装！
    echo.
    echo 请先安装MySQL，推荐下载地址：
    echo https://dev.mysql.com/downloads/mysql/
    echo.
    echo 或下载MySQL Installer：
    echo https://dev.mysql.com/downloads/installer/
    echo.
    pause
    exit /b 1
)

:found_mysql
echo.
echo [步骤2/6] 检查MySQL服务状态...
echo.

REM 检查MySQL服务是否存在
set MYSQL_SERVICE=
for %%i in (MySQL9 MySQL84 MySQL80 MySQL57 MySQL) do (
    sc query %%i >nul 2>&1
    if !errorlevel! equ 0 (
        set MYSQL_SERVICE=%%i
        echo [√] 找到MySQL服务: %%i
        goto :service_exists
    )
)

if "%MYSQL_SERVICE%"=="" (
    echo [!] 未找到MySQL服务，正在安装...
    echo.

    REM 尝试安装MySQL服务
    "%MYSQL_PATH%\mysqld.exe" --install MySQL80
    if %errorlevel% equ 0 (
        echo [√] MySQL服务安装成功
        set MYSQL_SERVICE=MySQL80
    ) else (
        echo [×] MySQL服务安装失败
        echo.
        echo 尝试手动启动MySQL（不作为服务）...
        goto :manual_start
    )
)

:service_exists
echo.
echo [步骤3/6] 启动MySQL服务...
echo.

REM 启动MySQL服务
sc query %MYSQL_SERVICE% | find "STATE" | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo [√] MySQL服务已在运行
) else (
    net start %MYSQL_SERVICE%
    if %errorlevel% equ 0 (
        echo [√] MySQL服务启动成功
    ) else (
        echo [×] MySQL服务启动失败
        echo.
        echo 尝试手动启动MySQL...
        goto :manual_start
    )
)

REM 等待MySQL完全启动
echo 等待MySQL初始化...
timeout /t 5 /nobreak > nul

echo.
echo [步骤4/6] 检查MySQL端口...
echo.

netstat -an | findstr :3306 >nul 2>&1
if %errorlevel% equ 0 (
    echo [√] MySQL正在监听3306端口
) else (
    echo [!] MySQL未监听3306端口，可能启动失败
)

echo.
echo [步骤5/6] 测试MySQL连接...
echo.

REM 尝试连接MySQL（不输入密码）
"%MYSQL_PATH%\mysql.exe" -u root -e "SELECT VERSION();" 2>nul
if %errorlevel% equ 0 (
    echo [√] MySQL连接成功（无需密码）
    set MYSQL_PASSWORD=
) else (
    echo [!] MySQL需要密码验证
    echo.
    echo 请输入MySQL root密码（默认为空或安装时设置的密码）:
    set /p MYSQL_PASSWORD=Password:

    if "%MYSQL_PASSWORD%"=="" (
        REM 尝试空密码
        "%MYSQL_PATH%\mysql.exe" -u root -e "SELECT VERSION();" >nul 2>&1
        if !errorlevel! equ 0 (
            echo [√] MySQL连接成功（空密码）
            set MYSQL_PASSWORD=123456
        ) else (
            echo [×] 连接失败，请检查密码
            goto :end
        )
    ) else (
        "%MYSQL_PATH%\mysql.exe" -u root -p%MYSQL_PASSWORD% -e "SELECT VERSION();" >nul 2>&1
        if !errorlevel! neq 0 (
            echo [×] 密码错误
            goto :end
        )
    )
)

echo.
echo [步骤6/6] 创建数据库和导入数据...
echo.

REM 创建数据库的SQL
set CREATE_DB_SQL=%TEMP%\create_db.sql
(
echo CREATE DATABASE IF NOT EXISTS user_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
echo USE user_management;
echo CREATE TABLE IF NOT EXISTS users ^(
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
echo ^) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
) > "%CREATE_DB_SQL%"

if "%MYSQL_PASSWORD%"=="" (
    "%MYSQL_PATH%\mysql.exe" -u root < "%CREATE_DB_SQL%" 2>nul
) else (
    "%MYSQL_PATH%\mysql.exe" -u root -p%MYSQL_PASSWORD% < "%CREATE_DB_SQL%" 2>nul
)

if %errorlevel% equ 0 (
    echo [√] 数据库创建成功
) else (
    echo [!] 数据库创建可能失败，请手动创建
)

REM 导入测试数据
set INIT_SQL=%TEMP%\init_user_data.sql
(
echo USE user_management;
echo INSERT INTO users ^(username, password, email, nickname, phone^) VALUES
echo ^('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'admin@example.com', '管理员', '13800138000'^),
echo ^('testuser', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'test@example.com', '测试用户', '13800138001'^)
echo ON DUPLICATE KEY UPDATE email=VALUES^(email^);
) > "%INIT_SQL%"

if "%MYSQL_PASSWORD%"=="" (
    "%MYSQL_PATH%\mysql.exe" -u root < "%INIT_SQL%" 2>nul
) else (
    "%MYSQL_PATH%\mysql.exe" -u root -p%MYSQL_PASSWORD% < "%INIT_SQL%" 2>nul
)

if %errorlevel% equ 0 (
    echo [√] 测试数据导入成功
) else (
    echo [!] 测试数据导入可能失败
)

REM 更新项目配置文件
echo.
echo 更新项目配置...
set PROJECT_PROP=E:\learn\javaDeveloper\demo\src\main\resources\application.properties
if exist "%PROJECT_PROP%" (
    powershell -Command "(gc '%PROJECT_PROP%') -replace 'spring.datasource.password=.*', 'spring.datasource.password=%MYSQL_PASSWORD%' | Out-File -encoding UTF8 '%PROJECT_PROP%'"
    echo [√] 项目配置已更新
)

goto :end

:manual_start
echo.
echo ========================================
echo 手动启动MySQL模式
echo ========================================
echo.
echo MySQL将在此窗口运行，关闭窗口将停止MySQL
echo.
echo 启动后，请新开一个窗口执行数据库初始化：
echo   cd "%MYSQL_PATH%"
echo   mysql -u root -p ^< E:\learn\javaDeveloper\demo\docs\init_database.sql
echo.
echo 按Ctrl+C可停止MySQL
echo.
echo 正在启动MySQL...
"%MYSQL_PATH%\mysqld.exe" --console

:end
REM 清理临时文件
del "%CREATE_DB_SQL%" 2>nul
del "%INIT_SQL%" 2>nul

echo.
echo ========================================
echo MySQL配置完成！
echo ========================================
echo.
echo MySQL连接信息：
echo   主机: localhost
echo   端口: 3306
echo   用户: root
echo   密码: %MYSQL_PASSWORD%
echo   数据库: user_management
echo.
echo 测试连接：
echo   cd "%MYSQL_PATH%"
echo   mysql -u root
echo.
echo 下一步：启动Spring Boot项目
echo   cd E:\learn\javaDeveloper\demo
echo   .\mvnw.cmd spring-boot:run
echo.
pause
