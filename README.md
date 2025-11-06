# 河南工业大学运动会管理系统

## 项目简介

本系统是一个基于Web的运动会管理系统，用于管理河南工业大学班级、年级、专业、学院、学校各级运动会。

### 技术栈
- **前端**: JSP (JavaServer Pages)
- **后端**: Java Servlet
- **数据库**: MySQL (使用JDBC连接)
- **构建工具**: Maven
- **服务器**: Apache Tomcat 8.5+

## 主要功能

### 管理员功能
1. 发布运动会项目和项目相关规则
2. 对项目的开设时间和地点进行管理
3. 管理报名审核
4. 查看系统统计数据

### 学生/教师功能
1. 报名参加运动会相应的项目
2. 查看项目的相关信息
3. 查看得分和排名
4. 报名裁判员，对运动员进行打分
5. 报名志愿者，参与运动会服务

## 项目结构

```
sports-management-system/
├── pom.xml                                 # Maven配置文件
├── sql/
│   └── schema.sql                          # 数据库脚本
├── src/
│   └── main/
│       ├── java/
│       │   └── com/haut/sports/
│       │       ├── entity/                 # 实体类
│       │       │   ├── User.java
│       │       │   ├── Event.java
│       │       │   ├── AthleteRegistration.java
│       │       │   ├── Referee.java
│       │       │   └── Volunteer.java
│       │       ├── dao/                    # 数据访问层
│       │       │   ├── UserDAO.java
│       │       │   ├── EventDAO.java
│       │       │   └── AthleteRegistrationDAO.java
│       │       ├── servlet/                # Servlet控制器
│       │       │   ├── LoginServlet.java
│       │       │   ├── RegisterServlet.java
│       │       │   ├── LogoutServlet.java
│       │       │   ├── EventServlet.java
│       │       │   └── AthleteServlet.java
│       │       └── util/                   # 工具类
│       │           └── DBUtil.java
│       ├── resources/
│       │   └── db.properties               # 数据库配置
│       └── webapp/
│           ├── WEB-INF/
│           │   └── web.xml                 # Web应用配置
│           ├── css/
│           │   └── style.css               # 样式文件
│           ├── admin/                      # 管理员页面
│           │   └── dashboard.jsp
│           ├── student/                    # 学生页面
│           │   └── dashboard.jsp
│           ├── teacher/                    # 教师页面
│           │   └── dashboard.jsp
│           ├── index.jsp                   # 首页
│           ├── login.jsp                   # 登录页面
│           └── register.jsp                # 注册页面
```

## 安装和部署

### 环境要求
- JDK 1.8 或更高版本
- Maven 3.6 或更高版本
- MySQL 5.7 或更高版本
- Apache Tomcat 8.5 或更高版本

### 安装步骤

#### 1. 创建数据库

```bash
# 登录MySQL
mysql -u root -p

# 执行数据库脚本
source sql/schema.sql
```

或者直接在MySQL中执行 `sql/schema.sql` 文件中的SQL语句。

#### 2. 配置数据库连接

编辑 `src/main/resources/db.properties` 文件，修改数据库连接信息：

```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/sports_management?useSSL=false&serverTimezone=Asia/Shanghai&characterEncoding=utf8
db.username=root
db.password=你的数据库密码
```

#### 3. 编译项目

在项目根目录下执行：

```bash
mvn clean compile
```

#### 4. 打包项目

```bash
mvn clean package
```

这将在 `target` 目录下生成 `sports-management-system.war` 文件。

#### 5. 部署到Tomcat

**方法一：使用Maven插件运行（推荐用于开发）**

```bash
mvn tomcat7:run
```

然后访问：http://localhost:8080/sports

**方法二：部署到Tomcat服务器**

1. 将生成的 `sports-management-system.war` 文件复制到Tomcat的 `webapps` 目录
2. 启动Tomcat服务器
3. 访问：http://localhost:8080/sports-management-system

## 使用说明

### 默认账户

系统默认提供以下测试账户：

| 用户名 | 密码 | 角色 | 说明 |
|--------|------|------|------|
| admin | admin123 | 管理员 | 系统管理员 |
| teacher001 | pass123 | 教师 | 测试教师账号 |
| student001 | pass123 | 学生 | 测试学生账号 |
| student002 | pass123 | 学生 | 测试学生账号 |

### 基本操作流程

1. **用户注册/登录**
   - 访问系统首页
   - 点击"立即登录"或"注册账号"
   - 填写相关信息完成注册/登录

2. **管理员操作**
   - 登录后进入管理员控制台
   - 创建运动会项目
   - 设置项目规则、时间、地点等信息
   - 管理报名审核

3. **学生/教师操作**
   - 登录后进入个人控制台
   - 浏览可报名的项目
   - 选择项目进行报名
   - 查看报名状态和成绩排名

4. **裁判员功能**
   - 报名成为裁判员
   - 审核通过后可以为运动员打分
   - 系统自动计算排名

5. **志愿者功能**
   - 报名成为志愿者
   - 查看分配的任务

## 数据库说明

### 主要数据表

- `users` - 用户表（管理员、教师、学生）
- `events` - 运动会项目表
- `athlete_registrations` - 运动员报名表
- `referees` - 裁判员表
- `volunteers` - 志愿者表
- `scores` - 评分记录表
- `rankings` - 排名统计表

## 开发说明

### 添加新功能

1. 在 `entity` 包中创建实体类
2. 在 `dao` 包中创建DAO类实现数据库操作
3. 在 `servlet` 包中创建Servlet处理业务逻辑
4. 在 `webapp` 目录下创建对应的JSP页面

### 调试技巧

- 使用IDE（如IntelliJ IDEA或Eclipse）的调试功能
- 查看Tomcat日志文件定位错误
- 使用浏览器开发者工具检查前端问题

## 常见问题

### 1. 数据库连接失败
- 检查 `db.properties` 配置是否正确
- 确认MySQL服务是否启动
- 检查数据库用户名和密码是否正确

### 2. 页面显示乱码
- 确保所有文件使用UTF-8编码
- 检查web.xml中的字符编码过滤器配置

### 3. 无法访问页面
- 检查Tomcat是否正常启动
- 确认访问的URL是否正确
- 查看Tomcat日志文件

## 维护和更新

### 备份数据库

```bash
mysqldump -u root -p sports_management > backup.sql
```

### 恢复数据库

```bash
mysql -u root -p sports_management < backup.sql
```

## 许可证

本项目仅用于学习和教学目的。

## 联系方式

如有问题，请联系系统管理员。

---

**河南工业大学 信息科学与工程学院**
