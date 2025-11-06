<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.AthleteRegistration" %>
<%@ page import="com.haut.sports.entity.Event" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    com.haut.sports.entity.User user = (com.haut.sports.entity.User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<AthleteRegistration> registrations = (List<AthleteRegistration>) request.getAttribute("registrations");
    Map<Integer, Event> eventMap = (Map<Integer, Event>) request.getAttribute("eventMap");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的报名 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>我的报名</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <% if ("student".equals(user.getUserType())) { %>
                    <a href="${pageContext.request.contextPath}/student/dashboard.jsp" class="btn btn-small">控制台</a>
                <% } else if ("teacher".equals(user.getUserType())) { %>
                    <a href="${pageContext.request.contextPath}/teacher/dashboard.jsp" class="btn btn-small">控制台</a>
                <% } %>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <div class="content">
            <div class="page-header">
                <h2>我的报名记录</h2>
                <a href="${pageContext.request.contextPath}/event/" class="btn btn-primary">浏览所有项目</a>
            </div>
            
            <% if (registrations == null || registrations.isEmpty()) { %>
                <div class="empty-state">
                    <p>您还没有报名任何项目。</p>
                    <a href="${pageContext.request.contextPath}/event/" class="btn btn-primary">立即报名</a>
                </div>
            <% } else { %>
                <div class="registrations-list">
                    <% for (AthleteRegistration reg : registrations) { 
                        Event event = eventMap.get(reg.getEventId());
                        if (event == null) continue;
                    %>
                    <div class="registration-card">
                        <div class="card-header">
                            <h3><%= event.getEventName() %></h3>
                            <span class="status-badge status-<%= reg.getStatus() %>">
                                <% 
                                    String statusText = "";
                                    switch(reg.getStatus()) {
                                        case "pending": statusText = "待审核"; break;
                                        case "approved": statusText = "已通过"; break;
                                        case "rejected": statusText = "已拒绝"; break;
                                        case "cancelled": statusText = "已取消"; break;
                                        default: statusText = reg.getStatus();
                                    }
                                %>
                                <%= statusText %>
                            </span>
                        </div>
                        
                        <div class="card-body">
                            <div class="info-row">
                                <div class="info-item">
                                    <label>项目类型：</label>
                                    <span>
                                        <% if ("individual".equals(event.getEventType())) { %>
                                            个人项目
                                        <% } else { %>
                                            团体项目
                                        <% } %>
                                    </span>
                                </div>
                                <% if ("team".equals(event.getEventType()) && reg.getTeamName() != null) { %>
                                <div class="info-item">
                                    <label>团队名称：</label>
                                    <span><%= reg.getTeamName() %></span>
                                </div>
                                <% } %>
                            </div>
                            
                            <div class="info-row">
                                <div class="info-item">
                                    <label>比赛时间：</label>
                                    <span><%= event.getEventDate() %> <%= event.getEventTime() %></span>
                                </div>
                                <div class="info-item">
                                    <label>比赛地点：</label>
                                    <span><%= event.getLocation() %></span>
                                </div>
                            </div>
                            
                            <div class="info-row">
                                <div class="info-item">
                                    <label>报名时间：</label>
                                    <span><%= reg.getCreatedAt() %></span>
                                </div>
                                <div class="info-item">
                                    <label>紧急联系人：</label>
                                    <span><%= reg.getEmergencyContact() %> (<%= reg.getEmergencyPhone() %>)</span>
                                </div>
                            </div>
                            
                            <% if (reg.getRemarks() != null && !reg.getRemarks().isEmpty()) { %>
                            <div class="info-row full-width">
                                <div class="info-item">
                                    <label>备注：</label>
                                    <span><%= reg.getRemarks() %></span>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        
                        <div class="card-footer">
                            <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" 
                               class="btn btn-small">查看项目详情</a>
                            <% if ("pending".equals(reg.getStatus())) { %>
                                <button onclick="cancelRegistration(<%= reg.getRegistrationId() %>)" 
                                        class="btn btn-small btn-danger">取消报名</button>
                            <% } %>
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
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
        }
        
        .empty-state p {
            font-size: 16px;
            margin-bottom: 20px;
        }
        
        .registrations-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .registration-card {
            border: 1px solid #ecf0f1;
            border-radius: 5px;
            overflow: hidden;
        }
        
        .card-header {
            background-color: #f8f9fa;
            padding: 15px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #ecf0f1;
        }
        
        .card-header h3 {
            margin: 0;
            color: #2c3e50;
            font-size: 18px;
        }
        
        .status-badge {
            padding: 5px 12px;
            border-radius: 3px;
            font-size: 12px;
            font-weight: bold;
        }
        
        .status-pending {
            background-color: #f39c12;
            color: white;
        }
        
        .status-approved {
            background-color: #27ae60;
            color: white;
        }
        
        .status-rejected {
            background-color: #e74c3c;
            color: white;
        }
        
        .status-cancelled {
            background-color: #95a5a6;
            color: white;
        }
        
        .card-body {
            padding: 20px;
        }
        
        .info-row {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 15px;
            margin-bottom: 15px;
        }
        
        .info-row.full-width {
            grid-template-columns: 1fr;
        }
        
        .info-item {
            display: flex;
            gap: 10px;
        }
        
        .info-item label {
            font-weight: bold;
            color: #7f8c8d;
            min-width: 100px;
        }
        
        .info-item span {
            color: #2c3e50;
        }
        
        .card-footer {
            padding: 15px 20px;
            background-color: #f8f9fa;
            border-top: 1px solid #ecf0f1;
            display: flex;
            gap: 10px;
        }
        
        .btn-danger {
            background-color: #e74c3c;
        }
        
        .btn-danger:hover {
            background-color: #c0392b;
        }
    </style>
    
    <script>
        function cancelRegistration(registrationId) {
            if (confirm('确定要取消此报名吗？')) {
                fetch('${pageContext.request.contextPath}/athlete/cancel?id=' + registrationId, {
                    method: 'POST'
                }).then(response => {
                    if (response.ok) {
                        alert('取消报名成功！');
                        location.reload();
                    } else {
                        alert('取消报名失败，请重试。');
                    }
                }).catch(error => {
                    alert('取消报名失败：' + error);
                });
            }
        }
    </script>
</body>
</html>
