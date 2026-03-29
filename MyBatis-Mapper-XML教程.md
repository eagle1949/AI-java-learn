# MyBatis Mapper XML 完整教程

> 适合有 SQL 基础，快速上手 MyBatis XML

---

## 📚 目录

- [一、什么是 Mapper XML？](#一什么是-mapper-xml)
- [二、XML 基础结构](#二xml-基础结构)
- [三、增删改查详解](#三增删改查详解)
- [四、动态 SQL（重要）](#四动态-sql重要)
- [五、结果映射](#五结果映射)
- [六、高级查询](#六高级查询)
- [七、实战技巧](#七实战技巧)

---

## 一、什么是 Mapper XML？

### 1.1 作用

**Mapper XML = SQL 语句 + Java 接口的映射**

```
传统 JDBC：
String sql = "SELECT * FROM users WHERE id = ?";
PreparedStatement ps = conn.prepareStatement(sql);
ps.setInt(1, userId);
ResultSet rs = ps.executeQuery();
// 手动解析 ResultSet...

MyBatis XML：
<select id="selectById" resultType="User">
    SELECT * FROM users WHERE id = #{id}
</select>
// 自动完成所有操作！
```

### 1.2 为什么用 XML？

| 方式 | 优点 | 缺点 | 适用场景 |
|------|------|------|---------|
| **注解** | 简单、快速 | 复杂SQL难写 | 简单查询 |
| **XML** | SQL清晰、易维护、支持复杂SQL | 文件多 | 复杂查询、动态SQL |

**结论**：简单查询用注解，复杂查询用 XML

---

## 二、XML 基础结构

### 2.1 完整结构

```xml
<?xml version="1.0" encoding="UTF-8" ?>
<!DOCTYPE mapper PUBLIC "-//mybatis.org//DTD Mapper 3.0//EN"
        "http://mybatis.org/dtd/mybatis-3-mapper.dtd">

<!-- namespace = 对应的 Java 接口全路径 -->
<mapper namespace="com.example.demo.mapper.UserMapper">

    <!-- 这里写 SQL 语句 -->

</mapper>
```

### 2.2 与 Java 接口对应

**Java 接口**：
```java
package com.example.demo.mapper;

@Mapper
public interface UserMapper {
    User selectById(Long id);        // 方法名 = XML 的 id
    List<User> selectList(User user); // 参数类型 = parameterType
    int insert(User user);            // 返回类型 = resultType
}
```

**XML 配置**：
```xml
<mapper namespace="com.example.demo.mapper.UserMapper">
    <!-- id = 方法名 -->
    <select id="selectById" resultType="com.example.demo.entity.User">
        SELECT * FROM users WHERE id = #{id}
    </select>
</mapper>
```

**绑定关系**：
```
namespace + id = 完整方法路径

com.example.demo.mapper.UserMapper.selectById
       ↑                       ↑
   namespace                   id
```

---

## 三、增删改查详解

### 3.1 SELECT（查询）

#### 基础查询

```xml
<!-- 根据 ID 查询单个用户 -->
<select id="selectById" resultType="com.example.demo.entity.User">
    SELECT * FROM users WHERE id = #{id}
</select>
```

**参数说明**：
- `id`：方法名
- `resultType`：返回值类型（全路径）
- `#{id}`：参数占位符（会自动转义，防止 SQL 注入）

#### 查询列表

```xml
<!-- 查询所有用户 -->
<select id="selectAll" resultType="com.example.demo.entity.User">
    SELECT * FROM users
</select>
```

#### 带参数的查询

```xml
<!-- 根据用户名查询 -->
<select id="selectByUsername" resultType="com.example.demo.entity.User">
    SELECT * FROM users WHERE username = #{username}
</select>
```

**Java 接口**：
```java
User selectByUsername(String username);
```

#### 多参数查询

**方式一：使用 @Param 注解（推荐）**

```xml
<select id="selectByEmailAndStatus" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    WHERE email = #{email} AND status = #{status}
</select>
```

**Java 接口**：
```java
User selectByEmailAndStatus(
    @Param("email") String email,
    @Param("status") Integer status
);
```

**方式二：使用对象**

```xml
<select id="selectByCondition" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    WHERE email = #{email} AND status = #{status}
</select>
```

**Java 接口**：
```java
User selectByCondition(UserQuery query);
```

#### 返回统计值

```xml
<!-- 统计用户数量 -->
<select id="countByUsername" resultType="int">
    SELECT COUNT(1) FROM users WHERE username = #{username}
</select>
```

**Java 接口**：
```java
int countByUsername(String username);
```

---

### 3.2 INSERT（插入）

#### 基础插入

```xml
<insert id="insert" parameterType="com.example.demo.entity.User">
    INSERT INTO users (username, password, email)
    VALUES (#{username}, #{password}, #{email})
</insert>
```

**Java 接口**：
```java
int insert(User user);
```

**使用方式**：
```java
User user = new User();
user.setUsername("zhangsan");
user.setPassword("123456");
user.setEmail("zhangsan@example.com");

int rows = userMapper.insert(user);  // 返回影响的行数
```

#### 插入后返回自增 ID

```xml
<insert id="insert" parameterType="com.example.demo.entity.User"
        useGeneratedKeys="true" keyProperty="id">
    INSERT INTO users (username, password, email)
    VALUES (#{username}, #{password}, #{email})
</insert>
```

**参数说明**：
- `useGeneratedKeys="true"`：使用数据库自增主键
- `keyProperty="id"`：将生成的 ID 设置到 User 对象的 id 字段

**使用方式**：
```java
User user = new User();
user.setUsername("zhangsan");
user.setPassword("123456");
user.setEmail("zhangsan@example.com");

userMapper.insert(user);

// 插入后，user.getId() 就是自增的 ID
Long userId = user.getId();
System.out.println("新用户ID：" + userId);
```

#### 插入全部字段

```xml
<insert id="insert" parameterType="com.example.demo.entity.User"
        useGeneratedKeys="true" keyProperty="id">
    INSERT INTO users (
        username, password, email, nickname,
        phone, avatar, status, create_time, update_time
    ) VALUES (
        #{username}, #{password}, #{email}, #{nickname},
        #{phone}, #{avatar}, #{status}, NOW(), NOW()
    )
</insert>
```

---

### 3.3 UPDATE（更新）

#### 基础更新

```xml
<update id="update" parameterType="com.example.demo.entity.User">
    UPDATE users
    SET username = #{username},
        password = #{password},
        email = #{email}
    WHERE id = #{id}
</update>
```

#### 动态更新（只更新非空字段）

```xml
<update id="update" parameterType="com.example.demo.entity.User">
    UPDATE users
    <set>
        <if test="username != null and username != ''">
            username = #{username},
        </if>
        <if test="password != null and password != ''">
            password = #{password},
        </if>
        <if test="email != null and email != ''">
            email = #{email},
        </if>
        <if test="nickname != null">
            nickname = #{nickname},
        </if>
        <if test="phone != null">
            phone = #{phone},
        </if>
        <if test="avatar != null">
            avatar = #{avatar},
        </if>
        <if test="status != null">
            status = #{status},
        </if>
        update_time = NOW()
    </set>
    WHERE id = #{id}
</update>
```

**说明**：
- `<set>`：自动处理逗号（去掉最后一个逗号）
- `<if>`：条件判断，只更新非空字段

**使用示例**：
```java
User user = new User();
user.setId(1L);
user.setNickname("新昵称");  // 只更新昵称

userMapper.update(user);

// 执行的 SQL：
// UPDATE users SET nickname = '新昵称', update_time = NOW() WHERE id = 1
```

---

### 3.4 DELETE（删除）

#### 根据 ID 删除

```xml
<delete id="deleteById">
    DELETE FROM users WHERE id = #{id}
</delete>
```

**Java 接口**：
```java
int deleteById(Long id);
```

#### 条件删除

```xml
<delete id="deleteByStatus">
    DELETE FROM users WHERE status = #{status}
</delete>
```

---

## 四、动态 SQL（重要）

### 4.1 `<if>` 标签

**作用**：条件判断

```xml
<select id="selectList" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    WHERE 1=1
    <if test="username != null and username != ''">
        AND username LIKE CONCAT('%', #{username}, '%')
    </if>
    <if test="email != null and email != ''">
        AND email LIKE CONCAT('%', #{email}, '%')
    </if>
    <if test="status != null">
        AND status = #{status}
    </if>
</select>
```

**test 属性常用判断**：
```xml
<if test="username != null">              <!-- 不为空 -->
<if test="username != null and username != ''">  <!-- 不为空且不是空字符串 -->
<if test="status != null">                <!-- 不为 null -->
<if test="status == 1">                   <!-- 等于 -->
<if test="status != 0">                   <!-- 不等于 -->
<if test="list != null and list.size() > 0">  <!-- 集合不为空 -->
```

---

### 4.2 `<where>` 标签

**作用**：自动处理 WHERE 关键字和 AND

```xml
<!-- 不用 where 标签（需要写 WHERE 1=1） -->
<select id="selectList" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    WHERE 1=1
    <if test="username != null and username != ''">
        AND username = #{username}
    </if>
    <if test="status != null">
        AND status = #{status}
    </if>
</select>

<!-- 使用 where 标签（推荐） -->
<select id="selectList" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    <where>
        <if test="username != null and username != ''">
            AND username = #{username}
        </if>
        <if test="status != null">
            AND status = #{status}
        </if>
    </where>
</select>
```

**where 标签的好处**：
1. 自动添加 WHERE 关键字
2. 自动去掉第一个 AND 或 OR
3. 如果所有条件都不满足，不会添加 WHERE

---

### 4.3 `<set>` 标签

**作用**：自动处理 SET 关键字和逗号

```xml
<update id="update" parameterType="com.example.demo.entity.User">
    UPDATE users
    <set>
        <if test="username != null and username != ''">
            username = #{username},
        </if>
        <if test="password != null and password != ''">
            password = #{password},
        </if>
        <if test="email != null and email != ''">
            email = #{email},
        </if>
    </set>
    WHERE id = #{id}
</update>
```

**set 标签的好处**：
1. 自动添加 SET 关键字
2. 自动去掉最后一个逗号

---

### 4.4 `<foreach>` 标签

**作用**：循环遍历集合

**示例1：批量删除**

```xml
<delete id="deleteBatch">
    DELETE FROM users WHERE id IN
    <foreach collection="ids" item="id" open="(" separator="," close=")">
        #{id}
    </foreach>
</delete>
```

**Java 接口**：
```java
int deleteBatch(List<Long> ids);
```

**调用方式**：
```java
List<Long> ids = Arrays.asList(1L, 2L, 3L);
userMapper.deleteBatch(ids);

// 执行的 SQL：
// DELETE FROM users WHERE id IN (1, 2, 3)
```

**示例2：批量插入**

```xml
<insert id="insertBatch">
    INSERT INTO users (username, password, email) VALUES
    <foreach collection="users" item="user" separator=",">
        (#{user.username}, #{user.password}, #{user.email})
    </foreach>
</insert>
```

**Java 接口**：
```java
int insertBatch(List<User> users);
```

**foreach 参数说明**：
- `collection`：集合名称（list、array、或 @Param 指定的名字）
- `item`：当前元素
- `index`：当前索引
- `open`：开始符号
- `separator`：分隔符
- `close`：结束符号

---

### 4.5 `<choose>` 标签

**作用**：多条件选择（类似 Java 的 switch）

```xml
<select id="selectList" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    <where>
        <choose>
            <when test="username != null and username != ''">
                AND username = #{username}
            </when>
            <when test="email != null and email != ''">
                AND email = #{email}
            </when>
            <otherwise>
                AND status = 1
            </otherwise>
        </choose>
    </where>
</select>
```

**逻辑**：
- 如果 username 不为空，按 username 查询
- 否则如果 email 不为空，按 email 查询
- 否则查询 status = 1 的用户

---

## 五、结果映射

### 5.1 resultType（简单映射）

**适用场景**：数据库字段名与 Java 属性名一致

```xml
<select id="selectById" resultType="com.example.demo.entity.User">
    SELECT id, username, password, email FROM users WHERE id = #{id}
</select>
```

**自动映射**：
```
数据库字段      Java 属性
id         →   id
username   →   username
password   →   password
email      →   email
```

---

### 5.2 resultMap（自定义映射）

**适用场景**：数据库字段名与 Java 属性名不一致

```xml
<resultMap id="BaseResultMap" type="com.example.demo.entity.User">
    <!-- id 标签：主键映射 -->
    <id column="id" property="id" jdbcType="BIGINT"/>

    <!-- result 标签：普通字段映射 -->
    <result column="username" property="username" jdbcType="VARCHAR"/>
    <result column="password" property="password" jdbcType="VARCHAR"/>
    <result column="email" property="email" jdbcType="VARCHAR"/>
    <result column="nickname" property="nickname" jdbcType="VARCHAR"/>
    <result column="phone" property="phone" jdbcType="VARCHAR"/>
    <result column="avatar" property="avatar" jdbcType="VARCHAR"/>
    <result column="status" property="status" jdbcType="TINYINT"/>
    <result column="create_time" property="createTime" jdbcType="TIMESTAMP"/>
    <result column="update_time" property="updateTime" jdbcType="TIMESTAMP"/>
</resultMap>

<!-- 使用 resultMap -->
<select id="selectById" resultMap="BaseResultMap">
    SELECT * FROM users WHERE id = #{id}
</select>
```

**字段映射**：
```
数据库字段        Java 属性
create_time  →   createTime
update_time  →   updateTime
```

---

### 5.3 驼峰命名自动转换

**配置方式**：

```properties
# application.properties
mybatis.configuration.map-underscore-to-camel-case=true
```

**效果**：
```
数据库字段        Java 属性
create_time  →   createTime（自动转换）
update_time  →   updateTime（自动转换）
user_name    →   userName（自动转换）
```

**开启后不需要写 resultMap**：
```xml
<!-- 开启驼峰转换后，直接用 resultType -->
<select id="selectById" resultType="com.example.demo.entity.User">
    SELECT * FROM users WHERE id = #{id}
</select>
```

---

## 六、高级查询

### 6.1 分页查询

#### 手动分页（你的项目用的方式）

```xml
<select id="selectList" resultType="com.example.demo.entity.User">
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
```

**Java 代码手动分页**：
```java
// 1. 查询所有数据
List<User> allUsers = userMapper.selectList(query);

// 2. 计算分页参数
int offset = (pageNum - 1) * pageSize;
int toIndex = Math.min(offset + pageSize, allUsers.size());

// 3. 截取分页数据
List<User> pagedUsers = allUsers.subList(offset, toIndex);
```

#### SQL 分页（更高效）

```xml
<select id="selectList" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    <where>
        <if test="username != null and username != ''">
            AND username LIKE CONCAT('%', #{username}, '%')
        </if>
    </where>
    ORDER BY create_time DESC
    LIMIT #{offset}, #{pageSize}
</select>
```

**Java 接口**：
```java
List<User> selectList(
    @Param("username") String username,
    @Param("offset") Integer offset,
    @Param("pageSize") Integer pageSize
);
```

---

### 6.2 模糊查询

```xml
<select id="selectList" resultType="com.example.demo.entity.User">
    SELECT * FROM users
    WHERE username LIKE CONCAT('%', #{username}, '%')
</select>
```

**三种方式**：
```xml
<!-- 方式1：CONCAT（推荐，防止注入）-->
LIKE CONCAT('%', #{username}, '%')

<!-- 方式2：${}（不推荐，有注入风险）-->
LIKE '%${username}%'

<!-- 方式3：Java 拼接（推荐）-->
LIKE #{username}
```

**Java 代码**：
```java
String username = "%张%";
query.setUsername(username);
```

---

### 6.3 联表查询

**示例：查询用户及其订单**

```xml
<resultMap id="UserWithOrdersMap" type="com.example.demo.dto.UserWithOrders">
    <id column="id" property="id"/>
    <result column="username" property="username"/>
    <result column="email" property="email"/>

    <!-- 一对多关联 -->
    <collection property="orders" ofType="com.example.demo.entity.Order">
        <id column="order_id" property="id"/>
        <result column="order_no" property="orderNo"/>
        <result column="amount" property="amount"/>
    </collection>
</resultMap>

<select id="selectUserWithOrders" resultMap="UserWithOrdersMap">
    SELECT
        u.*,
        o.id as order_id,
        o.order_no,
        o.amount
    FROM users u
    LEFT JOIN orders o ON u.id = o.user_id
    WHERE u.id = #{userId}
</select>
```

---

## 七、实战技巧

### 7.1 SQL 片段复用

**定义片段**：
```xml
<sql id="Base_Column_List">
    id, username, password, email, nickname, phone, avatar, status, create_time, update_time
</sql>
```

**引用片段**：
```xml
<select id="selectById" resultMap="BaseResultMap">
    SELECT
    <include refid="Base_Column_List"/>
    FROM users
    WHERE id = #{id}
</select>
```

---

### 7.2 #{} vs ${}

| 特性 | #{param} | ${param} |
|------|---------|----------|
| **预处理** | ✅ 是 | ❌ 否 |
| **防注入** | ✅ 安全 | ❌ 不安全 |
| **使用场景** | 99%的情况 | 动态表名、排序 |

**示例**：
```xml
<!-- ✅ 正确：使用 #{} -->
<select id="selectById">
    SELECT * FROM users WHERE id = #{id}
</select>
<!-- 结果：SELECT * FROM users WHERE id = ? -->

<!-- ❌ 错误：使用 ${} -->
<select id="selectById">
    SELECT * FROM users WHERE id = ${id}
</select>
<!-- 结果：SELECT * FROM users WHERE id = 1（直接拼接） -->

<!-- ✅ 正确场景：动态排序 -->
<select id="selectList">
    SELECT * FROM users ORDER BY ${column} ${direction}
</select>
<!-- 可以动态传入：column = "create_time", direction = "DESC" -->
```

---

### 7.3 常用 JDBC 类型

```xml
<result column="id" property="id" jdbcType="BIGINT"/>
<result column="username" property="username" jdbcType="VARCHAR"/>
<result column="status" property="status" jdbcType="TINYINT"/>
<result column="create_time" property="createTime" jdbcType="TIMESTAMP"/>
<result column="price" property="price" jdbcType="DECIMAL"/>
<result column="is_deleted" property="isDeleted" jdbcType="BOOLEAN"/>
```

---

## 八、实战练习

### 练习1：优化你的 UserMapper.xml

**当前问题**：
- 没有批量删除
- 没有批量查询
- 没有统计查询

**添加新接口**：
```xml
<!-- 批量删除 -->
<delete id="deleteBatch">
    DELETE FROM users WHERE id IN
    <foreach collection="ids" item="id" open="(" separator="," close=")">
        #{id}
    </foreach>
</delete>

<!-- 批量查询 -->
<select id="selectByIds" resultMap="BaseResultMap">
    SELECT <include refid="Base_Column_List"/>
    FROM users
    WHERE id IN
    <foreach collection="ids" item="id" open="(" separator="," close=")">
        #{id}
    </foreach>
</select>

<!-- 统计查询 -->
<select id="countByStatus" resultType="int">
    SELECT COUNT(1) FROM users WHERE status = #{status}
</select>
```

**对应的 Java 接口**：
```java
int deleteBatch(List<Long> ids);
List<User> selectByIds(List<Long> ids);
int countByStatus(Integer status);
```

---

### 练习2：添加复杂查询

**需求**：查询用户，支持多条件、动态排序

```xml
<select id="selectList" resultMap="BaseResultMap">
    SELECT
    <include refid="Base_Column_List"/>
    FROM users
    <where>
        <if test="username != null and username != ''">
            AND username LIKE CONCAT('%', #{username}, '%')
        </if>
        <if test="email != null and email != ''">
            AND email LIKE CONCAT('%', #{email}, '%')
        </if>
        <if test="nickname != null and nickname != ''">
            AND nickname LIKE CONCAT('%', #{nickname}, '%')
        </if>
        <if test="status != null">
            AND status = #{status}
        </if>
        <if test="startTime != null">
            AND create_time &gt;= #{startTime}
        </if>
        <if test="endTime != null">
            AND create_time &lt;= #{endTime}
        </if>
    </where>
    ORDER BY
    <choose>
        <when test="orderBy != null and orderBy != ''">
            ${orderBy} ${direction}
        </when>
        <otherwise>
            create_time DESC
        </otherwise>
    </choose>
</select>
```

---

## 九、常见问题

### Q1：SQL 语句执行报错

**错误**：`Invalid bound statement`

**原因**：
1. XML 文件路径不对
2. namespace 与接口路径不匹配
3. id 与方法名不一致

**解决**：
```properties
# 检查配置
mybatis.mapper-locations=classpath:mapper/*.xml
```

---

### Q2：参数为 null

**错误**：`Parameter 'xxx' not found`

**原因**：未使用 @Param 注解

**解决**：
```java
// Java 接口
User selectByUsernameAndStatus(
    @Param("username") String username,
    @Param("status") Integer status
);
```

---

### Q3：结果映射为 null

**错误**：查询正常，但字段为 null

**原因**：字段名不匹配

**解决**：
```xml
<!-- 方式1：开启驼峰转换 -->
mybatis.configuration.map-underscore-to-camel-case=true

<!-- 方式2：使用 resultMap -->
<resultMap id="BaseResultMap" type="User">
    <result column="create_time" property="createTime"/>
</resultMap>
```

---

## 📊 学习检查清单

学完 MyBatis XML，你应该掌握：

- [ ] 能写基本的增删改查
- [ ] 理解 #{} 和 ${} 的区别
- [ ] 会用动态 SQL（if、where、set、foreach）
- [ ] 理解 resultType 和 resultMap
- [ ] 会做分页查询
- [ ] 会做模糊查询
- [ ] 会做联表查询
- [ ] 能优化 SQL 性能

---

**下一步**：去你的 `UserMapper.xml` 中实践这些知识！
