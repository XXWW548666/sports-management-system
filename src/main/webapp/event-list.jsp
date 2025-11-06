<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.Event" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%
    List<Event> events = (List<Event>) request.getAttribute("events");
    Set<Integer> registeredAsAthlete = (Set<Integer>) request.getAttribute("registeredAsAthlete");
    Set<Integer> registeredAsReferee = (Set<Integer>) request.getAttribute("registeredAsReferee");
    Set<Integer> registeredAsVolunteer = (Set<Integer>) request.getAttribute("registeredAsVolunteer");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>项目列表 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>运动会项目列表</h1>
            <div class="user-info">
                <%
                    com.haut.sports.entity.User user = (com.haut.sports.entity.User) session.getAttribute("user");
                    if (user != null) {
                %>
                    <span>欢迎，<%= user.getRealName() %></span>
                    <% if ("admin".equals(user.getUserType())) { %>
                        <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="btn btn-small">控制台</a>
                    <% } else if ("student".equals(user.getUserType())) { %>
                        <a href="${pageContext.request.contextPath}/student/dashboard.jsp" class="btn btn-small">控制台</a>
                    <% } else if ("teacher".equals(user.getUserType())) { %>
                        <a href="${pageContext.request.contextPath}/teacher/dashboard.jsp" class="btn btn-small">控制台</a>
                    <% } %>
                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-small">登录</a>
                <% } %>
            </div>
        </header>
        
        <% if (user != null && "admin".equals(user.getUserType())) { %>
        <nav class="admin-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/" class="active">项目管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/event-create.jsp">创建项目</a></li>
            </ul>
        </nav>
        <% } %>
        
        <div class="content">
            <div class="page-header">
                <h2>所有项目</h2>
                <% if (user != null && "admin".equals(user.getUserType())) { %>
                    <a href="${pageContext.request.contextPath}/admin/event-create.jsp" class="btn btn-primary">+ 创建新项目</a>
                <% } %>
            </div>
            
            <% if (events == null || events.isEmpty()) { %>
                <div class="empty-state">
                    <p>暂无项目，请先创建项目。</p>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>项目名称</th>
                            <th>类型</th>
                            <th>日期</th>
                            <th>时间</th>
                            <th>地点</th>
                            <th>状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Event event : events) { 
                            int eventId = event.getEventId();
                            boolean isRegisteredAthlete = registeredAsAthlete != null && registeredAsAthlete.contains(eventId);
                            boolean isRegisteredReferee = registeredAsReferee != null && registeredAsReferee.contains(eventId);
                            boolean isRegisteredVolunteer = registeredAsVolunteer != null && registeredAsVolunteer.contains(eventId);
                        %>
                        <tr>
                            <td><%= event.getEventName() %></td>
                            <td>
                                <% if ("individual".equals(event.getEventType())) { %>
                                    <span class="badge badge-blue">个人项目</span>
                                <% } else { %>
                                    <span class="badge badge-green">团体项目</span>
                                <% } %>
                            </td>
                            <td><%= event.getEventDate() %></td>
                            <td><%= event.getEventTime() %></td>
                            <td><%= event.getLocation() %></td>
                            <td>
                                <% 
                                    String status = event.getStatus();
                                    String statusClass = "";
                                    String statusText = "";
                                    if ("upcoming".equals(status)) {
                                        statusClass = "badge-info";
                                        statusText = "即将开始";
                                    } else if ("ongoing".equals(status)) {
                                        statusClass = "badge-warning";
                                        statusText = "进行中";
                                    } else if ("completed".equals(status)) {
                                        statusClass = "badge-success";
                                        statusText = "已完成";
                                    } else {
                                        statusClass = "badge-danger";
                                        statusText = "已取消";
                                    }
                                %>
                                <span class="badge <%= statusClass %>"><%= statusText %></span>
                            </td>
                            <td class="action-buttons">
                                <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" class="btn btn-small btn-secondary">查看详情</a>
                                <% if (user != null) { %>
                                    <% if ("admin".equals(user.getUserType())) { %>
                                        <a href="${pageContext.request.contextPath}/event/edit?id=<%= event.getEventId() %>" class="btn btn-small">编辑</a>
                                    <% } else if ("upcoming".equals(status)) { %>
                                        <!-- 运动员报名按钮 -->
                                        <% if (isRegisteredAthlete) { %>
                                            <button class="btn btn-small btn-registered" disabled>✓ 已报名运动员</button>
                                        <% } else { %>
                                            <a href="${pageContext.request.contextPath}/athlete/register?eventId=<%= event.getEventId() %>" class="btn btn-small btn-primary">报名运动员</a>
                                        <% } %>
                                        
                                        <!-- 裁判员报名按钮 -->
                                        <% if (isRegisteredReferee) { %>
                                            <button class="btn btn-small btn-registered" disabled>✓ 已报名裁判</button>
                                        <% } else { %>
                                            <a href="${pageContext.request.contextPath}/referee/register?eventId=<%= event.getEventId() %>" class="btn btn-small btn-primary">报名裁判员</a>
                                        <% } %>
                                        
                                        <!-- 志愿者报名按钮 -->
                                        <% if (isRegisteredVolunteer) { %>
                                            <button class="btn btn-small btn-registered" disabled>✓ 已报名志愿者</button>
                                        <% } else { %>
                                            <a href="${pageContext.request.contextPath}/volunteer/register?eventId=<%= event.getEventId() %>" class="btn btn-small btn-primary">报名志愿者</a>
                                        <% } %>
                                    <% } %>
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
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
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
        }
        
        .badge-blue {
            background-color: #3498db;
            color: white;
        }
        
        .badge-green {
            background-color: #27ae60;
            color: white;
        }
        
        .badge-info {
            background-color: #3498db;
            color: white;
        }
        
        .badge-warning {
            background-color: #f39c12;
            color: white;
        }
        
        .badge-success {
            background-color: #27ae60;
            color: white;
        }
        
        .badge-danger {
            background-color: #e74c3c;
            color: white;
        }
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
        }
        
        .action-buttons {
            white-space: nowrap;
        }
        
        .action-buttons .btn {
            margin: 2px;
        }
        
        .btn-registered {
            background-color: #95a5a6 !important;
            cursor: not-allowed !important;
            opacity: 0.7;
        }
        
        .btn-registered:hover {
            background-color: #95a5a6 !important;
            transform: none !important;
        }
    </style>
</body>
</html>
