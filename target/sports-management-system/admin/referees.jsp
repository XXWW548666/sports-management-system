<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.Referee" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<Referee> referees = (List<Referee>) request.getAttribute("referees");
    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>裁判申请管理 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>裁判申请管理</h1>
            <div class="user-info">
                <span>管理员：<%= currentUser.getRealName() %></span>
                <a href="${pageContext.request.contextPath}/admin/applications/" class="btn btn-small">返回</a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <div class="content">
            <% if ("true".equals(success)) { %>
                <div class="alert alert-success">审核成功！</div>
            <% } else if ("true".equals(error)) { %>
                <div class="alert alert-danger">审核失败，请重试。</div>
            <% } %>
            
            <h2>所有裁判申请</h2>
            
            <% if (referees == null || referees.isEmpty()) { %>
                <div class="empty-state">
                    <p>暂无裁判申请</p>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>申请人</th>
                            <th>用户类型</th>
                            <th>项目名称</th>
                            <th>申请时间</th>
                            <th>状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Referee ref : referees) { %>
                        <tr>
                            <td><%= ref.getRefereeId() %></td>
                            <td><%= ref.getRealName() %> (<%= ref.getUserName() %>)</td>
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
                                <% } else if ("approved".equals(status)) { %>
                                    <form method="post" action="${pageContext.request.contextPath}/admin/applications/approve-referee" style="display: inline;">
                                        <input type="hidden" name="refereeId" value="<%= ref.getRefereeId() %>">
                                        <button type="submit" name="status" value="pending" class="btn-small btn-warning" onclick="return confirm('确定要取消批准吗？')">取消批准</button>
                                        <button type="submit" name="status" value="rejected" class="btn-small btn-danger" onclick="return confirm('确定要拒绝吗？')">拒绝</button>
                                    </form>
                                <% } else if ("rejected".equals(status)) { %>
                                    <form method="post" action="${pageContext.request.contextPath}/admin/applications/approve-referee" style="display: inline;">
                                        <input type="hidden" name="refereeId" value="<%= ref.getRefereeId() %>">
                                        <button type="submit" name="status" value="approved" class="btn-small btn-success">批准</button>
                                        <button type="submit" name="status" value="pending" class="btn-small btn-warning" onclick="return confirm('确定要恢复为待审核吗？')">恢复待审核</button>
                                    </form>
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
            border-radius: 4px;
        }
        
        .btn-success:hover {
            background-color: #229954;
        }
        
        .btn-danger {
            background-color: #e74c3c;
            color: white;
            border: none;
            cursor: pointer;
            border-radius: 4px;
        }
        
        .btn-danger:hover {
            background-color: #c0392b;
        }
        
        .text-muted {
            color: #95a5a6;
        }
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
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
        
        .alert-danger {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
    </style>
</body>
</html>
