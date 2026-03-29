# Java 8 Stream API 完整教程

> 适合有 Java 基础，快速上手 Stream 和 Lambda

---

## 📚 目录

- [一、什么是 Stream？](#一什么是-stream)
- [二、Lambda 表达式](#二lambda-表达式)
- [三、方法引用](#三方法引用)
- [四、Stream API 详解](#四stream-api-详解)
- [五、实战案例](#五实战案例)
- [六、性能对比](#六性能对比)
- [七、常见陷阱](#七常见陷阱)

---

## 一、什么是 Stream？

### 1.1 概念

**Stream（流）**：Java 8 引入的用于集合数据处理的新 API

**类比理解**：
```
List<User> users = ...  // 像一个装满水的桶（静态）
users.stream()          // 像打开水龙头，让水流动起来（动态）
```

### 1.2 为什么用 Stream？

**传统方式的问题**：
```java
// 需求：找出成年用户，转成响应对象，按年龄排序

// ❌ 传统方式（繁琐）
List<UserResponse> responses = new ArrayList<>();
for (User user : users) {
    if (user.getAge() >= 18) {  // 过滤
        UserResponse response = convertToResponse(user);  // 转换
        responses.add(response);
    }
}
responses.sort((r1, r2) -> r1.getAge().compareTo(r2.getAge()));  // 排序
```

**Stream 方式（优雅）**：
```java
// ✅ Stream 方式（简洁）
List<UserResponse> responses = users.stream()
        .filter(user -> user.getAge() >= 18)      // 过滤
        .map(this::convertToResponse)              // 转换
        .sorted(Comparator.comparing(UserResponse::getAge))  // 排序
        .collect(Collectors.toList());             // 收集
```

**优势**：
- ✅ 代码简洁（一行搞定）
- ✅ 声明式编程（关注"做什么"而非"怎么做"）
- ✅ 可读性强（像读句子）
- ✅ 易于并行（自动多线程处理）

---

### 1.3 Stream 三步走

```
1️⃣ 创建流：.stream()
   ↓
2️⃣ 操作流：.filter() .map() .sorted()
   ↓
3️⃣ 收集流：.collect()
```

**示例**：
```java
List<String> result = users.stream()      // 1. 创建流
        .filter(u -> u.getAge() >= 18)    // 2.1 过滤
        .map(User::getName)               // 2.2 转换
        .collect(Collectors.toList());    // 3. 收集
```

---

## 二、Lambda 表达式

### 2.1 什么是 Lambda？

**Lambda**：匿名函数的简化写法

**语法**：
```java
(参数) -> { 方法体 }
```

**示例对比**：

#### 示例1：创建线程

**传统写法**：
```java
new Thread(new Runnable() {
    @Override
    public void run() {
        System.out.println("Hello");
    }
}).start();
```

**Lambda 写法**：
```java
new Thread(() -> System.out.println("Hello")).start();
```

---

#### 示例2：列表排序

**传统写法**：
```java
users.sort(new Comparator<User>() {
    @Override
    public int compare(User u1, User u2) {
        return u1.getAge().compareTo(u2.getAge());
    }
});
```

**Lambda 写法**：
```java
users.sort((u1, u2) -> u1.getAge().compareTo(u2.getAge()));
```

---

### 2.2 Lambda 语法规则

#### 规则1：无参数

```java
() -> System.out.println("Hello")
```

#### 规则2：一个参数（可省略括号）

```java
user -> user.getAge()  // 省略了 (user)
```

#### 规则3：多个参数

```java
(u1, u2) -> u1.getAge().compareTo(u2.getAge())
```

#### 规则4：方法体只有一行（可省略大括号和 return）

```java
user -> user.getName()  // 省略了 { return user.getName(); }
```

#### 规则5：方法体有多行（需要大括号和 return）

```java
user -> {
    System.out.println("Processing: " + user.getName());
    return user.getAge();
}
```

---

### 2.3 函数式接口

**定义**：只有一个抽象方法的接口

**常见函数式接口**：

| 接口 | 方法 | 用途 |
|------|------|------|
| `Runnable` | `void run()` | 线程任务 |
| `Callable<T>` | `T call()` | 有返回值的任务 |
| `Comparator<T>` | `int compare(T t1, T t2)` | 比较器 |
| `Predicate<T>` | `boolean test(T t)` | 断言（判断） |
| `Function<T,R>` | `R apply(T t)` | 转换函数 |
| `Consumer<T>` | `void accept(T t)` | 消费者 |

**示例**：
```java
// Predicate：判断
Predicate<User> isAdult = user -> user.getAge() >= 18;
boolean adult = isAdult.test(user);  // true/false

// Function：转换
Function<User, String> getName = user -> user.getName();
String name = getName.apply(user);  // "张三"

// Consumer：消费
Consumer<User> printName = user -> System.out.println(user.getName());
printName.accept(user);  // 打印名字
```

---

## 三、方法引用

### 3.1 什么是方法引用？

**方法引用**：Lambda 表达式的简化写法

**语法**：
```java
对象::方法名
类::方法名
```

---

### 3.2 四种形式

#### 形式1：对象::实例方法

```java
// Lambda 写法
user -> convertToResponse(user)

// 方法引用写法
this::convertToResponse
```

#### 形式2：类::静态方法

```java
// Lambda 写法
str -> Integer.parseInt(str)

// 方法引用写法
Integer::parseInt
```

#### 形式3：类::实例方法

```java
// Lambda 写法
user -> user.getName()

// 方法引用写法
User::getName
```

#### 形式4：类::new（构造方法）

```java
// Lambda 写法
name -> new User(name)

// 方法引用写法
User::new
```

---

### 3.3 方法引用示例

**示例1：打印列表**

```java
List<String> names = Arrays.asList("张三", "李四", "王五");

// Lambda 写法
names.stream().forEach(name -> System.out.println(name));

// 方法引用写法
names.stream().forEach(System.out::println);
```

**示例2：转换大写**

```java
List<String> names = Arrays.asList("zhang", "li", "wang");

// Lambda 写法
names.stream().map(name -> name.toUpperCase())

// 方法引用写法
names.stream().map(String::toUpperCase)
```

**示例3：提取字段**

```java
List<User> users = ...;

// Lambda 写法
users.stream().map(user -> user.getName())

// 方法引用写法
users.stream().map(User::getName)
```

---

## 四、Stream API 详解

### 4.1 创建流

#### 从集合创建

```java
List<User> users = new ArrayList<>();
Stream<User> stream = users.stream();
```

#### 从数组创建

```java
String[] array = {"a", "b", "c"};
Stream<String> stream = Arrays.stream(array);
```

#### 从值创建

```java
Stream<String> stream = Stream.of("a", "b", "c");
```

#### 无限流

```java
// 生成无限流
Stream<Integer> stream = Stream.iterate(0, n -> n + 2);  // 0, 2, 4, 6, 8, ...
Stream<Double> randoms = Stream.generate(Math::random);  // 随机数流
```

---

### 4.2 中间操作（返回新 Stream）

#### filter - 过滤

**作用**：保留满足条件的元素

```java
List<User> adults = users.stream()
        .filter(user -> user.getAge() >= 18)
        .collect(Collectors.toList());

// 结果：只保留成年用户
```

**链式过滤**：
```java
List<User> result = users.stream()
        .filter(user -> user.getAge() >= 18)      // 年龄 >= 18
        .filter(user -> user.getCity().equals("北京"))  // 城市 = 北京
        .collect(Collectors.toList());
```

---

#### map - 转换

**作用**：把流中的每个元素转换成另一种类型

```java
// 提取用户名
List<String> names = users.stream()
        .map(User::getName)
        .collect(Collectors.toList());

// 结果：["张三", "李四", "王五"]
```

**链式转换**：
```java
// 转大写再取前3个字符
List<String> result = names.stream()
        .map(String::toUpperCase)     // 转大写
        .map(s -> s.substring(0, 3))   // 取前3个字符
        .collect(Collectors.toList());
```

---

#### flatMap - 扁平化

**作用**：把嵌套的集合展平

```java
// 场景：用户有多个手机号，想把所有手机号收集到一个列表
List<List<String>> phoneNumbers = users.stream()
        .map(User::getPhoneNumbers)  // 返回 List<List<String>>
        .collect(Collectors.toList());

// flatMap 扁平化
List<String> allPhones = users.stream()
        .map(User::getPhoneNumbers)
        .flatMap(List::stream)  // 把多个 List 合并成一个 List
        .collect(Collectors.toList());
```

**图解**：
```
flatMap 前：
[[111, 222], [333], [444, 555, 666]]

flatMap 后：
[111, 222, 333, 444, 555, 666]
```

---

#### distinct - 去重

```java
List<Integer> numbers = Arrays.asList(1, 2, 2, 3, 3, 3, 4);

List<Integer> distinct = numbers.stream()
        .distinct()
        .collect(Collectors.toList());

// 结果：[1, 2, 3, 4]
```

---

#### sorted - 排序

```java
// 自然排序
List<String> sorted = names.stream()
        .sorted()
        .collect(Collectors.toList());

// 自定义排序
List<User> sorted = users.stream()
        .sorted(Comparator.comparing(User::getAge))
        .collect(Collectors.toList());

// 多重排序（先按年龄，再按姓名）
List<User> sorted = users.stream()
        .sorted(Comparator.comparing(User::getAge)
                .thenComparing(User::getName))
        .collect(Collectors.toList());
```

---

#### limit / skip - 分页

```java
// limit：取前 N 个
List<User> first3 = users.stream()
        .limit(3)
        .collect(Collectors.toList());

// skip：跳过前 N 个
List<User> after3 = users.stream()
        .skip(3)
        .collect(Collectors.toList());

// 分页（第2页，每页10条）
List<User> page2 = users.stream()
        .skip(10)  // 跳过第1页
        .limit(10) // 取第2页
        .collect(Collectors.toList());
```

---

### 4.3 终端操作（返回结果）

#### collect - 收集

**最常见的操作**：把流转回集合

```java
// 收集成 List
List<User> list = users.stream().collect(Collectors.toList());

// 收集成 Set
Set<User> set = users.stream().collect(Collectors.toSet());

// 收集成 Map
Map<Long, User> map = users.stream()
        .collect(Collectors.toMap(User::getId, user -> user));

// 收集成特定集合
ArrayList<User> arrayList = users.stream()
        .collect(Collectors.toCollection(ArrayList::new));
```

---

#### forEach - 遍历

```java
// 遍历打印
users.stream()
        .forEach(user -> System.out.println(user.getName()));

// 方法引用写法
users.stream()
        .forEach(System.out::println);
```

---

#### reduce - 归约

**作用**：把流中的元素组合成一个结果

```java
// 求和
List<Integer> numbers = Arrays.asList(1, 2, 3, 4, 5);
Integer sum = numbers.stream()
        .reduce(0, (a, b) -> a + b);

// 结果：15 (0 + 1 + 2 + 3 + 4 + 5)

// 方法引用写法
Integer sum = numbers.stream()
        .reduce(0, Integer::sum);

// 求最大值
Optional<Integer> max = numbers.stream()
        .reduce(Integer::max);

// 字符串拼接
String result = names.stream()
        .reduce("", (a, b) -> a + "," + b);

// 结果：",张三,李四,王五"
```

---

#### count / min / max

```java
// 统计数量
long count = users.stream().count();

// 最小值
Optional<User> youngest = users.stream()
        .min(Comparator.comparing(User::getAge));

// 最大值
Optional<User> oldest = users.stream()
        .max(Comparator.comparing(User::getAge));
```

---

#### anyMatch / allMatch / noneMatch

```java
// 是否有成年用户
boolean hasAdult = users.stream()
        .anyMatch(user -> user.getAge() >= 18);

// 是否都成年
boolean allAdult = users.stream()
        .allMatch(user -> user.getAge() >= 18);

// 是否没有未成年
boolean noMinor = users.stream()
        .noneMatch(user -> user.getAge() < 18);
```

---

#### findFirst / findAny

```java
// 找第一个元素
Optional<User> first = users.stream()
        .findFirst();

// 找任意元素
Optional<User> any = users.stream()
        .findAny();
```

---

### 4.4 收集器进阶

#### groupingBy - 分组

```java
// 按城市分组
Map<String, List<User>> usersByCity = users.stream()
        .collect(Collectors.groupingBy(User::getCity));

// 结果：
// {
//   "北京": [user1, user2],
//   "上海": [user3, user4],
//   "深圳": [user5]
// }

// 分组后统计
Map<String, Long> countByCity = users.stream()
        .collect(Collectors.groupingBy(
                User::getCity,
                Collectors.counting()
        ));

// 结果：
// {
//   "北京": 2,
//   "上海": 2,
//   "深圳": 1
// }
```

---

#### partitioningBy - 分区

```java
// 按成年/未成年分区
Map<Boolean, List<User>> partitioned = users.stream()
        .collect(Collectors.partitioningBy(user -> user.getAge() >= 18));

// 结果：
// {
//   true: [user1, user2, user3],   // 成年
//   false: [user4, user5]           // 未成年
// }
```

---

#### joining - 拼接

```java
// 拼接字符串
String result = names.stream()
        .collect(Collectors.joining(", "));

// 结果："张三, 李四, 王五"

// 带前缀和后缀
String result = names.stream()
        .collect(Collectors.joining(", ", "[", "]"));

// 结果："[张三, 李四, 王五]"
```

---

## 五、实战案例

### 案例1：你的项目代码

```java
List<UserResponse> responses = pagedUsers.stream()
        .map(this::convertToResponse)
        .collect(Collectors.toList());
```

**逐步解析**：

```java
// 1. pagedUsers 是 List<User>
// 2. .stream() 创建流
// 3. .map(this::convertToResponse) 把每个 User 转成 UserResponse
// 4. .collect(Collectors.toList()) 收集成 List<UserResponse>
```

**等价的传统写法**：

```java
List<UserResponse> responses = new ArrayList<>();
for (User user : pagedUsers) {
    UserResponse response = convertToResponse(user);
    responses.add(response);
}
```

---

### 案例2：过滤 + 转换

```java
// 需求：找出北京成年用户，转成响应对象

List<UserResponse> beijingAdults = users.stream()
        .filter(user -> user.getAge() >= 18)           // 过滤未成年
        .filter(user -> "北京".equals(user.getCity()))  // 过滤非北京
        .map(this::convertToResponse)                   // 转换
        .collect(Collectors.toList());
```

---

### 案例3：提取字段 + 去重

```java
// 需求：获取所有用户的城市（不重复）

List<String> cities = users.stream()
        .map(User::getCity)       // 提取城市
        .distinct()                // 去重
        .collect(Collectors.toList());

// 结果：["北京", "上海", "深圳"]
```

---

### 案例4：分组 + 统计

```java
// 需求：统计每个城市的用户数量

Map<String, Long> countByCity = users.stream()
        .collect(Collectors.groupingBy(
                User::getCity,
                Collectors.counting()
        ));

// 结果：{北京=2, 上海=1, 深圳=3}
```

---

### 案例5：复杂查询

```java
// 需求：找出每个城市年龄最大的用户

Map<String, User> oldestByCity = users.stream()
        .collect(Collectors.toMap(
                User::getCity,     // key：城市
                user -> user,       // value：用户
                (u1, u2) -> u1.getAge() > u2.getAge() ? u1 : u2  // 冲突时取年龄大的
        ));

// 或者用 groupingBy
Map<String, User> oldestByCity = users.stream()
        .collect(Collectors.groupingBy(
                User::getCity,
                Collectors.collectingAndThen(
                        Collectors.maxBy(Comparator.comparing(User::getAge)),
                        Optional::get
                )
        ));
```

---

### 案例6：计算统计信息

```java
// 需求：计算用户的平均年龄

Double averageAge = users.stream()
        .collect(Collectors.averagingInt(User::getAge));

// 或者用 mapToInt
double averageAge = users.stream()
        .mapToInt(User::getAge)
        .average()
        .orElse(0.0);

// 完整统计
IntSummaryStatistics stats = users.stream()
        .mapToInt(User::getAge)
        .summaryStatistics();

System.out.println("平均年龄：" + stats.getAverage());
System.out.println("最大年龄：" + stats.getMax());
System.out.println("最小年龄：" + stats.getMin());
System.out.println("总人数：" + stats.getCount());
```

---

## 六、性能对比

### 6.1 Stream vs 传统 for 循环

**测试代码**：
```java
List<User> users = generateUsers(100000);  // 10万用户

// 传统 for 循环
long start = System.currentTimeMillis();
List<UserResponse> result1 = new ArrayList<>();
for (User user : users) {
    result1.add(convertToResponse(user));
}
long end = System.currentTimeMillis();
System.out.println("for循环: " + (end - start) + "ms");

// Stream
start = System.currentTimeMillis();
List<UserResponse> result2 = users.stream()
        .map(this::convertToResponse)
        .collect(Collectors.toList());
end = System.currentTimeMillis();
System.out.println("Stream: " + (end - start) + "ms");
```

**结论**：
- 小数据量（< 1000）：差异不大
- 大数据量（> 10000）：for 循环比 Stream 快 10-20%
- **但 Stream 代码可读性更高！**

---

### 6.2 并行 Stream（parallelStream）

```java
// 串行 Stream（单线程）
List<UserResponse> result1 = users.stream()
        .map(this::convertToResponse)
        .collect(Collectors.toList());

// 并行 Stream（多线程）
List<UserResponse> result2 = users.parallelStream()
        .map(this::convertToResponse)
        .collect(Collectors.toList());
```

**什么时候用并行？**
- ✅ 数据量大（> 10万）
- ✅ 操作耗时（复杂计算）
- ✅ 不要求顺序

**什么时候不用？**
- ❌ 数据量小（线程切换开销 > 并行收益）
- ❌ 需要顺序处理
- ❌ 共享变量修改

---

## 七、常见陷阱

### 陷阱1：Stream 只能消费一次

```java
Stream<User> stream = users.stream();

List<User> list1 = stream.collect(Collectors.toList());  // ✅ 第一次
List<User> list2 = stream.collect(Collectors.toList());  // ❌ 报错！

// IllegalStateException: stream has already been operated upon or closed
```

**解决**：每次操作都创建新的 Stream
```java
List<User> list1 = users.stream().collect(Collectors.toList());
List<User> list2 = users.stream().collect(Collectors.toList());
```

---

### 陷阱2：修改原集合

```java
List<User> users = new ArrayList<>();
users.add(new User("张三"));

// ❌ 错误：在 forEach 中修改集合
users.stream()
        .forEach(user -> {
            if (user.getName().equals("张三")) {
                users.remove(user);  // ConcurrentModificationException
            }
        });

// ✅ 正确：用 filter + collect
List<User> result = users.stream()
        .filter(user -> !user.getName().equals("张三"))
        .collect(Collectors.toList());
```

---

### 陷阱3：Optional 忘记处理

```java
// ❌ 可能空指针
User user = users.stream()
        .filter(u -> u.getId().equals(1L))
        .findFirst()
        .get();  // 如果没有会抛异常

// ✅ 正确处理
User user = users.stream()
        .filter(u -> u.getId().equals(1L))
        .findFirst()
        .orElse(null);  // 或 orElse(new User())

// 或用 ifPresent
users.stream()
        .filter(u -> u.getId().equals(1L))
        .findFirst()
        .ifPresent(user -> {
            // 找到了，处理 user
        });
```

---

### 陷阱4：过度使用 Stream

```java
// ❌ 不必要的 Stream
String name = user.getName();  // 一行搞定

// ❌ 过度包装
String name = Optional.ofNullable(user)
        .map(User::getName)
        .orElse("默认值");

// ✅ 什么时候用 Stream
List<String> names = users.stream()
        .map(User::getName)
        .collect(Collectors.toList());
```

---

## 📊 学习检查清单

学完 Stream，你应该掌握：

### 基础
- [ ] 能理解 Stream 的三步走（创建、操作、收集）
- [ ] 能使用 `.stream()` 创建流
- [ ] 能使用 `.filter()` 过滤数据
- [ ] 能使用 `.map()` 转换数据
- [ ] 能使用 `.collect()` 收集结果

### 进阶
- [ ] 能使用 `.flatMap()` 扁平化嵌套集合
- [ ] 能使用 `.sorted()` 排序
- [ ] 能使用 `.distinct()` 去重
- [ ] 能使用 `.limit()` / `.skip()` 分页

### 高级
- [ ] 能使用 `.groupingBy()` 分组
- [ ] 能使用 `.partitioningBy()` 分区
- [ ] 能理解 Optional 处理空值
- [ ] 能使用 `.parallelStream()` 并行处理

### Lambda
- [ ] 能看懂 `->` Lambda 表达式
- [ ] 能看懂 `::` 方法引用
- [ ] 能理解函数式接口

---

## 🎯 实战练习题

### 练习1：基础过滤
```java
// 需求：过滤出年龄大于20的用户
List<User> adults = users.stream()
        .____________________
        .collect(Collectors.toList());
```

### 练习2：提取字段
```java
// 需求：提取所有用户的名字
List<String> names = users.stream()
        .____________________
        .collect(Collectors.toList());
```

### 练习3：分组统计
```java
// 需求：按性别分组，统计每组人数
Map<String, Long> countByGender = users.stream()
        .____________________
        .____________________;
```

### 练习4：转换 + 过滤
```java
// 需求：提取成年用户的名字，转大写，去重
List<String> result = users.stream()
        .____________________
        .____________________
        .____________________
        .collect(Collectors.toList());
```

---

## 📖 推荐学习资源

### 视频
- **尚硅谷 Java 8 新特性**（B站免费）
- **黑马程序员 Lambda + Stream**（B站免费）

### 文档
- **Oracle Java 8 官方文档**
- **菜鸟教程 Java 8 新特性**

### 书籍
- **《Java 8 实战》**（推荐）

---

## 💡 记忆技巧

### Stream 操作速查
```
.filter()   - 过滤
.map()      - 转换
.flatMap()  - 扁平化
.distinct() - 去重
.sorted()   - 排序
.limit()    - 限制
.skip()     - 跳过
.collect()  - 收集
.forEach()  - 遍历
.reduce()   - 归约
.count()    - 计数
```

### 方法引用速查
```
this::method       - 对象实例方法
String::length     - 类实例方法
Integer::parseInt  - 类静态方法
User::new          - 构造方法
```

---

**总结**：Stream + Lambda 是现代 Java 的必备技能，花1-2周重点学习，对你的代码水平提升巨大！
