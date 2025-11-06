<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    User user = (User) request.getAttribute("user");
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>编辑用户 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>编辑用户</h1>
            <div class="user-info">
                <span>管理员：<%= currentUser.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-small">返回用户列表</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <div class="content">
            <div class="page-header">
                <h2>编辑用户信息</h2>
                <p class="subtitle">用户名: <%= user.getUsername() %></p>
            </div>
            
            <% if (error != null) { %>
                <div class="alert alert-error"><%= error %></div>
            <% } %>
            
            <!-- 基本信息表单 -->
            <div class="form-section">
                <h3>📝 基本信息</h3>
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="userId" value="<%= user.getUserId() %>">
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="realName">真实姓名 *</label>
                            <input type="text" id="realName" name="realName" value="<%= user.getRealName() %>" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="userType">用户类型 *</label>
                            <select id="userType" name="userType" required>
                                <option value="student" <%= "student".equals(user.getUserType()) ? "selected" : "" %>>学生</option>
                                <option value="teacher" <%= "teacher".equals(user.getUserType()) ? "selected" : "" %>>教师</option>
                                <option value="admin" <%= "admin".equals(user.getUserType()) ? "selected" : "" %>>管理员</option>
                            </select>
                        </div>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="department">院系</label>
                            <input type="text" id="department" name="department" value="<%= user.getDepartment() != null ? user.getDepartment() : "" %>">
                        </div>
                        
                        <div class="form-group">
                            <label for="major">专业</label>
                            <input type="text" id="major" name="major" value="<%= user.getMajor() != null ? user.getMajor() : "" %>">
                        </div>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="grade">年级</label>
                            <input type="text" id="grade" name="grade" value="<%= user.getGrade() != null ? user.getGrade() : "" %>">
                        </div>
                        
                        <div class="form-group">
                            <label for="className">班级</label>
                            <input type="text" id="className" name="className" value="<%= user.getClassName() != null ? user.getClassName() : "" %>">
                        </div>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="phone">联系电话</label>
                            <input type="tel" id="phone" name="phone" value="<%= user.getPhone() != null ? user.getPhone() : "" %>">
                        </div>
                        
                        <div class="form-group">
                            <label for="email">电子邮箱</label>
                            <input type="email" id="email" name="email" value="<%= user.getEmail() != null ? user.getEmail() : "" %>">
                        </div>
                    </div>
                    
                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">保存修改</button>
                        <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-secondary">取消</a>
                    </div>
                </form>
            </div>
            
            <!-- 修改密码表单 -->
            <div class="form-section">
                <h3>🔐 修改密码</h3>
                <form action="${pageContext.request.contextPath}/admin/users" method="post" onsubmit="return validatePassword()">
                    <input type="hidden" name="action" value="updatePassword">
                    <input type="hidden" name="userId" value="<%= user.getUserId() %>">
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="newPassword">新密码 *</label>
                            <input type="password" id="newPassword" name="newPassword" minlength="6" required>
                            <small>密码长度至少6位</small>
                        </div>
                        
                        <div class="form-group">
                            <label for="confirmPassword">确认密码 *</label>
                            <input type="password" id="confirmPassword" name="confirmPassword" minlength="6" required>
                        </div>
                    </div>
                    
                    <div class="form-actions">
                        <button type="submit" class="btn btn-warning">修改密码</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <style>
        .content {
            background-color: #fff;
            padding: 30px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            max-width: 900px;
            margin: 0 auto;
        }
        
        .page-header {
            margin-bottom: 30px;
            border-bottom: 2px solid #ecf0f1;
            padding-bottom: 15px;
        }
        
        .page-header h2 {
            margin: 0 0 5px 0;
            color: #2c3e50;
        }
        
        .subtitle {
            color: #7f8c8d;
            margin: 0;
            font-size: 14px;
        }
        
        .alert {
            padding: 15px 20px;
            margin-bottom: 20px;
            border-radius: 4px;
            font-size: 14px;
        }
        
        .alert-error {
            background-color: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
        }
        
        .form-section {
            margin-bottom: 40px;
            padding: 25px;
            background-color: #f8f9fa;
            border-radius: 5px;
        }
        
        .form-section h3 {
            margin: 0 0 20px 0;
            color: #34495e;
            font-size: 18px;
        }
        
        .form-row {
            display: flex;
            gap: 20px;
            margin-bottom: 20px;
        }
        
        .form-group {
            flex: 1;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
            color: #2c3e50;
            font-size: 14px;
        }
        
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            box-sizing: border-box;
        }
        
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #3498db;
        }
        
        .form-group small {
            display: block;
            margin-top: 5px;
            color: #7f8c8d;
            font-size: 12px;
        }
        
        .form-actions {
            display: flex;
            gap: 10px;
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #ddd;
        }
        
        .btn {
            padding: 10px 24px;
            border: none;
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            transition: all 0.3s;
        }
        
        .btn-primary {
            background-color: #3498db;
            color: white;
        }
        
        .btn-primary:hover {
            background-color: #2980b9;
        }
        
        .btn-warning {
            background-color: #f39c12;
            color: white;
        }
        
        .btn-warning:hover {
            background-color: #e67e22;
        }
        
        .btn-secondary {
            background-color: #95a5a6;
            color: white;
        }
        
        .btn-secondary:hover {
            background-color: #7f8c8d;
        }
    </style>
    
    <script>
        function validatePassword() {
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            
            if (newPassword !== confirmPassword) {
                alert('两次输入的密码不一致！');
                return false;
            }
            
            if (newPassword.length < 6) {
                alert('密码长度至少6位！');
                return false;
            }
            
            return confirm('确定要修改该用户的密码吗？');
        }
    </script>
</body>
</html>
