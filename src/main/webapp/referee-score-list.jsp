<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.haut.sports.entity.Referee" %>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.Event" %>
<%@ page import="com.haut.sports.dao.EventDAO" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>裁判打分 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        @SuppressWarnings("unchecked")
        List<Referee> referees = (List<Referee>) request.getAttribute("referees");
        EventDAO eventDAO = new EventDAO();
    %>
    
    <div class="navbar">
        <div class="nav-content">
            <h1>河南工业大学运动会管理系统</h1>
            <div class="nav-links">
                <%
                    String returnUrl = "";
                    if ("teacher".equals(currentUser.getUserType())) {
                        returnUrl = request.getContextPath() + "/teacher/dashboard.jsp";
                    } else if ("student".equals(currentUser.getUserType())) {
                        returnUrl = request.getContextPath() + "/student/dashboard.jsp";
                    }
                %>
                <a href="<%= returnUrl %>" class="btn-back">← 返回上一级</a>
            </div>
        </div>
    </div>
    
    <div class="container">
        <div class="content">
            <h2>我负责的比赛项目</h2>
            <p style="color: #666; margin-bottom: 20px;">以下是您作为裁判负责的所有已批准项目，点击"去打分"进入评分页面</p>
            
            <% if (referees == null || referees.isEmpty()) { %>
                <div class="empty-state">
                    <p>😊 您暂时没有负责的比赛项目</p>
                    <p style="color: #999; font-size: 14px;">可以前往<a href="${pageContext.request.contextPath}/events" style="color: #3498db;">项目列表</a>报名成为裁判</p>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>项目名称</th>
                            <th>比赛时间</th>
                            <th>比赛地点</th>
                            <th>申请时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Referee ref : referees) { 
                            Event event = eventDAO.getEventById(ref.getEventId());
                        %>
                        <tr>
                            <td><%= ref.getEventName() %></td>
                            <td>
                                <%= event != null && event.getEventDate() != null ? event.getEventDate() : "待定" %> 
                                <%= event != null && event.getEventTime() != null ? event.getEventTime() : "" %>
                            </td>
                            <td><%= event != null && event.getLocation() != null ? event.getLocation() : "待定" %></td>
                            <td><%= ref.getRegistrationTime() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(ref.getRegistrationTime()) : "-" %></td>
                            <td>
                                <a href="${pageContext.request.contextPath}/referee-score?action=score&eventId=<%= ref.getEventId() %>" 
                                   class="btn btn-primary">📝 去打分</a>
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
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #7f8c8d;
        }
        
        .empty-state p:first-child {
            font-size: 24px;
            margin-bottom: 15px;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        
        .data-table th,
        .data-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ecf0f1;
        }
        
        .data-table th {
            background-color: #34495e;
            color: white;
            font-weight: bold;
        }
        
        .data-table tr:hover {
            background-color: #f8f9fa;
        }
        
        .btn-primary {
            background-color: #3498db;
            color: white;
            padding: 8px 16px;
            text-decoration: none;
            border-radius: 4px;
            display: inline-block;
            font-size: 14px;
        }
        
        .btn-primary:hover {
            background-color: #2980b9;
        }
    </style>
</body>
</html>
