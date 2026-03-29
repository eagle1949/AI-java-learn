# 数据库脚本说明

## 使用步骤

1. 创建数据库和表
```bash
mysql -u root -p < sql/01_create_database.sql
mysql -u root -p < sql/02_create_user_table.sql
```

或在MySQL客户端中执行：
```sql
source E:/learn/javaDeveloper/demo/sql/01_create_database.sql
source E:/learn/javaDeveloper/demo/sql/02_create_user_table.sql
```

## 测试账号

默认测试账号（密码都是 `password123`）：
- 管理员：admin / password123
- 普通用户：testuser / password123

## 表结构说明

### users 表
- id: 用户ID（主键，自增）
- username: 用户名（唯一，不能为空）
- password: 密码（使用BCrypt加密）
- email: 邮箱（唯一，不能为空）
- nickname: 昵称
- phone: 手机号
- avatar: 头像URL
- status: 状态（0-禁用，1-启用）
- create_time: 创建时间
- update_time: 更新时间
