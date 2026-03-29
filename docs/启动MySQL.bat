@echo off
chcp 65001 > nul
echo ========================================
echo MySQL 启动脚本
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

echo [1/4] 查找MySQL服务...
for %%i in (MySQL80 MySQL57 MySQL MySQL9) do (
    sc query %%i >nul 2>&1
    if !errorlevel! equ 0 (
        echo [√] 找到MySQL服务: %%i
        set MYSQL_SERVICE=%%i
        goto :found_service
    )
)

echo [×] 未找到MySQL服务
echo.
echo 请先安装MySQL或手动启动MySQL
echo.
pause
exit /b 1

:found_service
echo.
echo [2/4] 启动MySQL服务...
net start %MYSQL_SERVICE%
if %errorlevel% equ 0 (
    echo [√] MySQL服务启动成功
) else (
    echo [!] MySQL服务启动失败或已在运行
)

echo.
echo [3/4] 检查MySQL端口...
netstat -an | findstr :3306 >nul 2>&1
if %errorlevel% equ 0 (
    echo [√] MySQL正在监听3306端口
) else (
    echo [!] 3306端口未被占用
)

echo.
echo [4/4] 创建数据库...
echo 正在查找MySQL安装路径...

REM 常见的MySQL路径
for %%i in (
    "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 9.0\bin\mysql.exe"
    "C:\Program Files\MySQL\MySQL Server 5.7\bin\mysql.exe"
    "C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin\mysql.exe"
) do (
    if exist %%i (
        set MYSQL_PATH=%%~dpi
        echo [√] 找到MySQL: %%i
        goto :create_database
    )
)

echo [!] 未找到MySQL安装路径
echo 请手动执行以下命令创建数据库：
echo.
echo mysql -u root -p123456 ^< E:\learn\javaDeveloper\demo\docs\init_database.sql
echo.
goto :end

:create_database
echo.
echo 正在创建数据库和导入数据...
"%MYSQL_PATH%mysql" -u root -p123456 < E:\learn\javaDeveloper\demo\docs\init_database.sql 2>nul
if %errorlevel% equ 0 (
    echo [√] 数据库创建成功
) else (
    echo [!] 数据库创建可能失败，请检查密码是否正确
)

:end
echo.
echo ========================================
echo MySQL启动完成！
echo ========================================
echo.
echo 服务名: %MYSQL_SERVICE%
echo 用户: root
echo 密码: 123456
echo 端口: 3306
echo 数据库: user_management
echo.
echo 测试连接：
echo     "%MYSQL_PATH%mysql" -u root -p123456
echo.
echo 下一步：启动Spring Boot项目
echo     cd E:\learn\javaDeveloper\demo
echo     .\mvnw.cmd spring-boot:run
echo.
pause
