# 用户管理系统 API 文档

## 项目说明

这是一个基于Spring Boot的用户管理系统，提供用户注册、登录、查询、更新和删除等功能。

## 技术栈

- Spring Boot 4.0.5
- Spring Data JPA
- MySQL 8.0
- Lombok
- Validation

## 数据库配置

请先创建数据库并执行SQL脚本：

```bash
mysql -u root -p < sql/01_create_database.sql
mysql -u root -p < sql/02_create_user_table.sql
```

## API接口

### 基础URL
```
http://localhost:8080/api/users
```

### 1. 用户注册

**请求：**
```http
POST /api/users/register
Content-Type: application/json

{
  "username": "testuser",
  "password": "password123",
  "email": "test@example.com",
  "nickname": "测试用户",
  "phone": "13800138000"
}
```

**响应：**
```json
{
  "code": 200,
  "message": "注册成功",
  "data": {
    "id": 1,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户",
    "phone": "13800138000",
    "avatar": null,
    "status": 1,
    "createTime": "2024-01-01T10:00:00",
    "updateTime": "2024-01-01T10:00:00"
  }
}
```

### 2. 用户登录

**请求：**
```http
POST /api/users/login
Content-Type: application/json

{
  "username": "testuser",
  "password": "password123"
}
```

**响应：**
```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "id": 1,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户",
    "phone": "13800138000",
    "avatar": null,
    "status": 1,
    "createTime": "2024-01-01T10:00:00",
    "updateTime": "2024-01-01T10:00:00"
  }
}
```

### 3. 查询用户详情

**请求：**
```http
GET /api/users/1
```

**响应：**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户",
    "phone": "13800138000",
    "avatar": null,
    "status": 1,
    "createTime": "2024-01-01T10:00:00",
    "updateTime": "2024-01-01T10:00:00"
  }
}
```

### 4. 分页查询用户列表

**请求：**
```http
GET /api/users/list?pageNum=1&pageSize=10&username=test&status=1
```

**查询参数：**
- `pageNum`: 页码（默认1）
- `pageSize`: 每页大小（默认10）
- `username`: 用户名（模糊查询）
- `email`: 邮箱（模糊查询）
- `nickname`: 昵称（模糊查询）
- `status`: 状态（0-禁用，1-启用）

**响应：**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "username": "testuser",
        "email": "test@example.com",
        "nickname": "测试用户",
        "phone": "13800138000",
        "avatar": null,
        "status": 1,
        "createTime": "2024-01-01T10:00:00",
        "updateTime": "2024-01-01T10:00:00"
      }
    ],
    "total": 1,
    "current": 1,
    "size": 10,
    "pages": 1
  }
}
```

### 5. 更新用户信息

**请求：**
```http
PUT /api/users/1
Content-Type: application/json

{
  "username": "testuser",
  "password": "newpassword123",
  "email": "newemail@example.com",
  "nickname": "新昵称",
  "phone": "13900139000"
}
```

**响应：**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "username": "testuser",
    "email": "newemail@example.com",
    "nickname": "新昵称",
    "phone": "13900139000",
    "avatar": null,
    "status": 1,
    "createTime": "2024-01-01T10:00:00",
    "updateTime": "2024-01-01T11:00:00"
  }
}
```

### 6. 删除用户

**请求：**
```http
DELETE /api/users/1
```

**响应：**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

## 错误响应

所有错误响应格式如下：

```json
{
  "code": 500,
  "message": "错误信息",
  "data": null
}
```

## 测试账号

默认测试账号（密码都是 `password123`）：
- 管理员：admin / password123
- 普通用户：testuser / password123

## 启动项目

1. 确保MySQL已启动并创建了数据库
2. 修改 `application.properties` 中的数据库连接信息
3. 运行项目：
   ```bash
   mvn spring-boot:run
   ```
4. 访问 `http://localhost:8080`

## 使用Postman测试

可以导入以下环境变量：
- `base_url`: http://localhost:8080

然后使用上述API进行测试。
