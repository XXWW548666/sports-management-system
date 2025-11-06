<%@ page language="java" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>用户注册 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <div class="register-box">
            <h2>用户注册</h2>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error">
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>
            
            <form action="${pageContext.request.contextPath}/register" method="post">
                <div class="form-group">
                    <label for="username">用户名：</label>
                    <input type="text" id="username" name="username" required>
                </div>
                
                <div class="form-group">
                    <label for="password">密码：</label>
                    <input type="password" id="password" name="password" required>
                </div>
                
                <div class="form-group">
                    <label for="confirmPassword">确认密码：</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required>
                </div>
                
                <div class="form-group">
                    <label for="realName">真实姓名：</label>
                    <input type="text" id="realName" name="realName" required>
                </div>
                
                <div class="form-group">
                    <label for="userType">用户类型：</label>
                    <select id="userType" name="userType" required onchange="toggleStudentFields()">
                        <option value="">请选择</option>
                        <option value="student">学生</option>
                        <option value="teacher">教师</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="department">学院：</label>
                    <input type="text" id="department" name="department" required>
                </div>
                
                <div id="studentFields" style="display:none;">
                    <div class="form-group">
                        <label for="major">专业：</label>
                        <input type="text" id="major" name="major">
                    </div>
                    
                    <div class="form-group">
                        <label for="grade">年级：</label>
                        <input type="text" id="grade" name="grade" placeholder="例如：2021级">
                    </div>
                    
                    <div class="form-group">
                        <label for="className">班级：</label>
                        <input type="text" id="className" name="className" placeholder="例如：计科211">
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="phone">联系电话：</label>
                    <input type="text" id="phone" name="phone">
                </div>
                
                <div class="form-group">
                    <label for="email">邮箱：</label>
                    <input type="email" id="email" name="email">
                </div>
                
                <div class="form-group">
                    <button type="submit" class="btn btn-primary">注册</button>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-secondary">返回登录</a>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        function toggleStudentFields() {
            var userType = document.getElementById("userType").value;
            var studentFields = document.getElementById("studentFields");
            if (userType === "student") {
                studentFields.style.display = "block";
            } else {
                studentFields.style.display = "none";
            }
        }
    </script>
</body>
</html>
