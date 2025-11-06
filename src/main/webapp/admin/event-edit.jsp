<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.Event" %>
<%
    com.haut.sports.entity.User user = (com.haut.sports.entity.User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    Event event = (Event) request.getAttribute("event");
    if (event == null) {
        response.sendRedirect(request.getContextPath() + "/event/");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>编辑项目 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>编辑项目</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="btn btn-small">控制台</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <nav class="admin-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/" class="active">项目管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/event-create.jsp">创建项目</a></li>
            </ul>
        </nav>
        
        <div class="content">
            <div class="action-bar">
                <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" class="btn">← 返回详情</a>
            </div>
            
            <form action="${pageContext.request.contextPath}/event/update" method="post" class="form-card">
                <input type="hidden" name="eventId" value="<%= event.getEventId() %>">
                
                <h2>编辑项目信息</h2>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="error-message">
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <div class="form-group">
                    <label for="eventName">项目名称 <span class="required">*</span></label>
                    <input type="text" id="eventName" name="eventName" 
                           value="<%= event.getEventName() %>" required>
                </div>
                
                <div class="form-group">
                    <label for="eventType">项目类型 <span class="required">*</span></label>
                    <select id="eventType" name="eventType" required>
                        <option value="individual" <%= "individual".equals(event.getEventType()) ? "selected" : "" %>>个人项目</option>
                        <option value="team" <%= "team".equals(event.getEventType()) ? "selected" : "" %>>团体项目</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="description">项目描述</label>
                    <textarea id="description" name="description" rows="4"><%= event.getDescription() != null ? event.getDescription() : "" %></textarea>
                </div>
                
                <div class="form-group">
                    <label for="rules">比赛规则</label>
                    <textarea id="rules" name="rules" rows="6"><%= event.getRules() != null ? event.getRules() : "" %></textarea>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="eventDate">比赛日期 <span class="required">*</span></label>
                        <input type="date" id="eventDate" name="eventDate" 
                               value="<%= event.getEventDate() %>" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="eventTime">比赛时间 <span class="required">*</span></label>
                        <input type="time" id="eventTime" name="eventTime" 
                               value="<%= event.getEventTime() %>" required>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="location">比赛地点 <span class="required">*</span></label>
                    <input type="text" id="location" name="location" 
                           value="<%= event.getLocation() %>" required>
                </div>
                
                <div class="form-group">
                    <label for="maxParticipants">最大参赛人数 <span class="required">*</span></label>
                    <input type="number" id="maxParticipants" name="maxParticipants" 
                           min="1" value="<%= event.getMaxParticipants() %>" required>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="genderLimit">性别限制 <span class="required">*</span></label>
                        <select id="genderLimit" name="genderLimit" required>
                            <option value="all" <%= "all".equals(event.getGenderLimit()) ? "selected" : "" %>>不限</option>
                            <option value="male" <%= "male".equals(event.getGenderLimit()) ? "selected" : "" %>>仅限男生</option>
                            <option value="female" <%= "female".equals(event.getGenderLimit()) ? "selected" : "" %>>仅限女生</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label for="participantType">参赛对象 <span class="required">*</span></label>
                        <select id="participantType" name="participantType" required>
                            <option value="all" <%= "all".equals(event.getParticipantType()) ? "selected" : "" %>>所有人</option>
                            <option value="student" <%= "student".equals(event.getParticipantType()) ? "selected" : "" %>>仅学生</option>
                            <option value="teacher" <%= "teacher".equals(event.getParticipantType()) ? "selected" : "" %>>仅教师</option>
                        </select>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="status">项目状态 <span class="required">*</span></label>
                    <select id="status" name="status" required>
                        <option value="upcoming" <%= "upcoming".equals(event.getStatus()) ? "selected" : "" %>>即将开始</option>
                        <option value="ongoing" <%= "ongoing".equals(event.getStatus()) ? "selected" : "" %>>进行中</option>
                        <option value="completed" <%= "completed".equals(event.getStatus()) ? "selected" : "" %>>已完成</option>
                        <option value="cancelled" <%= "cancelled".equals(event.getStatus()) ? "selected" : "" %>>已取消</option>
                    </select>
                </div>
                
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">保存更改</button>
                    <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" 
                       class="btn">取消</a>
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
        }
        
        .action-bar {
            margin-bottom: 20px;
        }
        
        .form-card {
            max-width: 800px;
            margin: 0 auto;
        }
        
        .form-card h2 {
            color: #2c3e50;
            margin-bottom: 30px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
            color: #34495e;
        }
        
        .form-group input[type="text"],
        .form-group input[type="date"],
        .form-group input[type="time"],
        .form-group input[type="number"],
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            box-sizing: border-box;
        }
        
        .form-group textarea {
            resize: vertical;
            font-family: inherit;
        }
        
        .form-row {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }
        
        .required {
            color: #e74c3c;
        }
        
        .form-actions {
            margin-top: 30px;
            display: flex;
            gap: 10px;
        }
        
        .error-message {
            background-color: #fee;
            color: #c00;
            padding: 12px;
            border-radius: 4px;
            margin-bottom: 20px;
            border-left: 4px solid #c00;
        }
    </style>
</body>
</html>
