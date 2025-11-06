<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.Event" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    Event event = (Event) request.getAttribute("event");
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>志愿者报名确认</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>志愿者报名确认</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/volunteer/" class="btn btn-small">返回</a>
            </div>
        </header>
        
        <div class="content">
            <% if (error != null) { %>
                <div class="alert alert-danger"><%= error %></div>
            <% } %>
            
            <% if (event != null) { %>
                <h2>项目信息</h2>
                <div class="event-details">
                    <p><strong>项目名称：</strong><%= event.getEventName() %></p>
                    <p><strong>项目类型：</strong><%= "individual".equals(event.getEventType()) ? "个人项目" : "团体项目" %></p>
                    <p><strong>比赛时间：</strong><%= event.getEventDate() %> <%= event.getEventTime() %></p>
                    <p><strong>比赛地点：</strong><%= event.getLocation() %></p>
                    <p><strong>项目描述：</strong><%= event.getDescription() != null ? event.getDescription() : "暂无描述" %></p>
                </div>
                
                <h2>申请人信息</h2>
                <div class="user-details">
                    <p><strong>姓名：</strong><%= user.getRealName() %></p>
                    <p><strong>用户类型：</strong><%= "teacher".equals(user.getUserType()) ? "教师" : "学生" %></p>
                    <p><strong>学院：</strong><%= user.getDepartment() %></p>
                </div>
                
                <% if (error == null) { %>
                    <form method="post" action="${pageContext.request.contextPath}/volunteer/register">
                        <input type="hidden" name="eventId" value="<%= event.getEventId() %>">
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">确认报名</button>
                            <a href="${pageContext.request.contextPath}/volunteer/" class="btn btn-secondary">取消</a>
                        </div>
                        <p class="info-note">提示：报名后需等待管理员审核批准并分配任务</p>
                    </form>
                <% } %>
            <% } %>
        </div>
    </div>
    
    <style>
        .content {
            max-width: 800px;
            margin: 0 auto;
            background-color: #fff;
            padding: 30px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        .event-details, .user-details {
            background-color: #f8f9fa;
            padding: 20px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        
        .event-details p, .user-details p {
            margin: 10px 0;
        }
        
        .form-actions {
            margin-top: 30px;
            display: flex;
            gap: 10px;
        }
        
        .info-note {
            margin-top: 15px;
            color: #7f8c8d;
            font-size: 14px;
            font-style: italic;
        }
        
        .alert {
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        
        .alert-danger {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
    </style>
</body>
</html>
