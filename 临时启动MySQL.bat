@echo off
chcp 65001 > nul
cls
echo.
echo ========================================
echo    临时启动MySQL（不安装服务）
echo ========================================
echo.

echo [步骤1/3] 查找MySQL...
echo.

set MYSQL_PATH=
for %%d in (C D E F G H I J) do (
    for %%v in (9.0 8.4 8.0 5.7) do (
        if exist "%%d:\Program Files\MySQL\MySQL Server %%v\bin\mysqld.exe" (
            set MYSQL_PATH=%%d:\Program Files\MySQL\MySQL Server %%v\bin
            echo [√] 找到MySQL %%v: %%d:\Program Files\MySQL\MySQL Server %%v\
            goto :found
        )
    )
)

if exist "C:\MySQL\bin\mysqld.exe" (
    set MYSQL_PATH=C:\MySQL\bin
    echo [√] 找到MySQL: C:\MySQL\
    goto :found
)

echo [×] 未找到MySQL安装！
echo.
echo 请先安装MySQL：
echo https://dev.mysql.com/downloads/installer/
echo.
pause
exit /b 1

:found
echo.
echo [步骤2/3] 启动MySQL...
echo.
echo 即将启动MySQL服务器...
echo.
echo 重要提示：
echo   - 此窗口不能关闭！
echo   - 关闭窗口后MySQL会停止
echo   - 这是临时启动方式
echo.
echo 启动后，请新开一个窗口创建数据库：
echo   1. 双击 "创建数据库.bat"
echo   2. 或手动执行：mysql -u root -p
echo.
echo 按任意键启动MySQL...
pause > nul

cd /d "%MYSQL_PATH%"
echo.
echo 正在启动MySQL...
echo ========================================
echo.

mysqld --console

REM 如果MySQL退出，显示提示
echo.
echo ========================================
echo MySQL已停止
echo.
echo 如需重新启动，请再次运行此脚本
echo.
pause
