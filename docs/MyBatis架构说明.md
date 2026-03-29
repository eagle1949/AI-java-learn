# MyBatis 架构说明

## 架构对比

### 之前（Spring Data JPA）
```
Controller → Service → Repository（JPA自动实现）
```

### 现在（MyBatis + Mapper.xml）
```
Controller → Service → Mapper接口 → Mapper.xml（SQL）
```

---

## 项目结构

```
demo/
├── src/main/java/com/example/demo/
│   ├── config/
│   │   ├── MyBatisConfig.java         # MyBatis配置
│   │   └── SecurityConfig.java        # 安全配置
│   ├── controller/
│   │   └── UserController.java        # 控制器
│   ├── dto/
│   │   ├── PageResult.java            # 分页结果
│   │   ├── Result.java                # 统一响应
│   │   ├── UserLoginRequest.java      # 登录请求
│   │   ├── UserQueryRequest.java      # 查询请求
│   │   ├── UserRegisterRequest.java   # 注册请求
│   │   └── UserResponse.java          # 用户响应
│   ├── entity/
│   │   └── User.java                  # 用户实体（无JPA注解）
│   ├── mapper/
│   │   └── UserMapper.java            # Mapper接口
│   ├── service/
│   │   ├── UserService.java           # 服务接口
│   │   └── impl/
│   │       └── UserServiceImpl.java   # 服务实现
│   └── DemoApplication.java           # 启动类
├── src/main/resources/
│   ├── mapper/
│   │   └── UserMapper.xml             # SQL映射文件
│   └── application.properties         # 配置文件
```

---

## 核心组件说明

### 1. Mapper 接口（对应 DAO 层）

**位置**: `src/main/java/com/example/demo/mapper/UserMapper.java`

```java
@Mapper
public interface UserMapper {
    User selectById(@Param("id") Long id);
    User selectByUsername(@Param("username") String username);
    int insert(User user);
    int update(User user);
    int deleteById(@Param("id") Long id);
    List<User> selectList(User user);
    int count(User user);
}
```

**特点**:
- 使用 `@Mapper` 注解标识
- 方法名对应 Mapper.xml 中的 SQL 语句 ID
- 使用 `@Param` 注解传递参数
- 不需要编写实现类

---

### 2. Mapper.xml（SQL 映射文件）

**位置**: `src/main/resources/mapper/UserMapper.xml`

```xml
<?xml version="1.0" encoding="UTF-8" ?>
<!DOCTYPE mapper PUBLIC "-//mybatis.org//DTD Mapper 3.0//EN"
        "http://mybatis.org/dtd/mybatis-3-mapper.dtd">

<mapper namespace="com.example.demo.mapper.UserMapper">

    <!-- 结果映射 -->
    <resultMap id="BaseResultMap" type="com.example.demo.entity.User">
        <id column="id" property="id" jdbcType="BIGINT"/>
        <result column="username" property="username" jdbcType="VARCHAR"/>
        <!-- ... -->
    </resultMap>

    <!-- 查询用户 -->
    <select id="selectById" resultMap="BaseResultMap">
        SELECT id, username, password, email
        FROM users
        WHERE id = #{id}
    </select>

    <!-- 动态查询 -->
    <select id="selectList" resultMap="BaseResultMap">
        SELECT * FROM users
        <where>
            <if test="username != null and username != ''">
                AND username LIKE CONCAT('%', #{username}, '%')
            </if>
            <if test="status != null">
                AND status = #{status}
            </if>
        </where>
        ORDER BY create_time DESC
    </select>

</mapper>
```

**常用标签**:
- `<select>`: 查询语句
- `<insert>`: 插入语句
- `<update>`: 更新语句
- `<delete>`: 删除语句
- `<where>`: 动态 WHERE 条件
- `<if>`: 条件判断
- `<foreach>`: 循环（用于 IN 查询）
- `<sql>`: 可重用的 SQL 片段

---

### 3. 配置文件

**application.properties**

```properties
# MyBatis配置
mybatis.mapper-locations=classpath:mapper/*.xml
mybatis.type-aliases-package=com.example.demo.entity
mybatis.configuration.map-underscore-to-camel-case=true
mybatis.configuration.log-impl=org.apache.ibatis.logging.stdout.StdOutImpl
```

**配置说明**:
- `mapper-locations`: Mapper.xml 文件位置
- `type-aliases-package`: 实体类包路径（类型别名）
- `map-underscore-to-camel-case`: 下划线自动转驼峰
- `log-impl`: SQL 日志实现

---

## MyBatis 核心概念

### 1. ParameterType（参数类型）

```xml
<!-- 单个参数 -->
<select id="selectById" resultType="User">
    SELECT * FROM users WHERE id = #{id}
</select>

<!-- 多个参数（使用@Param） -->
<select id="selectByUsername" resultType="User">
    SELECT * FROM users WHERE username = #{username}
</select>

<!-- 对象参数 -->
<insert id="insert" parameterType="User">
    INSERT INTO users (username, password) VALUES (#{username}, #{password})
</insert>
```

### 2. ResultType / ResultMap（结果映射）

```xml
<!-- ResultType：自动映射（列名和属性名一致） -->
<select id="selectById" resultType="com.example.demo.entity.User">
    SELECT id, username FROM users WHERE id = #{id}
</select>

<!-- ResultMap：自定义映射 -->
<resultMap id="BaseResultMap" type="User">
    <id column="id" property="id"/>
    <result column="username" property="username"/>
    <result column="email" property="email"/>
</resultMap>

<select id="selectById" resultMap="BaseResultMap">
    SELECT id, username, email FROM users WHERE id = #{id}
</select>
```

### 3. 动态 SQL

```xml
<!-- if 标签 -->
<select id="selectList" resultMap="BaseResultMap">
    SELECT * FROM users
    <where>
        <if test="username != null and username != ''">
            AND username LIKE CONCAT('%', #{username}, '%')
        </if>
        <if test="status != null">
            AND status = #{status}
        </if>
    </where>
</select>

<!-- set 标签（用于UPDATE） -->
<update id="update">
    UPDATE users
    <set>
        <if test="username != null">username = #{username},</if>
        <if test="password != null">password = #{password},</if>
        <if test="email != null">email = #{email},</if>
        update_time = NOW()
    </set>
    WHERE id = #{id}
</update>

<!-- foreach 标签（用于 IN 查询） -->
<select id="selectByIds" resultMap="BaseResultMap">
    SELECT * FROM users
    WHERE id IN
    <foreach collection="ids" item="id" open="(" separator="," close=")">
        #{id}
    </foreach>
</select>
```

### 4. #{} 和 ${} 的区别

```xml
<!-- #{}：预编译，安全，推荐使用 -->
<select id="selectById">
    SELECT * FROM users WHERE id = #{id}
</select>
-- 生成: SELECT * FROM users WHERE id = ?

<!-- ${}：字符串拼接，不安全，用于动态表名、列名 -->
<select id="selectByColumn">
    SELECT * FROM users ORDER BY ${columnName}
</select>
-- 生成: SELECT * FROM users ORDER BY create_time
```

---

## 常用 MyBatis 注解

除了 Mapper.xml，也可以使用注解方式：

```java
@Mapper
public interface UserMapper {

    @Select("SELECT * FROM users WHERE id = #{id}")
    User selectById(Long id);

    @Insert("INSERT INTO users(username, password) VALUES(#{username}, #{password})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(User user);

    @Update("UPDATE users SET username = #{username} WHERE id = #{id}")
    int update(User user);

    @Delete("DELETE FROM users WHERE id = #{id}")
    int deleteById(Long id);
}
```

**推荐**:
- 简单 SQL：使用注解
- 复杂 SQL：使用 Mapper.xml

---

## 分页实现

### 方式1：手动分页（当前使用）

```java
// Mapper 查询所有数据
List<User> users = userMapper.selectList(query);

// 内存分页
int offset = (pageNum - 1) * pageSize;
List<User> pagedUsers = users.subList(offset, offset + pageSize);
```

**缺点**: 数据量大时性能差

### 方式2：PageHelper 插件（推荐）

**1. 添加依赖**
```xml
<dependency>
    <groupId>com.github.pagehelper</groupId>
    <artifactId>pagehelper-spring-boot-starter</artifactId>
    <version>2.1.0</version>
</dependency>
```

**2. 使用**
```java
// 分页查询
PageHelper.startPage(pageNum, pageSize);
List<User> users = userMapper.selectList(query);
PageInfo<User> pageInfo = new PageInfo<>(users);
```

### 方式3：Mapper.xml 分页（SQL LIMIT）

```xml
<select id="selectList" resultMap="BaseResultMap">
    SELECT * FROM users
    LIMIT #{offset}, #{pageSize}
</select>
```

---

## 依赖对比

### JPA 依赖（已移除）
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

### MyBatis 依赖（当前使用）
```xml
<dependency>
    <groupId>org.mybatis.spring.boot</groupId>
    <artifactId>mybatis-spring-boot-starter</artifactId>
    <version>3.0.3</version>
</dependency>
```

---

## 常见问题

### 1. Mapper 找不到

**问题**: `BindingException: Invalid bound statement`

**解决**:
- 检查 `application.properties` 中的 `mapper-locations` 配置
- 确保 Mapper.xml 在 `resources/mapper/` 目录下
- 检查 namespace 是否正确

### 2. 字段映射失败

**问题**: 数据库字段是下划线，Java 属性是驼峰

**解决**:
```properties
mybatis.configuration.map-underscore-to-camel-case=true
```

### 3. 日志不打印 SQL

**解决**:
```properties
mybatis.configuration.log-impl=org.apache.ibatis.logging.stdout.StdOutImpl
logging.level.com.example.demo.mapper=debug
```

---

## 优势对比

### MyBatis 优势
- ✅ SQL 灵活，可以优化
- ✅ SQL 与代码分离，易于维护
- ✅ 动态 SQL 功能强大
- ✅ 国内企业主流，资料丰富

### JPA 优势
- ✅ 开发速度快，无需写 SQL
- ✅ 切换数据库方便
- ✅ 适合简单 CRUD
- ✅ 国外项目主流

---

## 学习建议

1. **掌握基础**: 熟练使用 Mapper.xml 和动态 SQL
2. **学习高级**: ResultMap、缓存、插件
3. **实践项目**: 尝试写复杂的查询和更新语句
4. **阅读源码**: 理解 MyBatis 的执行流程

---

## 参考资料

- [MyBatis 官方文档](https://mybatis.org/mybatis-3/zh/)
- [MyBatis Spring Boot](https://mybatis.org/spring-boot-starter/mybatis-spring-boot-autoconfigure/)
- [PageHelper 分页插件](https://pagehelper.github.io/)
