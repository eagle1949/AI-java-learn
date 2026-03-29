@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo      Spring Boot 项目启动工具
echo ========================================
echo.

echo [检查] 正在检查MySQL服务...
netstat -an | findstr ":3306" | findstr "LISTENING" >nul
if %errorlevel% neq 0 (
    echo [×] MySQL未运行！
    echo.
    echo 请先启动MySQL：
    echo   1. 双击运行 "启动MySQL.bat"
    echo   2. 或手动启动: net start MySQL80
    echo.
    echo 按任意键退出...
    pause > nul
    exit /b 1
)

echo [√] MySQL正在运行
echo.
echo [准备] 进入项目目录...
cd /d "%~dp0"
if %errorlevel% neq 0 (
    echo [×] 无法进入项目目录
    pause
    exit /b 1
)

echo [√] 已进入项目目录
echo.
echo ========================================
echo      正在启动 Spring Boot 项目
echo ========================================
echo.
echo 启动中，请稍候...
echo.
echo 启动成功后，访问以下地址：
echo   http://localhost:8080
echo.
echo API文档：API.md
echo.
echo 提示：按 Ctrl+C 可停止项目
echo.
echo ========================================
echo.

REM 检查Maven Wrapper是否存在
if exist mvnw.cmd (
    call mvnw.cmd spring-boot:run
) else if exist mvnw (
    call mvnw spring-boot:run
) else (
    echo [×] 未找到Maven，请确保项目配置正确
    echo.
    echo 尝试使用IDE启动项目：
    echo   1. 用IDEA打开项目
    echo   2. 找到 DemoApplication.java
    echo   3. 右键运行
    echo.
    pause
)

echo.
echo 项目已停止
pause
