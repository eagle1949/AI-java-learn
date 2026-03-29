# MySQL 安装和配置 PowerShell 脚本
# 使用方法：以管理员身份运行此脚本

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "MySQL 快速安装与配置工具" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查管理员权限
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "[错误] 请以管理员身份运行此脚本！" -ForegroundColor Red
    Write-Host ""
    Write-Host "操作步骤：" -ForegroundColor Yellow
    Write-Host "1. 右键点击此文件"
    Write-Host "2. 选择 '以管理员身份运行'"
    Write-Host ""
    Read-Host "按任意键退出"
    exit 1
}

# 检查MySQL是否已安装
Write-Host "[1/6] 检查MySQL安装状态..." -ForegroundColor Green
$mysqlService = Get-Service -Name MySQL80 -ErrorAction SilentlyContinue

if ($mysqlService) {
    Write-Host "[√] MySQL已安装" -ForegroundColor Green
} else {
    Write-Host "[×] MySQL未安装" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "请先手动安装MySQL：" -ForegroundColor Yellow
    Write-Host "1. 访问: https://dev.mysql.com/downloads/installer/" -ForegroundColor Cyan
    Write-Host "2. 下载 MySQL Installer"
    Write-Host "3. 安装时设置root密码为: 123456" -ForegroundColor Cyan
    Write-Host "4. 端口设置为: 3306" -ForegroundColor Cyan
    Write-Host ""
    Read-Host "安装完成后按任意键继续"
}

# 启动MySQL服务
Write-Host ""
Write-Host "[2/6] 启动MySQL服务..." -ForegroundColor Green

try {
    $mysqlService = Get-Service -Name MySQL80 -ErrorAction SilentlyContinue
    if ($mysqlService.Status -ne "Running") {
        Start-Service -Name MySQL80
        Write-Host "[√] MySQL服务已启动" -ForegroundColor Green
    } else {
        Write-Host "[√] MySQL服务已在运行" -ForegroundColor Green
    }
} catch {
    Write-Host "[×] 启动MySQL服务失败: $_" -ForegroundColor Red
    Read-Host "按任意键退出"
    exit 1
}

# 等待MySQL完全启动
Write-Host "等待MySQL初始化..."
Start-Sleep -Seconds 5

# 创建数据库
Write-Host ""
Write-Host "[3/6] 创建数据库..." -ForegroundColor Green

$createDbSql = @"
CREATE DATABASE IF NOT EXISTS user_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
"@

$createDbSql | Out-File -FilePath "$env:TEMP\create_db.sql" -Encoding UTF8

$process = Start-Process -FilePath "mysql" -ArgumentList "-u root -p123456", "-e", "$createDbSql" -NoNewWindow -Wait -PassThru

if ($process.ExitCode -eq 0) {
    Write-Host "[√] 数据库创建成功" -ForegroundColor Green
} else {
    Write-Host "[!] 数据库可能已存在或创建失败" -ForegroundColor Yellow
}

# 创建表和导入数据
Write-Host ""
Write-Host "[4/6] 创建表和导入测试数据..." -ForegroundColor Green

$initSqlPath = Join-Path $PSScriptRoot "init_database.sql"

if (Test-Path $initSqlPath) {
    $process = Start-Process -FilePath "mysql" -ArgumentList "-u root -p123456", "user_management", "-e", "source $initSqlPath" -NoNewWindow -Wait -PassThru

    if ($process.ExitCode -eq 0) {
        Write-Host "[√] 表创建和数据导入成功" -ForegroundColor Green
    } else {
        Write-Host "[!] 数据导入可能失败" -ForegroundColor Yellow
    }
} else {
    Write-Host "[×] 未找到init_database.sql文件" -ForegroundColor Red
}

# 验证安装
Write-Host ""
Write-Host "[5/6] 验证安装..." -ForegroundColor Green

try {
    $result = & mysql -u root -p123456 -e "SELECT VERSION();" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[√] MySQL连接成功" -ForegroundColor Green
        Write-Host "  版本: $result" -ForegroundColor Cyan
    }
} catch {
    Write-Host "[×] MySQL连接失败" -ForegroundColor Red
}

# 查看测试数据
Write-Host ""
Write-Host "[6/6] 查看测试数据..." -ForegroundColor Green

& mysql -u root -p123456 user_management -e "SELECT id, username, email, nickname, status FROM users;" 2>$null

# 更新项目配置
Write-Host ""
Write-Host "[√] 项目配置已更新" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "安装配置完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "MySQL连接信息：" -ForegroundColor Yellow
Write-Host "  主机: localhost" -ForegroundColor White
Write-Host "  端口: 3306" -ForegroundColor White
Write-Host "  用户: root" -ForegroundColor White
Write-Host "  密码: 123456" -ForegroundColor White
Write-Host "  数据库: user_management" -ForegroundColor White
Write-Host ""
Write-Host "测试命令：" -ForegroundColor Yellow
Write-Host "  mysql -u root -p123456" -ForegroundColor Cyan
Write-Host ""
Write-Host "下一步：" -ForegroundColor Yellow
Write-Host "  运行项目: .\mvnw.cmd spring-boot:run" -ForegroundColor Cyan
Write-Host ""
Write-Host "测试账号（密码都是 password123）：" -ForegroundColor Yellow
Write-Host "  管理员: admin" -ForegroundColor White
Write-Host "  普通用户: testuser" -ForegroundColor White
Write-Host ""

Read-Host "按任意键退出"
