<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.dao.EventDAO" %>
<%@ page import="com.haut.sports.dao.AthleteRegistrationDAO" %>
<%@ page import="com.haut.sports.dao.RefereeDAO" %>
<%@ page import="com.haut.sports.dao.VolunteerDAO" %>
<%@ page import="com.haut.sports.dao.UserDAO" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    // 查询统计数据
    EventDAO eventDAO = new EventDAO();
    AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();
    RefereeDAO refereeDAO = new RefereeDAO();
    VolunteerDAO volunteerDAO = new VolunteerDAO();
    UserDAO userDAO = new UserDAO();
    
    int totalEvents = eventDAO.getAllEvents().size();
    int totalAthletes = athleteDAO.getAllRegistrations().size();
    int totalReferees = refereeDAO.getAllReferees().size();
    int totalVolunteers = volunteerDAO.getAllVolunteers().size();
    int totalRegistrations = totalAthletes + totalReferees + totalVolunteers;
    int totalUsers = userDAO.getAllUsers().size();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理员控制台 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>管理员控制台</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <nav class="admin-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="active">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/">项目管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/event-create.jsp">创建项目</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/registrations">报名管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/applications/">申请审核</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/users">用户管理</a></li>
            </ul>
        </nav>
        
        <div class="dashboard">
            <h2>系统概览</h2>
            
            <div class="stats">
                <div class="stat-box">
                    <h3>运动会项目</h3>
                    <p class="stat-number"><%= totalEvents %></p>
                    <a href="${pageContext.request.contextPath}/event/">查看详情</a>
                </div>
                
                <div class="stat-box">
                    <h3>报名人数</h3>
                    <p class="stat-number"><%= totalRegistrations %></p>
                    <a href="${pageContext.request.contextPath}/admin/registrations">查看详情</a>
                </div>
                
                <div class="stat-box">
                    <h3>系统用户</h3>
                    <p class="stat-number"><%= totalUsers %></p>
                    <a href="${pageContext.request.contextPath}/admin/users">查看详情</a>
                </div>
            </div>
            
            <div class="quick-actions">
                <h3>快捷操作</h3>
                <a href="${pageContext.request.contextPath}/admin/event-create.jsp" class="btn btn-primary">创建新项目</a>
                <a href="${pageContext.request.contextPath}/event/" class="btn btn-secondary">查看所有项目</a>
                <a href="${pageContext.request.contextPath}/admin/registrations" class="btn btn-secondary">查看报名情况</a>
                <a href="${pageContext.request.contextPath}/admin/applications/" class="btn btn-secondary">审核裁判/志愿者</a>
            </div>
        </div>
    </div>
</body>
</html>
