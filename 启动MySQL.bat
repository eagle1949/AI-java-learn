@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo         MySQL 启动工具
echo ========================================
echo.

REM 检查管理员权限
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 需要管理员权限！
    echo.
    echo 正在申请管理员权限...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit
)

echo [步骤1/4] 正在查找MySQL服务...
echo.

REM 查找所有MySQL相关的服务
set found=0
for %%i in (MySQL90 MySQL84 MySQL83 MySQL82 MySQL81 MySQL80 MySQL57 MySQL) do (
    sc query %%i >nul 2>&1
    if !errorlevel! equ 0 (
        set found=1
        echo [√] 找到服务: %%i
        set MYSQL_SERVICE=%%i
        goto :check_status
    )
)

if %found%==0 (
    echo [×] 未找到MySQL服务！
    echo.
    echo 可能的原因：
    echo 1. MySQL没有安装
    echo 2. MySQL没有安装为Windows服务
    echo.
    echo 解决方案：
    echo.
    echo 方案A: 安装MySQL为Windows服务
    echo ------------------------------------------------
    echo 1. 找到MySQL安装目录，例如：
    echo    C:\Program Files\MySQL\MySQL Server 8.0\bin
    echo.
    echo 2. 在此目录下打开命令提示符（以管理员身份）
    echo.
    echo 3. 执行命令：
    echo    mysqld --install MySQL80
    echo.
    echo 4. 启动服务：
    echo    net start MySQL80
    echo.
    echo ------------------------------------------------
    echo 方案B: 临时启动MySQL（不安装服务）
    echo ------------------------------------------------
    echo 1. 打开命令提示符（以管理员身份）
    echo.
    echo 2. 进入MySQL bin目录：
    echo    cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"
    echo.
    echo 3. 执行命令：
    echo    mysqld --console
    echo.
    echo 注意：此窗口不能关闭，关闭后MySQL会停止
    echo ------------------------------------------------
    echo.
    echo 如需安装MySQL，请访问：
    echo https://dev.mysql.com/downloads/installer/
    echo.
    pause
    exit /b 1
)

:check_status
echo.
echo [步骤2/4] 检查服务状态...
sc query %MYSQL_SERVICE% | find "STATE"
echo.

REM 检查服务是否正在运行
sc query %MYSQL_SERVICE% | find "STATE" | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo [√] MySQL服务已在运行
    goto :test_connection
)

echo [!] MySQL服务未运行，正在启动...
echo.
echo [步骤3/4] 启动MySQL服务...
echo.

REM 尝试启动服务
net start %MYSQL_SERVICE%
if %errorlevel% equ 0 (
    echo [√] MySQL服务启动成功！
    echo.
    REM 等待服务完全启动
    echo 等待MySQL完全初始化...
    timeout /t 3 /nobreak > nul
) else (
    echo [×] MySQL服务启动失败！
    echo.
    echo 错误原因可能是：
    echo 1. 配置文件错误
    echo 2. 数据目录损坏
    echo 3. 端口3306被占用
    echo 4. 权限不足
    echo.
    echo 查看错误日志：
    echo type "C:\ProgramData\MySQL\MySQL Server 8.0\Data\*.err"
    echo.
    echo 尝试手动启动以查看详细错误：
    echo mysqld --console
    echo.
    pause
    exit /b 1
)

:test_connection
echo.
echo [步骤4/4] 测试连接...
echo.

REM 等待MySQL完全就绪
timeout /t 2 /nobreak > nul

REM 检查端口
netstat -an | findstr ":3306" | findstr "LISTENING" >nul
if %errorlevel% equ 0 (
    echo [√] MySQL正在监听端口 3306
) else (
    echo [!] MySQL未监听端口 3306
)

echo.
echo ========================================
echo           启动完成！
echo ========================================
echo.
echo MySQL服务信息：
echo   服务名: %MYSQL_SERVICE%
echo   状态: 正在运行
echo   端口: 3306
echo.
echo 现在可以使用以下命令连接MySQL：
echo.
echo   mysql -u root -p
echo.
echo 然后创建数据库：
echo   CREATE DATABASE user_management;
echo.
echo 或直接运行项目初始化脚本。
echo.
echo 按任意键关闭此窗口...
pause > nul
