@echo off
chcp 65001 > nul
echo ========================================
echo Spring Boot 项目启动脚本
echo ========================================
echo.

REM 检查MySQL是否运行
echo [1/3] 检查MySQL服务...
netstat -an | findstr :3306 >nul 2>&1
if %errorlevel% neq 0 (
    echo [×] MySQL未运行！
    echo.
    echo 请先启动MySQL：
    echo   1. 以管理员身份运行 "启动MySQL.bat"
    echo   或
    echo   2. 手动启动: net start MySQL80
    echo.
    pause
    exit /b 1
)

echo [√] MySQL正在运行
echo.
echo [2/3] 进入项目目录...
cd /d E:\learn\javaDeveloper\demo
if %errorlevel% neq 0 (
    echo [×] 项目目录不存在
    pause
    exit /b 1
)

echo [√] 已进入项目目录
echo.
echo [3/3] 启动Spring Boot项目...
echo.
echo ========================================
echo 项目正在启动，请稍候...
echo ========================================
echo.
echo 启动成功后，请访问：
echo   http://localhost:8080
echo.
echo 按 Ctrl+C 停止项目
echo.

REM 启动项目
call mvnw.cmd spring-boot:run

echo.
echo 项目已停止
pause
