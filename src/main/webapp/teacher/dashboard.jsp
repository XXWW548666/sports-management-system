<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.dao.AthleteRegistrationDAO" %>
<%@ page import="com.haut.sports.dao.RefereeDAO" %>
<%@ page import="com.haut.sports.dao.VolunteerDAO" %>
<%@ page import="com.haut.sports.entity.AthleteRegistration" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"teacher".equals(user.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    // 查询统计数据
    AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();
    RefereeDAO refereeDAO = new RefereeDAO();
    VolunteerDAO volunteerDAO = new VolunteerDAO();
    
    int userId = user.getUserId();
    
    // 获取报名数据
    List<AthleteRegistration> athleteRegistrations = athleteDAO.getRegistrationsByUser(userId);
    int refereeCount = refereeDAO.getRefereesByUserId(userId).size();
    int volunteerCount = volunteerDAO.getVolunteersByUserId(userId).size();
    
    // 总报名数
    int totalRegistrations = athleteRegistrations.size() + refereeCount + volunteerCount;
    
    // 已完成项目（状态为approved的运动员项目）
    int completedProjects = 0;
    for (AthleteRegistration reg : athleteRegistrations) {
        if ("approved".equals(reg.getStatus())) {
            completedProjects++;
        }
    }
    
    // 获得奖牌（只统计已有排名且排名前3的项目）
    int medals = 0;
    for (AthleteRegistration reg : athleteRegistrations) {
        if ("approved".equals(reg.getStatus()) && reg.getRanking() != null && reg.getRanking() <= 3) {
            medals++;
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>教师控制台 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>教师控制台</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <span class="badge"><%= user.getDepartment() %></span>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <nav class="teacher-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/teacher/dashboard.jsp" class="active">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/">浏览项目</a></li>
                <li><a href="${pageContext.request.contextPath}/athlete/register">运动员报名</a></li>
                <li><a href="${pageContext.request.contextPath}/referee/">裁判员报名</a></li>
                <li><a href="${pageContext.request.contextPath}/volunteer/">志愿者报名</a></li>
                <li><a href="${pageContext.request.contextPath}/my-applications">我的报名</a></li>
                <li><a href="${pageContext.request.contextPath}/referee-score">📝 裁判打分</a></li>
            </ul>
        </nav>
        
        <div class="dashboard">
            <h2>教师信息</h2>
            
            <div class="user-details">
                <p><strong>姓名：</strong><%= user.getRealName() %></p>
                <p><strong>学院：</strong><%= user.getDepartment() %></p>
                <p><strong>联系电话：</strong><%= user.getPhone() != null ? user.getPhone() : "未设置" %></p>
                <p><strong>邮箱：</strong><%= user.getEmail() != null ? user.getEmail() : "未设置" %></p>
            </div>
            
            <div class="my-stats">
                <h3>我的统计</h3>
                <div class="stats">
                    <div class="stat-box">
                        <h4>已报名项目</h4>
                        <p class="stat-number"><%= totalRegistrations %></p>
                    </div>
                    
                    <div class="stat-box">
                        <h4>已批准参赛</h4>
                        <p class="stat-number"><%= completedProjects %></p>
                    </div>
                    
                    <div class="stat-box">
                        <h4>获得奖牌</h4>
                        <p class="stat-number"><%= medals %></p>
                    </div>
                </div>
            </div>
            
            <div class="my-events">
                <h3>我的参赛记录</h3>
                
                <% if (athleteRegistrations.isEmpty() && refereeCount == 0 && volunteerCount == 0) { %>
                    <p class="empty-message">您还没有报名任何项目，<a href="${pageContext.request.contextPath}/event/">立即浏览项目</a></p>
                <% } else { %>
                    
                    <% if (!athleteRegistrations.isEmpty()) { %>
                    <div class="event-section">
                        <h4>🏃 运动员项目</h4>
                        <ul class="event-list">
                            <% for (AthleteRegistration reg : athleteRegistrations) { 
                                String statusClass = "";
                                String statusText = "";
                                String statusIcon = "";
                                
                                if ("pending".equals(reg.getStatus())) {
                                    statusClass = "status-pending";
                                    statusText = "待审核";
                                    statusIcon = "⏳";
                                } else if ("approved".equals(reg.getStatus())) {
                                    statusClass = "status-approved";
                                    statusIcon = "✅";
                                    if (reg.getScore() != null) {
                                        statusText = "已完成 - 成绩：" + reg.getScore();
                                        if (reg.getRanking() != null) {
                                            statusText += " | 排名：第" + reg.getRanking() + "名";
                                            if (reg.getRanking() <= 3) {
                                                statusIcon = reg.getRanking() == 1 ? "🥇" : (reg.getRanking() == 2 ? "🥈" : "🥉");
                                            }
                                        }
                                    } else {
                                        statusText = "已批准，等待比赛";
                                    }
                                } else if ("rejected".equals(reg.getStatus())) {
                                    statusClass = "status-rejected";
                                    statusText = "未通过";
                                    statusIcon = "❌";
                                }
                            %>
                            <li class="<%= statusClass %>">
                                <span class="event-icon"><%= statusIcon %></span>
                                <span class="event-name"><strong><%= reg.getEventName() != null ? reg.getEventName() : "未知项目" %></strong></span>
                                <span class="event-status"><%= statusText %></span>
                                <% if (reg.getTeamName() != null && !reg.getTeamName().trim().isEmpty()) { %>
                                    <span class="event-team">团队：<%= reg.getTeamName() %></span>
                                <% } %>
                            </li>
                            <% } %>
                        </ul>
                    </div>
                    <% } %>
                    
                    <% if (refereeCount > 0) { %>
                    <div class="event-section">
                        <h4>👨‍⚖️ 裁判员项目</h4>
                        <p class="event-count">已报名 <%= refereeCount %> 个项目，<a href="${pageContext.request.contextPath}/my-applications">查看详情</a></p>
                    </div>
                    <% } %>
                    
                    <% if (volunteerCount > 0) { %>
                    <div class="event-section">
                        <h4>🤝 志愿者项目</h4>
                        <p class="event-count">已报名 <%= volunteerCount %> 个项目，<a href="${pageContext.request.contextPath}/my-applications">查看详情</a></p>
                    </div>
                    <% } %>
                    
                <% } %>
            </div>
        </div>
    </div>
    
    <style>
        .my-events {
            margin-top: 30px;
        }
        
        .my-events h3 {
            color: #333;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #667eea;
        }
        
        .empty-message {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .empty-message a {
            color: #667eea;
            text-decoration: none;
            font-weight: bold;
        }
        
        .event-section {
            margin-bottom: 25px;
            padding: 20px;
            background: #f8f9fa;
            border-radius: 8px;
        }
        
        .event-section h4 {
            color: #555;
            margin-bottom: 15px;
        }
        
        .event-list {
            list-style: none;
            padding: 0;
        }
        
        .event-list li {
            padding: 12px 15px;
            margin-bottom: 10px;
            background: white;
            border-radius: 5px;
            border-left: 4px solid #ddd;
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        
        .event-list li.status-pending {
            border-left-color: #ffc107;
        }
        
        .event-list li.status-approved {
            border-left-color: #28a745;
        }
        
        .event-list li.status-rejected {
            border-left-color: #dc3545;
        }
        
        .event-icon {
            font-size: 20px;
        }
        
        .event-name {
            flex: 1;
            min-width: 150px;
        }
        
        .event-status {
            color: #666;
            font-size: 14px;
        }
        
        .event-team {
            color: #888;
            font-size: 13px;
        }
        
        .event-count {
            color: #666;
            margin: 10px 0;
        }
        
        .event-count a {
            color: #667eea;
            text-decoration: none;
        }
        
        .event-count a:hover {
            text-decoration: underline;
        }
    </style>
</body>
</html>
