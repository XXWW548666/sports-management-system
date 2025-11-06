<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.Event" %>
<%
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
    <title><%= event.getEventName() %> - 项目详情</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>项目详情</h1>
            <div class="user-info">
                <%
                    com.haut.sports.entity.User user = (com.haut.sports.entity.User) session.getAttribute("user");
                    if (user != null) {
                %>
                    <span>欢迎，<%= user.getRealName() %></span>
                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-small">登录</a>
                <% } %>
            </div>
        </header>
        
        <div class="content">
            <div class="action-bar">
                <a href="${pageContext.request.contextPath}/event/" class="btn">← 返回列表</a>
                <div>
                    <% if (user != null && "admin".equals(user.getUserType())) { %>
                        <a href="${pageContext.request.contextPath}/event/edit?id=<%= event.getEventId() %>" class="btn btn-primary">编辑项目</a>
                        <button onclick="deleteEvent(<%= event.getEventId() %>)" class="btn btn-danger">删除项目</button>
                    <% } else if (user != null && "upcoming".equals(event.getStatus())) { %>
                        <a href="${pageContext.request.contextPath}/athlete/register?eventId=<%= event.getEventId() %>" class="btn btn-primary">报名参加</a>
                    <% } %>
                </div>
            </div>
            
            <div class="event-detail">
                <h2><%= event.getEventName() %></h2>
                
                <div class="detail-section">
                    <h3>基本信息</h3>
                    <div class="info-grid">
                        <div class="info-item">
                            <label>项目类型：</label>
                            <span>
                                <% if ("individual".equals(event.getEventType())) { %>
                                    <span class="badge badge-blue">个人项目</span>
                                <% } else { %>
                                    <span class="badge badge-green">团体项目</span>
                                <% } %>
                            </span>
                        </div>
                        
                        <div class="info-item">
                            <label>比赛日期：</label>
                            <span><%= event.getEventDate() %></span>
                        </div>
                        
                        <div class="info-item">
                            <label>比赛时间：</label>
                            <span><%= event.getEventTime() %></span>
                        </div>
                        
                        <div class="info-item">
                            <label>比赛地点：</label>
                            <span><%= event.getLocation() %></span>
                        </div>
                        
                        <div class="info-item">
                            <label>参赛人数限制：</label>
                            <span><%= event.getMaxParticipants() %> 人</span>
                        </div>
                        
                        <div class="info-item">
                            <label>性别限制：</label>
                            <span>
                                <% 
                                    String genderLimit = event.getGenderLimit();
                                    if ("male".equals(genderLimit)) {
                                        out.print("仅限男生");
                                    } else if ("female".equals(genderLimit)) {
                                        out.print("仅限女生");
                                    } else {
                                        out.print("不限");
                                    }
                                %>
                            </span>
                        </div>
                        
                        <div class="info-item">
                            <label>参赛对象：</label>
                            <span>
                                <% 
                                    String participantType = event.getParticipantType();
                                    if ("student".equals(participantType)) {
                                        out.print("学生");
                                    } else if ("teacher".equals(participantType)) {
                                        out.print("教师");
                                    } else {
                                        out.print("所有人");
                                    }
                                %>
                            </span>
                        </div>
                        
                        <div class="info-item">
                            <label>项目状态：</label>
                            <span>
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
                            </span>
                        </div>
                    </div>
                </div>
                
                <div class="detail-section">
                    <h3>项目描述</h3>
                    <p class="description"><%= event.getDescription() != null ? event.getDescription() : "暂无描述" %></p>
                </div>
                
                <div class="detail-section">
                    <h3>比赛规则</h3>
                    <p class="rules"><%= event.getRules() != null ? event.getRules() : "暂无规则说明" %></p>
                </div>
            </div>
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
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #ecf0f1;
        }
        
        .event-detail h2 {
            color: #2c3e50;
            margin-bottom: 30px;
        }
        
        .detail-section {
            margin-bottom: 30px;
        }
        
        .detail-section h3 {
            color: #34495e;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 1px solid #ecf0f1;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }
        
        .info-item {
            display: flex;
            align-items: center;
        }
        
        .info-item label {
            font-weight: bold;
            color: #7f8c8d;
            min-width: 120px;
        }
        
        .info-item span {
            color: #2c3e50;
        }
        
        .description,
        .rules {
            line-height: 1.8;
            color: #34495e;
            white-space: pre-wrap;
            padding: 15px;
            background-color: #f8f9fa;
            border-radius: 4px;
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
        
        .btn-danger {
            background-color: #e74c3c;
        }
        
        .btn-danger:hover {
            background-color: #c0392b;
        }
    </style>
    
    <script>
        function deleteEvent(eventId) {
            if (confirm('确定要删除此项目吗？此操作不可恢复！')) {
                // 发送删除请求
                fetch('${pageContext.request.contextPath}/event/delete?id=' + eventId, {
                    method: 'POST'
                }).then(response => {
                    if (response.ok) {
                        alert('删除成功！');
                        window.location.href = '${pageContext.request.contextPath}/event/';
                    } else {
                        alert('删除失败，请重试。');
                    }
                }).catch(error => {
                    alert('删除失败：' + error);
                });
            }
        }
    </script>
</body>
</html>
