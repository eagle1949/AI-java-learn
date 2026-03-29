# Spring Boot + MyBatis 用户管理系统

> 适合有 Java 基础，想学习 Spring Boot + MyBatis 开发的同学

[![Spring](https://img.shields.io/badge/Spring%20Boot-4.0.5-brightgreen.svg)](https://spring.io/projects/spring-boot)
[![MyBatis](https://img.shields.io/badge/MyBatis-3.0.3-blue.svg)](https://mybatis.org/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0+-orange.svg)](https://www.mysql.com/)
[![JDK](https://img.shields.io/badge/JDK-17+-red.svg)](https://openjdk.org/)

## 📖 项目简介

这是一个基于 **Spring Boot + MyBatis** 的用户管理系统示例项目，代码结构清晰，注释详细，非常适合 Java 开发学习。

**完整的学习指南**：👉 [**学习指南.md**](./学习指南.md)

---

## ✨ 项目功能

- ✅ **用户注册** - 支持用户名、邮箱唯一性校验
- ✅ **用户登录** - BCrypt 密码加密
- ✅ **用户列表查询** - 支持分页、多条件查询
- ✅ **用户详情查询** - 根据 ID 查询用户
- ✅ **用户信息更新** - 支持修改用户信息
- ✅ **用户删除** - 支持删除用户

---

## 🛠 技术栈

| 技术 | 版本 | 说明 |
|------|------|------|
| **Spring Boot** | 4.0.5 | 基础框架 |
| **Spring MVC** | - | Web 层框架 |
| **MyBatis** | 3.0.3 | ORM 框架 |
| **MyBatis Spring Boot Starter** | 3.0.3 | MyBatis 集成 |
| **Spring Security** | - | 安全框架（密码加密） |
| **MySQL** | 8.0+ | 关系型数据库 |
| **Lombok** | - | 简化 Java 代码 |
| **Jakarta Validation** | - | 参数校验 |
| **Maven** | - | 项目管理工具 |

---

## 📁 项目结构

```
demo/
├── src/main/java/com/example/demo/
│   ├── DemoApplication.java          # ⭐ 启动入口
│   ├── entity/                       # 实体类层
│   │   └── User.java                 # 用户实体
│   ├── dto/                          # 数据传输对象层
│   │   ├── Result.java               # 统一响应格式
│   │   ├── PageResult.java           # 分页结果
│   │   ├── UserRegisterRequest.java  # 注册请求
│   │   ├── UserLoginRequest.java     # 登录请求
│   │   ├── UserQueryRequest.java     # 查询请求
│   │   └── UserResponse.java         # 用户响应
│   ├── mapper/                       # 数据访问层
│   │   └── UserMapper.java           # 用户 Mapper
│   ├── service/                      # 业务逻辑层
│   │   ├── UserService.java          # 用户服务接口
│   │   └── impl/
│   │       └── UserServiceImpl.java  # 用户服务实现
│   ├── controller/                   # 控制层
│   │   └── UserController.java       # 用户控制器
│   └── config/                       # 配置类
│       ├── SecurityConfig.java       # 安全配置
│       └── MyBatisConfig.java        # MyBatis 配置
├── src/main/resources/
│   ├── application.properties        # ⭐ 配置文件
│   └── mapper/
│       └── UserMapper.xml            # ⭐ SQL 映射文件
├── pom.xml                           # Maven 配置
├── 学习指南.md                       # 📚 详细学习文档
└── README.md                         # 本文档
```

### 分层架构说明

```
┌─────────────────────────────────────────┐
│         Controller 层                    │
│    职责：接收 HTTP 请求，返回响应         │
└──────────────┬──────────────────────────┘
               │ 调用
               ↓
┌─────────────────────────────────────────┐
│          Service 层                      │
│    职责：处理业务逻辑、事务管理           │
└──────────────┬──────────────────────────┘
               │ 调用
               ↓
┌─────────────────────────────────────────┐
│           Mapper 层                      │
│    职责：执行 SQL，操作数据库             │
└──────────────┬──────────────────────────┘
               │ 操作
               ↓
┌─────────────────────────────────────────┐
│            Database                      │
└─────────────────────────────────────────┘
```

---

## 🚀 快速开始

### 1. 环境要求

- ✅ **JDK 17+**
- ✅ **Maven 3.6+**
- ✅ **MySQL 8.0+**

检查版本：
```bash
java -version
mvn -version
mysql --version
```

### 2. 创建数据库

```sql
-- 创建数据库
CREATE DATABASE user_management;

-- 使用数据库
USE user_management;

-- 创建用户表
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password VARCHAR(100) NOT NULL COMMENT '密码（加密）',
    email VARCHAR(100) NOT NULL UNIQUE COMMENT '邮箱',
    nickname VARCHAR(50) COMMENT '昵称',
    phone VARCHAR(20) COMMENT '手机号',
    avatar VARCHAR(255) COMMENT '头像URL',
    status TINYINT DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';
```

### 3. 修改数据库配置

编辑 `src/main/resources/application.properties`：

```properties
# 修改成你自己的数据库账号密码
spring.datasource.url=jdbc:mysql://localhost:3306/user_management?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai
spring.datasource.username=root
spring.datasource.password=你的密码
```

### 4. 启动项目

**方式一：使用 IDEA（推荐）**
```
右键 DemoApplication.java → Run 'DemoApplication'
```

**方式二：使用 Maven**
```bash
mvn spring-boot:run
```

### 5. 验证启动

看到控制台输出以下内容表示启动成功：
```
Started DemoApplication in 3.456 seconds
```

---

## 📡 API 接口

### 基础信息

- **基础 URL**：`http://localhost:8081`
- **Content-Type**：`application/json`

### 接口列表

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/users/register | 用户注册 |
| POST | /api/users/login | 用户登录 |
| GET | /api/users/{id} | 查询用户详情 |
| GET | /api/users | 分页查询用户列表 |
| PUT | /api/users/{id} | 更新用户信息 |
| DELETE | /api/users/{id} | 删除用户 |

### 接口示例

#### 1. 用户注册

```http
POST http://localhost:8081/api/users/register
Content-Type: application/json

{
  "username": "zhangsan",
  "password": "123456",
  "email": "zhangsan@example.com",
  "nickname": "张三"
}
```

**响应**：
```json
{
  "code": 200,
  "message": "成功",
  "data": {
    "id": 1,
    "username": "zhangsan",
    "email": "zhangsan@example.com",
    "nickname": "张三",
    "status": 1
  }
}
```

#### 2. 用户登录

```http
POST http://localhost:8081/api/users/login
Content-Type: application/json

{
  "username": "zhangsan",
  "password": "123456"
}
```

#### 3. 分页查询用户列表

```http
GET http://localhost:8081/api/users?pageNum=1&pageSize=10
```

#### 4. 查询用户详情

```http
GET http://localhost:8081/api/users/1
```

---

## 🎯 学习要点

### 1. Spring Boot 核心概念

- **依赖注入**（IoC/DI）
- **自动配置**
- **注解的使用**（`@RestController`、`@Service`、`@Mapper`）

### 2. 分层架构

- **Controller 层**：处理 HTTP 请求和响应
- **Service 层**：业务逻辑处理
- **Mapper 层**：数据访问
- **DTO**：数据传输对象，隔离内部实体

### 3. MyBatis 使用

- **接口式编程**
- **XML 映射文件**
- **动态 SQL**（`<if>`、`<where>`）
- **结果映射**（`resultMap`）

### 4. 安全最佳实践

- 密码使用 BCrypt 加密存储
- 输入参数验证
- SQL 注入防护（使用 MyBatis 参数绑定）

---

## ❓ 常见问题

### 1. 启动报错 "Access denied for user"

**原因**：数据库用户名或密码错误

**解决**：检查 `application.properties` 中的配置
```properties
spring.datasource.username=root
spring.datasource.password=你的正确密码
```

### 2. 启动报错 "Unknown database 'user_management'"

**原因**：数据库不存在

**解决**：
```sql
CREATE DATABASE user_management;
```

### 3. 接口返回 404

**原因**：路径错误

**解决**：
- 检查请求路径是否正确
- 检查 Controller 上的 `@RequestMapping` 注解

### 4. MyBatis 找不到 Mapper

**原因**：包扫描路径错误

**解决**：确保主类上有 `@MapperScan` 注解
```java
@MapperScan("com.example.demo.mapper")
```

### 5. Maven 依赖下载慢

**解决**：在 `pom.xml` 中添加阿里云镜像
```xml
<repositories>
    <repository>
        <id>aliyun</id>
        <url>https://maven.aliyun.com/repository/public</url>
    </repository>
</repositories>
```

---

## 📚 学习资源

### 官方文档
- [Spring Boot 官方文档](https://spring.io/projects/spring-boot)
- [MyBatis 官方文档](https://mybatis.org/mybatis-3/zh/index.html)
- [MySQL 官方文档](https://dev.mysql.com/doc/)

### 推荐阅读
- 📖 **[学习指南.md](./学习指南.md)** - 本项目的详细学习教程
- 📖 [Spring Boot 实战](https://book.douban.com/subject/26889481/)
- 📖 [MyBatis 从入门到精通](https://book.douban.com/subject/26755962/)

### 视频教程
- [尚硅谷 Spring Boot 教程](https://www.bilibili.com/video/BV19K4y1L7MT)
- [黑马程序员 Spring Boot](https://www.bilibili.com/video/BV15b411u7sP)

---

## 🎓 下一步学习建议

- [ ] **添加 JWT 认证**：实现基于 Token 的认证
- [ ] **添加权限控制**：实现基于角色的权限管理（RBAC）
- [ ] **添加日志**：使用 SLF4J 记录操作日志
- [ ] **添加缓存**：使用 Redis 缓存热点数据
- [ ] **添加单元测试**：编写 JUnit 测试用例
- [ ] **添加 API 文档**：集成 Swagger 自动生成 API 文档
- [ ] **添加异常处理**：统一异常处理机制
- [ ] **添加数据校验**：使用 Validation 进行参数校验

---

## 📝 License

MIT License

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

**开始学习**：👉 [**学习指南.md**](./学习指南.md)
