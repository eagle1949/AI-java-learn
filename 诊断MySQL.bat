@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo      MySQL 安装诊断工具
echo ========================================
echo.

echo [诊断1/5] 检查MySQL安装目录...
echo.

set MYSQL_FOUND=0
set MYSQL_PATH=

REM 检查常见的MySQL安装位置
for %%d in (C D E F G H I J) do (
    if exist %%d:\ (
        for %%v in (9.0 8.4 8.0 5.7) do (
            if exist "%%d:\Program Files\MySQL\MySQL Server %%v\bin\mysqld.exe" (
                set MYSQL_FOUND=1
                set MYSQL_PATH=%%d:\Program Files\MySQL\MySQL Server %%v\bin
                echo [√] 找到MySQL %%v: %%d:\Program Files\MySQL\MySQL Server %%v\
                goto :mysql_found
            )
        )
    )
)

REM 检查自定义安装位置
if exist "C:\MySQL\bin\mysqld.exe" (
    set MYSQL_FOUND=1
    set MYSQL_PATH=C:\MySQL\bin
    echo [√] 找到MySQL: C:\MySQL\
    goto :mysql_found
)

if %MYSQL_FOUND%==0 (
    echo [×] 未找到MySQL安装！
    echo.
    goto :not_installed
)

:mysql_found
echo.
echo [诊断2/5] 检查MySQL服务...
echo.

set SERVICE_FOUND=0
for %%i in (MySQL90 MySQL84 MySQL83 MySQL82 MySQL81 MySQL80 MySQL57 MySQL) do (
    sc query %%i >nul 2>&1
    if !errorlevel! equ 0 (
        set SERVICE_FOUND=1
        set MYSQL_SERVICE=%%i
        echo [√] 找到MySQL服务: %%i
        goto :service_found
    )
)

if %SERVICE_FOUND%==0 (
    echo [!] MySQL已安装，但没有安装为Windows服务
    echo.
    echo MySQL安装路径: %MYSQL_PATH%
    echo.
    goto :install_service
)

:service_found
echo.
echo [诊断3/5] 检查服务状态...
echo.
sc query %MYSQL_SERVICE% | find "STATE"
echo.

sc query %MYSQL_SERVICE% | find "STATE" | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo [√] MySQL服务正在运行
    goto :test_connection
) else (
    echo [!] MySQL服务未运行
    echo.
    goto :start_service
)

:not_installed
echo ========================================
echo          MySQL 未安装
echo ========================================
echo.
echo 你的电脑上没有安装MySQL！
echo.
echo 推荐安装方式：
echo.
echo 方式1：MySQL Installer（推荐，最简单）
echo ----------------------------------------------------------
echo 1. 访问: https://dev.mysql.com/downloads/installer/
echo 2. 下载: mysql-installer-community-8.0.40.0.msi
echo 3. 双击安装
echo 4. 选择 "Developer Default" 或 "Server only"
echo 5. 设置root密码: 建议设置为 123456
echo 6. 端口: 3306
echo 7. 勾选 "Start the MySQL Server at System Startup"
echo.
echo 方式2：使用 Chocolatey（需要先安装Chocolatey）
echo ----------------------------------------------------------
echo 以管理员身份打开PowerShell，执行：
echo   choco install mysql -y
echo.
echo 方式3：手动下载 ZIP 版本
echo ----------------------------------------------------------
echo 1. 访问: https://dev.mysql.com/downloads/mysql/
echo 2. 下载: mysql-8.0.xx-winx64.zip
echo 3. 解压到: C:\mysql
echo 4. 手动配置和启动（较复杂）
echo.
echo ========================================
echo.
echo 下载完成后，请重新运行此脚本。
echo.
pause
exit /b 0

:install_service
echo ========================================
echo      安装MySQL为Windows服务
echo ========================================
echo.
echo MySQL已安装，但没有安装为服务。
echo.
echo 现在为你安装MySQL服务...
echo.

cd /d "%MYSQL_PATH%"
mysqld --install MySQL80
if %errorlevel% equ 0 (
    echo [√] MySQL服务安装成功！
    set MYSQL_SERVICE=MySQL80
    goto :start_service
) else (
    echo [×] MySQL服务安装失败
    echo.
    echo 可能的原因：
    echo 1. 已存在MySQL服务
    echo 2. 权限不足
    echo 3. 配置文件错误
    echo.
    echo 尝试查看已存在的服务：
    for %%i in (MySQL90 MySQL84 MySQL83 MySQL82 MySQL81 MySQL80 MySQL57 MySQL) do (
        sc query %%i >nul 2>&1
        if !errorlevel! equ 0 (
            echo   - %%i
        )
    )
    echo.
    echo 如果已有服务，请手动启动：
    echo   net start 服务名
    echo.
    pause
    exit /b 1
)

:start_service
echo.
echo ========================================
echo        启动MySQL服务
echo ========================================
echo.
echo 正在启动MySQL服务...
echo.

net start %MYSQL_SERVICE%
if %errorlevel% equ 0 (
    echo [√] MySQL服务启动成功！
    echo.
    echo 等待MySQL完全初始化...
    timeout /t 5 /nobreak > nul
    goto :test_connection
) else (
    echo [×] MySQL服务启动失败
    echo.
    echo 错误代码: %errorlevel%
    echo.
    echo 可能的原因：
    echo 1. 端口3306被占用
    echo 2. 配置文件错误
    echo 3. 数据目录损坏
    echo.
    echo 尝试手动启动查看详细错误：
    echo   cd "%MYSQL_PATH%"
    echo   mysqld --console
    echo.
    pause
    exit /b 1
)

:test_connection
echo.
echo [诊断4/5] 测试MySQL连接...
echo.

timeout /t 2 /nobreak > nul
netstat -an | findstr ":3306" | findstr "LISTENING" >nul
if %errorlevel% equ 0 (
    echo [√] MySQL正在监听端口 3306
) else (
    echo [!] MySQL未监听端口 3306
)

REM 尝试连接MySQL
"%MYSQL_PATH%\mysql.exe" -u root -e "SELECT VERSION();" >nul 2>&1
if %errorlevel% equ 0 (
    echo [√] 可以无密码连接MySQL
    set MYSQL_PASS=
) else (
    echo [!] MySQL需要密码
    set MYSQL_PASS=1
)

echo.
echo [诊断5/5] 生成报告...
echo.

echo ========================================
echo          诊断报告
echo ========================================
echo.
echo MySQL安装: 是
echo 安装路径: %MYSQL_PATH%
echo 服务名称: %MYSQL_SERVICE%
echo 服务状态: 正在运行
echo 监听端口: 3306
echo.

if %MYSQL_PASS%==1 (
    echo 连接方式: mysql -u root -p
    echo 密码提示: 需要输入安装时设置的密码
) else (
    echo 连接方式: mysql -u root
    echo 密码提示: 无需密码
)

echo.
echo ========================================
echo           下一步操作
echo ========================================
echo.
echo 1. 创建数据库：
echo    双击运行 "创建数据库.bat"
echo.
echo 2. 启动项目：
echo    双击运行 "启动项目.bat"
echo.
pause
exit /b 0
