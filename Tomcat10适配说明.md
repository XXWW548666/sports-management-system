# Tomcat 10 版本适配说明

## 重要更新

项目已经适配 **Tomcat 10** 版本！

### 主要变更

#### 1. API 变更
Tomcat 10 使用 **Jakarta EE 9**，所有 `javax.*` 包已更改为 `jakarta.*`

**变更前（Tomcat 9 及以下）：**
```java
import javax.servlet.http.HttpServlet;
import javax.servlet.annotation.WebServlet;
```

**变更后（Tomcat 10）：**
```java
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.annotation.WebServlet;
```

#### 2. 依赖更新

**pom.xml 中的依赖已更新为：**

```xml
<!-- Jakarta Servlet API (Tomcat 10) -->
<dependency>
    <groupId>jakarta.servlet</groupId>
    <artifactId>jakarta.servlet-api</artifactId>
    <version>6.0.0</version>
    <scope>provided</scope>
</dependency>

<!-- Jakarta JSP API (Tomcat 10) -->
<dependency>
    <groupId>jakarta.servlet.jsp</groupId>
    <artifactId>jakarta.servlet.jsp-api</artifactId>
    <version>3.1.0</version>
    <scope>provided</scope>
</dependency>

<!-- Jakarta JSTL (Tomcat 10) -->
<dependency>
    <groupId>org.glassfish.web</groupId>
    <artifactId>jakarta.servlet.jsp.jstl</artifactId>
    <version>3.0.1</version>
</dependency>
```

#### 3. Java 版本升级

- **从 Java 8 升级到 Java 11**
- 确保你的 JDK 版本为 11 或更高

#### 4. web.xml 更新

```xml
<web-app xmlns="https://jakarta.ee/xml/ns/jakartaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="https://jakarta.ee/xml/ns/jakartaee
         https://jakarta.ee/xml/ns/jakartaee/web-app_6_0.xsd"
         version="6.0">
```

## 环境要求

### 必需软件
- ✅ **JDK 11** 或更高版本
- ✅ **Apache Tomcat 10.x**
- ✅ **Maven 3.6+**
- ✅ **MySQL 5.7+**

### 检查你的环境

#### 检查 Java 版本
```bash
java -version
```
应该显示 Java 11 或更高版本

#### 检查 Maven 版本
```bash
mvn -version
```

#### 检查 Tomcat 版本
在 Tomcat 的 `bin` 目录下运行：
```bash
# Windows
catalina.bat version

# Linux/Mac
./catalina.sh version
```

## 部署步骤（Tomcat 10）

### 方式一：直接部署到 Tomcat 10

1. **编译打包项目**
```bash
cd sports-management-system
mvn clean package
```

2. **复制 WAR 文件**
将生成的 `target/sports-management-system.war` 复制到 Tomcat 10 的 `webapps` 目录

3. **启动 Tomcat**
```bash
# Windows
cd %TOMCAT_HOME%\bin
startup.bat

# Linux/Mac
cd $TOMCAT_HOME/bin
./startup.sh
```

4. **访问系统**
```
http://localhost:8080/sports-management-system
```

### 方式二：在 IDE 中配置 Tomcat 10

#### IntelliJ IDEA

1. 点击 **Run** -> **Edit Configurations**
2. 点击 **+** 添加新配置 -> 选择 **Tomcat Server** -> **Local**
3. 在 **Application server** 中选择你的 Tomcat 10 安装路径
4. 在 **Deployment** 标签页，点击 **+** 添加 Artifact
5. 选择 `sports-management-system:war exploded`
6. 设置 **Application context** 为 `/sports`
7. 点击 **OK**，然后运行

#### Eclipse

1. 右键点击项目 -> **Run As** -> **Run on Server**
2. 选择 **Tomcat v10.0 Server**
3. 如果没有，先添加 Tomcat 10 服务器配置
4. 完成配置后运行

## 已更新的文件

以下文件已经适配 Tomcat 10：

- ✅ `pom.xml` - Maven 配置文件
- ✅ `src/main/java/com/haut/sports/servlet/LoginServlet.java`
- ✅ `src/main/java/com/haut/sports/servlet/RegisterServlet.java`
- ✅ `src/main/java/com/haut/sports/servlet/LogoutServlet.java`
- ✅ `src/main/java/com/haut/sports/servlet/EventServlet.java`
- ✅ `src/main/java/com/haut/sports/servlet/AthleteServlet.java`
- ✅ `src/main/webapp/WEB-INF/web.xml`

## 常见问题

### 问题1：编译错误 "jakarta cannot be resolved"

**原因：** Maven 依赖未下载或 IDE 未同步

**解决方法：**
```bash
# 清理并重新下载依赖
mvn clean install -U

# 在 IntelliJ IDEA 中
右键点击项目 -> Maven -> Reload Project

# 在 Eclipse 中
右键点击项目 -> Maven -> Update Project
```

### 问题2：部署到 Tomcat 10 后无法启动

**原因：** 可能使用了旧版本的 javax 依赖

**解决方法：**
1. 确保 pom.xml 中没有 `javax.servlet` 依赖
2. 清理 Maven 缓存：`mvn clean`
3. 重新打包：`mvn package`

### 问题3：JSP 页面报错

**原因：** JSTL 标签库不兼容

**解决方法：**
确保使用 Jakarta 版本的 JSTL：
```xml
<dependency>
    <groupId>org.glassfish.web</groupId>
    <artifactId>jakarta.servlet.jsp.jstl</artifactId>
    <version>3.0.1</version>
</dependency>
```

### 问题4：需要降级到 Tomcat 9

如果你需要使用 Tomcat 9 或更低版本，请将代码回退到使用 `javax.servlet`：

1. 在 pom.xml 中使用 `javax.servlet-api`
2. 将所有 Servlet 文件中的 `jakarta.servlet` 改回 `javax.servlet`
3. 更新 web.xml 为 Servlet 3.1 规范

## Tomcat 版本对照表

| Tomcat 版本 | Servlet 规范 | JSP 规范 | Java 版本 |
|------------|-------------|---------|----------|
| Tomcat 10.1.x | Jakarta Servlet 6.0 | Jakarta JSP 3.1 | Java 11+ |
| Tomcat 10.0.x | Jakarta Servlet 5.0 | Jakarta JSP 3.0 | Java 8+ |
| Tomcat 9.0.x | Servlet 4.0 | JSP 2.3 | Java 8+ |
| Tomcat 8.5.x | Servlet 3.1 | JSP 2.3 | Java 7+ |

## 测试确认

部署后，请测试以下功能：

- [ ] 访问首页 http://localhost:8080/sports-management-system
- [ ] 用户登录功能
- [ ] 用户注册功能
- [ ] 管理员创建项目
- [ ] 学生报名功能
- [ ] 查看项目列表

## 总结

现在你的项目已经完全适配 **Tomcat 10**！所有的代码都使用了 Jakarta EE 9 规范。

如果遇到任何问题，请检查：
1. JDK 版本是否为 11+
2. Tomcat 版本是否为 10.x
3. Maven 依赖是否正确下载
4. 数据库配置是否正确

---

**祝你使用愉快！**
