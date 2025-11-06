<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.Referee" %>
<%@ page import="com.haut.sports.entity.Volunteer" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Referee> referees = (List<Referee>) request.getAttribute("referees");
    List<Volunteer> volunteers = (List<Volunteer>) request.getAttribute("volunteers");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>申请审核 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>裁判与志愿者申请审核</h1>
            <div class="user-info">
                <span>管理员：<%= currentUser.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="btn btn-small">返回控制台</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <nav class="admin-nav">
            <ul>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp">控制台首页</a></li>
                <li><a href="${pageContext.request.contextPath}/event/">项目管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/registrations">报名管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/users">用户管理</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/applications/" class="active">申请审核</a></li>
            </ul>
        </nav>
        
        <div class="content">
            <!-- 裁判申请 -->
            <section class="section">
                <div class="section-header">
                    <h2>裁判员申请</h2>
                    <a href="${pageContext.request.contextPath}/admin/applications/referees" class="btn btn-small">查看全部</a>
                </div>
                
                <% if (referees == null || referees.isEmpty()) { %>
                    <p class="empty-text">暂无裁判申请</p>
                <% } else { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>申请人</th>
                                <th>用户类型</th>
                                <th>项目名称</th>
                                <th>申请时间</th>
                                <th>状态</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            int count = 0;
                            for (Referee ref : referees) { 
                                if (count >= 10) break; // 只显示前10条
                                count++;
                            %>
                            <tr>
                                <td><%= ref.getRealName() %></td>
                                <td>
                                    <span class="badge <%= "teacher".equals(ref.getUserType()) ? "badge-green" : "badge-blue" %>">
                                        <%= "teacher".equals(ref.getUserType()) ? "教师" : "学生" %>
                                    </span>
                                </td>
                                <td><%= ref.getEventName() %></td>
                                <td><%= ref.getRegistrationTime() %></td>
                                <td>
                                    <% 
                                        String status = ref.getStatus();
                                        String statusBadge = "";
                                        String statusText = "";
                                        if ("pending".equals(status)) {
                                            statusBadge = "badge-warning";
                                            statusText = "待审核";
                                        } else if ("approved".equals(status)) {
                                            statusBadge = "badge-success";
                                            statusText = "已批准";
                                        } else {
                                            statusBadge = "badge-danger";
                                            statusText = "已拒绝";
                                        }
                                    %>
                                    <span class="badge <%= statusBadge %>"><%= statusText %></span>
                                </td>
                                <td>
                                    <% if ("pending".equals(status)) { %>
                                        <form method="post" action="${pageContext.request.contextPath}/admin/applications/approve-referee" style="display: inline;">
                                            <input type="hidden" name="refereeId" value="<%= ref.getRefereeId() %>">
                                            <button type="submit" name="status" value="approved" class="btn-small btn-success">批准</button>
                                            <button type="submit" name="status" value="rejected" class="btn-small btn-danger">拒绝</button>
                                        </form>
                                    <% } else { %>
                                        <span class="text-muted">已处理</span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </section>
            
            <hr>
            
            <!-- 志愿者申请 -->
            <section class="section">
                <div class="section-header">
                    <h2>志愿者申请</h2>
                    <a href="${pageContext.request.contextPath}/admin/applications/volunteers" class="btn btn-small">查看全部</a>
                </div>
                
                <% if (volunteers == null || volunteers.isEmpty()) { %>
                    <p class="empty-text">暂无志愿者申请</p>
                <% } else { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>申请人</th>
                                <th>用户类型</th>
                                <th>项目名称</th>
                                <th>申请时间</th>
                                <th>状态</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            int vcount = 0;
                            for (Volunteer vol : volunteers) { 
                                if (vcount >= 10) break; // 只显示前10条
                                vcount++;
                            %>
                            <tr>
                                <td><%= vol.getRealName() %></td>
                                <td>
                                    <span class="badge <%= "teacher".equals(vol.getUserType()) ? "badge-green" : "badge-blue" %>">
                                        <%= "teacher".equals(vol.getUserType()) ? "教师" : "学生" %>
                                    </span>
                                </td>
                                <td><%= vol.getEventName() %></td>
                                <td><%= vol.getRegistrationTime() %></td>
                                <td>
                                    <% 
                                        String vstatus = vol.getStatus();
                                        String vstatusBadge = "";
                                        String vstatusText = "";
                                        if ("pending".equals(vstatus)) {
                                            vstatusBadge = "badge-warning";
                                            vstatusText = "待审核";
                                        } else if ("approved".equals(vstatus)) {
                                            vstatusBadge = "badge-success";
                                            vstatusText = "已批准";
                                        } else {
                                            vstatusBadge = "badge-danger";
                                            vstatusText = "已拒绝";
                                        }
                                    %>
                                    <span class="badge <%= vstatusBadge %>"><%= vstatusText %></span>
                                </td>
                                <td>
                                    <% if ("pending".equals(vstatus)) { %>
                                        <a href="${pageContext.request.contextPath}/admin/applications/volunteers?edit=<%= vol.getVolunteerId() %>" class="btn-small btn-primary">审核</a>
                                    <% } else { %>
                                        <span class="text-muted">已处理</span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </section>
        </div>
    </div>
    
    <style>
        .content {
            background-color: #fff;
            padding: 30px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        .section {
            margin-bottom: 40px;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .section-header h2 {
            margin: 0;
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
            color: white;
        }
        
        .badge-warning {
            background-color: #f39c12;
        }
        
        .badge-success {
            background-color: #27ae60;
        }
        
        .badge-danger {
            background-color: #e74c3c;
        }
        
        .badge-blue {
            background-color: #3498db;
        }
        
        .badge-green {
            background-color: #27ae60;
        }
        
        .btn-small {
            padding: 6px 12px;
            font-size: 14px;
            margin: 0 2px;
        }
        
        .btn-success {
            background-color: #27ae60;
            color: white;
            border: none;
            cursor: pointer;
        }
        
        .btn-success:hover {
            background-color: #229954;
        }
        
        .btn-danger {
            background-color: #e74c3c;
            color: white;
            border: none;
            cursor: pointer;
        }
        
        .btn-danger:hover {
            background-color: #c0392b;
        }
        
        .btn-primary {
            background-color: #3498db;
            color: white;
        }
        
        .text-muted {
            color: #95a5a6;
        }
        
        .empty-text {
            text-align: center;
            padding: 30px;
            color: #7f8c8d;
        }
        
        hr {
            border: none;
            border-top: 2px solid #ecf0f1;
            margin: 40px 0;
        }
    </style>
</body>
</html>
