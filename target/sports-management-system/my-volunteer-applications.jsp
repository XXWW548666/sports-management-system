<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.Volunteer" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Volunteer> volunteers = (List<Volunteer>) request.getAttribute("volunteers");
    String success = request.getParameter("success");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的志愿者申请 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>我的志愿者申请</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/<%= user.getUserType() %>/dashboard.jsp" class="btn btn-small">返回控制台</a>
                <a href="${pageContext.request.contextPath}/volunteer/" class="btn btn-small">继续报名</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <div class="content">
            <% if ("true".equals(success)) { %>
                <div class="alert alert-success">报名成功！请等待管理员审核并分配任务。</div>
            <% } %>
            
            <h2>我的申请记录</h2>
            
            <% if (volunteers == null || volunteers.isEmpty()) { %>
                <div class="empty-state">
                    <p>您还没有报名任何志愿者职位</p>
                    <a href="${pageContext.request.contextPath}/volunteer/" class="btn btn-primary">去报名</a>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>项目名称</th>
                            <th>报名时间</th>
                            <th>审核状态</th>
                            <th>分配任务</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Volunteer vol : volunteers) { %>
                        <tr>
                            <td><%= vol.getEventName() %></td>
                            <td><%= vol.getRegistrationTime() %></td>
                            <td>
                                <% 
                                    String status = vol.getStatus();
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
                            <td><%= vol.getAssignedTask() != null ? vol.getAssignedTask() : "待分配" %></td>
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
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
        }
        
        .empty-state .btn {
            margin-top: 20px;
        }
        
        .alert {
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        
        .alert-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
    </style>
</body>
</html>
