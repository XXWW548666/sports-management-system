<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.Event" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Event> events = (List<Event>) request.getAttribute("events");
    Set<Integer> registeredAsVolunteer = (Set<Integer>) request.getAttribute("registeredAsVolunteer");
    Set<Integer> registeredAsReferee = (Set<Integer>) request.getAttribute("registeredAsReferee");
    Set<Integer> registeredAsAthlete = (Set<Integer>) request.getAttribute("registeredAsAthlete");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>志愿者报名 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>志愿者报名</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/<%= user.getUserType() %>/dashboard.jsp" class="btn btn-small">返回控制台</a>
                <a href="${pageContext.request.contextPath}/volunteer/my-applications" class="btn btn-small">我的申请</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <div class="content">
            <h2>可报名的运动会项目</h2>
            <p class="info-text">选择您想担任志愿者的项目</p>
            
            <% if (events == null || events.isEmpty()) { %>
                <div class="empty-state">
                    <p>暂无可报名的项目</p>
                </div>
            <% } else { %>
                <div class="events-grid">
                    <% for (Event event : events) { 
                        int eventId = event.getEventId();
                        boolean isVolunteer = registeredAsVolunteer != null && registeredAsVolunteer.contains(eventId);
                        boolean isReferee = registeredAsReferee != null && registeredAsReferee.contains(eventId);
                        boolean isAthlete = registeredAsAthlete != null && registeredAsAthlete.contains(eventId);
                        boolean isRegistered = isVolunteer || isReferee || isAthlete;
                    %>
                    <div class="event-card">
                        <h3><%= event.getEventName() %></h3>
                        <div class="event-info">
                            <p><strong>类型：</strong><%= "individual".equals(event.getEventType()) ? "个人项目" : "团体项目" %></p>
                            <p><strong>时间：</strong><%= event.getEventDate() %> <%= event.getEventTime() %></p>
                            <p><strong>地点：</strong><%= event.getLocation() %></p>
                            <p><strong>状态：</strong>
                                <% 
                                    String statusBadge = "";
                                    String statusText = "";
                                    if ("upcoming".equals(event.getStatus())) {
                                        statusBadge = "badge-info";
                                        statusText = "即将开始";
                                    } else if ("ongoing".equals(event.getStatus())) {
                                        statusBadge = "badge-green";
                                        statusText = "进行中";
                                    } else if ("completed".equals(event.getStatus())) {
                                        statusBadge = "badge-secondary";
                                        statusText = "已结束";
                                    } else {
                                        statusBadge = "badge-danger";
                                        statusText = "已取消";
                                    }
                                %>
                                <span class="badge <%= statusBadge %>"><%= statusText %></span>
                            </p>
                        </div>
                        <div class="event-actions">
                            <% if (isVolunteer) { %>
                                <button class="btn btn-registered" disabled>✓ 已报名志愿者</button>
                            <% } else if (isReferee) { %>
                                <button class="btn btn-registered" disabled>✓ 已报名裁判</button>
                            <% } else if (isAthlete) { %>
                                <button class="btn btn-registered" disabled>✓ 已报名运动员</button>
                            <% } else { %>
                                <a href="${pageContext.request.contextPath}/volunteer/register?eventId=<%= event.getEventId() %>" class="btn btn-primary">报名志愿者</a>
                            <% } %>
                            <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" class="btn btn-secondary">查看详情</a>
                        </div>
                    </div>
                    <% } %>
                </div>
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
        
        .info-text {
            color: #7f8c8d;
            margin-bottom: 30px;
        }
        
        .events-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 20px;
        }
        
        .event-card {
            border: 1px solid #e0e0e0;
            border-radius: 8px;
            padding: 20px;
            background-color: #fafafa;
            transition: all 0.3s;
        }
        
        .event-card:hover {
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            transform: translateY(-2px);
        }
        
        .event-card h3 {
            margin-top: 0;
            color: #2c3e50;
            border-bottom: 2px solid #27ae60;
            padding-bottom: 10px;
        }
        
        .event-info p {
            margin: 10px 0;
            color: #555;
        }
        
        .event-actions {
            margin-top: 15px;
            display: flex;
            gap: 10px;
        }
        
        .event-actions .btn {
            flex: 1;
            text-align: center;
        }
        
        .badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 3px;
            font-size: 12px;
            font-weight: bold;
            color: white;
        }
        
        .badge-info {
            background-color: #3498db;
        }
        
        .badge-green {
            background-color: #27ae60;
        }
        
        .badge-secondary {
            background-color: #95a5a6;
        }
        
        .badge-danger {
            background-color: #e74c3c;
        }
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
        }
        
        .btn-registered {
            background-color: #95a5a6;
            color: white;
            cursor: not-allowed;
            opacity: 0.7;
        }
        
        .btn-registered:hover {
            background-color: #95a5a6;
            transform: none;
        }
    </style>
</body>
</html>
