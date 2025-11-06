<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>创建项目 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>创建运动会项目</h1>
            <div class="user-info">
                <span>管理员：<%= user.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="btn btn-small">返回控制台</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <nav class="admin-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/">项目管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/event-create.jsp" class="active">创建项目</a></li>
            </ul>
        </nav>
        
        <div class="content">
            <h2>新建运动会项目</h2>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error">
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>
            
            <form action="${pageContext.request.contextPath}/event/create" method="post">
                <div class="form-group">
                    <label for="eventName">项目名称：*</label>
                    <input type="text" id="eventName" name="eventName" required placeholder="例如：男子100米短跑">
                </div>
                
                <div class="form-group">
                    <label for="eventType">项目类型：*</label>
                    <select id="eventType" name="eventType" required>
                        <option value="">请选择</option>
                        <option value="individual">个人项目</option>
                        <option value="team">团体项目</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="description">项目描述：</label>
                    <textarea id="description" name="description" rows="3" placeholder="项目简介和说明"></textarea>
                </div>
                
                <div class="form-group">
                    <label for="rules">项目规则：</label>
                    <textarea id="rules" name="rules" rows="5" placeholder="详细规则说明"></textarea>
                </div>
                
                <div class="form-group">
                    <label for="eventDate">比赛日期：*</label>
                    <input type="date" id="eventDate" name="eventDate" required>
                </div>
                
                <div class="form-group">
                    <label for="eventTime">比赛时间：*</label>
                    <input type="time" id="eventTime" name="eventTime" required>
                </div>
                
                <div class="form-group">
                    <label for="location">比赛地点：*</label>
                    <input type="text" id="location" name="location" required placeholder="例如：田径场">
                </div>
                
                <div class="form-group">
                    <label for="maxParticipants">最大参与人数：*</label>
                    <input type="number" id="maxParticipants" name="maxParticipants" required min="1" value="50">
                </div>
                
                <div class="form-group">
                    <label for="genderLimit">性别限制：*</label>
                    <select id="genderLimit" name="genderLimit" required>
                        <option value="all">不限</option>
                        <option value="male">仅限男生</option>
                        <option value="female">仅限女生</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="participantType">参与者类型：*</label>
                    <select id="participantType" name="participantType" required>
                        <option value="student">学生</option>
                        <option value="teacher">教师</option>
                        <option value="all">学生和教师</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <button type="submit" class="btn btn-primary">创建项目</button>
                    <a href="${pageContext.request.contextPath}/event/" class="btn btn-secondary">取消</a>
                </div>
            </form>
        </div>
    </div>
    
    <style>
        .content {
            background-color: #fff;
            padding: 30px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            max-width: 800px;
            margin: 0 auto;
        }
        
        textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-family: inherit;
            resize: vertical;
        }
        
        textarea:focus {
            outline: none;
            border-color: #3498db;
        }
    </style>
</body>
</html>
