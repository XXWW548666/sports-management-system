<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<User> users = (List<User>) request.getAttribute("users");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>用户管理 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>用户管理</h1>
            <div class="user-info">
                <span>管理员：<%= currentUser.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="btn btn-small">返回控制台</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <nav class="admin-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/">项目管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/users" class="active">用户管理</a></li>
            </ul>
        </nav>
        
        <div class="content">
            <div class="page-header">
                <h2>所有用户</h2>
            </div>
            
            <%
                String success = request.getParameter("success");
                String error = request.getParameter("error");
                if ("update".equals(success)) {
            %>
                <div class="alert alert-success">✓ 用户信息更新成功！</div>
            <%
                } else if ("password".equals(success)) {
            %>
                <div class="alert alert-success">✓ 密码修改成功！</div>
            <%
                } else if ("delete".equals(success)) {
            %>
                <div class="alert alert-success">✓ 用户删除成功！</div>
            <%
                } else if ("self".equals(error)) {
            %>
                <div class="alert alert-error">✗ 不能删除自己的账号！</div>
            <%
                } else if ("delete".equals(error)) {
            %>
                <div class="alert alert-error">✗ 删除用户失败！</div>
            <%
                }
            %>
            
            <% if (users == null || users.isEmpty()) { %>
                <div class="empty-state">
                    <p>暂无用户数据。</p>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>用户ID</th>
                            <th>用户名</th>
                            <th>真实姓名</th>
                            <th>用户类型</th>
                            <th>院系</th>
                            <th>专业</th>
                            <th>联系电话</th>
                            <th>注册时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (User u : users) { %>
                        <tr>
                            <td><%= u.getUserId() %></td>
                            <td><%= u.getUsername() %></td>
                            <td><%= u.getRealName() %></td>
                            <td>
                                <% 
                                    String userType = u.getUserType();
                                    String badge = "";
                                    String text = "";
                                    if ("admin".equals(userType)) {
                                        badge = "badge-danger";
                                        text = "管理员";
                                    } else if ("student".equals(userType)) {
                                        badge = "badge-blue";
                                        text = "学生";
                                    } else if ("teacher".equals(userType)) {
                                        badge = "badge-green";
                                        text = "教师";
                                    }
                                %>
                                <span class="badge <%= badge %>"><%= text %></span>
                            </td>
                            <td><%= u.getDepartment() != null ? u.getDepartment() : "-" %></td>
                            <td><%= u.getMajor() != null ? u.getMajor() : "-" %></td>
                            <td><%= u.getPhone() != null ? u.getPhone() : "-" %></td>
                            <td><%= u.getCreatedAt() %></td>
                            <td class="action-buttons">
                                <a href="${pageContext.request.contextPath}/admin/users?action=edit&id=<%= u.getUserId() %>" class="btn-action btn-edit">编辑</a>
                                <% if (u.getUserId() != currentUser.getUserId()) { %>
                                    <a href="javascript:void(0)" onclick="confirmDelete(<%= u.getUserId() %>, '<%= u.getUsername() %>')" class="btn-action btn-delete">删除</a>
                                <% } %>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>
    </div>
    
    <style>
        .content {
            background-color: #fff;
            padding: 30px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        .page-header {
            margin-bottom: 30px;
        }
        
        .alert {
            padding: 15px 20px;
            margin-bottom: 20px;
            border-radius: 4px;
            font-size: 14px;
        }
        
        .alert-success {
            background-color: #d4edda;
            border: 1px solid #c3e6cb;
            color: #155724;
        }
        
        .alert-error {
            background-color: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .data-table th,
        .data-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ecf0f1;
        }
        
        .data-table th {
            background-color: #f8f9fa;
            font-weight: bold;
            color: #2c3e50;
        }
        
        .data-table tbody tr:hover {
            background-color: #f8f9fa;
        }
        
        .badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 3px;
            font-size: 12px;
            font-weight: bold;
            color: white;
        }
        
        .badge-danger {
            background-color: #e74c3c;
        }
        
        .badge-blue {
            background-color: #3498db;
        }
        
        .badge-green {
            background-color: #27ae60;
        }
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
        }
        
        .action-buttons {
            white-space: nowrap;
        }
        
        .btn-action {
            display: inline-block;
            padding: 6px 12px;
            margin-right: 5px;
            border: none;
            border-radius: 3px;
            font-size: 12px;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .btn-edit {
            background-color: #3498db;
            color: white;
        }
        
        .btn-edit:hover {
            background-color: #2980b9;
        }
        
        .btn-delete {
            background-color: #e74c3c;
            color: white;
        }
        
        .btn-delete:hover {
            background-color: #c0392b;
        }
    </style>
    
    <script>
        function confirmDelete(userId, username) {
            if (confirm('确定要删除用户 "' + username + '" 吗？\n\n此操作不可恢复！')) {
                window.location.href = '${pageContext.request.contextPath}/admin/users?action=delete&id=' + userId;
            }
        }
    </script>
</body>
</html>
