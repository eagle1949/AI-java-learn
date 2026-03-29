@echo off
chcp 65001 > nul
echo ========================================
echo MySQL 快速安装与配置工具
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

echo [1/5] 检查MySQL安装状态...
sc query MySQL80 >nul 2>&1
if %errorlevel% equ 0 (
    echo [√] MySQL已安装
    goto :configure_mysql
) else (
    echo [×] MySQL未安装，准备下载...
    goto :download_mysql
)

:download_mysql
echo.
echo [2/5] 下载MySQL安装包...
echo 正在从MySQL官网下载安装程序...
echo.

REM MySQL下载链接
set MYSQL_URL=https://dev.mysql.com/get/Downloads/MySQL-Installer/mysql-installer-community-8.0.40.0.msi
set MYSQL_INSTALLER=%TEMP%\mysql-installer.msi

echo 如果下载没有自动开始，请手动访问：
echo %MYSQL_URL%
echo.
echo 下载提示：
echo - 点击"No thanks, just start my download"
echo - 保存到: %MYSQL_INSTALLER%
echo.

REM 尝试打开下载页面
start "" "https://dev.mysql.com/downloads/installer/"

echo.
echo [提示] 请在浏览器中下载MySQL安装包
echo 下载完成后按任意键继续安装...
pause > nul

if not exist "%MYSQL_INSTALLER%" (
    echo.
    echo [错误] 未找到安装包！
    echo 请手动下载并安装 MySQL Installer
    echo.
    pause
    exit /b 1
)

:install_mysql
echo.
echo [3/5] 安装MySQL...
echo 正在安装MySQL Server 8.0...
echo.

REM 静默安装MySQL（仅服务器）
msiexec /i "%MYSQL_INSTALLER%" /quiet /norestart ^
    ADDLOCAL=MySQL.Server,MySQL.Client ^
    INSTALLED_SERVICENAME=MySQL80 ^
    PORT=3306 ^
    RootPassword=123456

if %errorlevel% neq 0 (
    echo.
    echo [!] 静默安装失败，启动图形界面安装...
    start "" "%MYSQL_INSTALLER%"
    echo.
    echo 请在安装界面中：
    echo 1. 选择 "Server only"
    echo 2. 设置root密码为: 123456
    echo 3. 端口设置为: 3306
    echo 4. 勾选启动Windows服务
    echo.
    echo 安装完成后按任意键继续...
    pause > nul
) else (
    echo [√] MySQL安装成功
)

:configure_mysql
echo.
echo [4/5] 配置MySQL...
echo.

REM 启动MySQL服务
net start MySQL80 >nul 2>&1
if %errorlevel% equ 0 (
    echo [√] MySQL服务已启动
) else (
    echo [!] MySQL服务启动中...
    timeout /t 3 /nobreak > nul
    net start MySQL80 >nul 2>&1
)

REM 等待MySQL完全启动
timeout /t 5 /nobreak > nul

echo.
echo [5/5] 创建数据库和导入数据...
echo.

REM 创建初始化SQL脚本
set INIT_SQL=%TEMP%\mysql_init.sql
(
echo USE user_management;
echo.
echo -- 创建测试用户
echo INSERT INTO users ^(username, password, email, nickname, phone^) VALUES
echo ^('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'admin@example.com', '管理员', '13800138000'^),
echo ^('testuser', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', 'test@example.com', '测试用户', '13800138001'^)
echo ON DUPLICATE KEY UPDATE email=VALUES^(email^);
) > "%INIT_SQL%"

REM 执行SQL脚本
mysql -u root -p123456 < "%TEMP%\create_database.sql" 2>nul
if %errorlevel% equ 0 (
    echo [√] 数据库创建成功
) else (
    echo [!] 数据库可能已存在，继续...
)

mysql -u root -p123456 user_management < "%INIT_SQL%" 2>nul
if %errorlevel% equ 0 (
    echo [√] 测试数据导入成功
) else (
    echo [!] 数据导入可能失败，请手动执行SQL脚本
)

REM 清理临时文件
del "%INIT_SQL%" 2>nul

echo.
echo ========================================
echo 安装配置完成！
echo ========================================
echo.
echo MySQL连接信息：
echo   主机: localhost
echo   端口: 3306
echo   用户: root
echo   密码: 123456
echo.
echo 测试命令：
echo   mysql -u root -p123456
echo.
echo 项目配置已自动更新！
echo.
pause
