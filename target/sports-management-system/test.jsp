<%@ page language="java" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>系统测试页面</title>
    <style>
        body { font-family: Arial, sans-serif; padding: 20px; }
        .test-item { margin: 15px 0; padding: 15px; border: 1px solid #ddd; border-radius: 5px; }
        .success { background-color: #d4edda; border-color: #c3e6cb; }
        .info { background-color: #d1ecf1; border-color: #bee5eb; }
        a { color: #007bff; text-decoration: none; }
        a:hover { text-decoration: underline; }
        h1 { color: #2c3e50; }
    </style>
</head>
<body>
    <h1>🔧 系统功能测试页面</h1>
    
    <div class="test-item info">
        <h3>当前状态</h3>
        <p>Session 用户: <%= session.getAttribute("user") != null ? ((com.haut.sports.entity.User)session.getAttribute("user")).getRealName() : "未登录" %></p>
        <p>Context Path: <%= request.getContextPath() %></p>
        <p>服务器: <%= application.getServerInfo() %></p>
    </div>
    
    <div class="test-item">
        <h3>📋 测试链接</h3>
        <ul>
            <li><a href="<%= request.getContextPath() %>/test/hello" target="_blank">测试Servlet (/test/hello)</a></li>
            <li><a href="<%= request.getContextPath() %>/login.jsp">登录页面</a></li>
            <li><a href="<%= request.getContextPath() %>/event/">项目列表 (/event/)</a></li>
            <li><a href="<%= request.getContextPath() %>/admin/users">用户管理 (/admin/users)</a></li>
            <li><a href="<%= request.getContextPath() %>/admin/registrations">报名管理 (/admin/registrations)</a></li>
        </ul>
    </div>
    
    <div class="test-item">
        <h3>🔍 Servlet 映射检查</h3>
        <p>以下URL应该可以访问（需要先登录管理员账号）：</p>
        <pre>
/sports/admin/users          → AdminUserServlet
/sports/admin/registrations  → AdminRegistrationServlet
/sports/event/               → EventServlet
/sports/athlete/             → AthleteServlet
/sports/login                → LoginServlet
/sports/logout               → LogoutServlet
/sports/register             → RegisterServlet
        </pre>
    </div>
    
    <div class="test-item success">
        <h3>✅ 如果看到这个页面</h3>
        <p>说明 JSP 页面可以正常访问！</p>
        <p>如果 Servlet 404，可能是：</p>
        <ul>
            <li>1. Tomcat 没有重启</li>
            <li>2. 工件没有重新构建</li>
            <li>3. IDEA 部署配置有问题</li>
        </ul>
    </div>
    
    <div class="test-item">
        <h3>🎯 快速测试步骤</h3>
        <ol>
            <li>先点击上面的 "测试Servlet" 链接</li>
            <li>如果成功，说明 Servlet 工作正常</li>
            <li>然后登录管理员账号（admin/admin123）</li>
            <li>再测试 "用户管理" 和 "报名管理" 链接</li>
        </ol>
    </div>
</body>
</html>
