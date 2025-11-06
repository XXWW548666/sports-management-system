<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.AthleteRegistration" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    List<AthleteRegistration> registrations = (List<AthleteRegistration>) request.getAttribute("registrations");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>报名管理 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>报名管理</h1>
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
                <li><a href="${pageContext.request.contextPath}/admin/registrations" class="active">报名管理</a></li>
            </ul>
        </nav>
        
        <div class="content">
            <div class="page-header">
                <h2>所有报名记录</h2>
            </div>
            
            <% if (registrations == null || registrations.isEmpty()) { %>
                <div class="empty-state">
                    <p>暂无报名记录。</p>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>报名ID</th>
                            <th>项目ID</th>
                            <th>用户ID</th>
                            <th>团队名称</th>
                            <th>紧急联系人</th>
                            <th>联系电话</th>
                            <th>状态</th>
                            <th>报名时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (AthleteRegistration reg : registrations) { %>
                        <tr>
                            <td><%= reg.getRegistrationId() %></td>
                            <td><%= reg.getEventId() %></td>
                            <td><%= reg.getUserId() %></td>
                            <td><%= reg.getTeamName() != null ? reg.getTeamName() : "-" %></td>
                            <td><%= reg.getEmergencyContact() %></td>
                            <td><%= reg.getEmergencyPhone() %></td>
                            <td>
                                <% 
                                    String status = reg.getStatus();
                                    String badge = "";
                                    String text = "";
                                    if ("pending".equals(status)) {
                                        badge = "badge-warning";
                                        text = "待审核";
                                    } else if ("approved".equals(status)) {
                                        badge = "badge-success";
                                        text = "已通过";
                                    } else if ("rejected".equals(status)) {
                                        badge = "badge-danger";
                                        text = "已拒绝";
                                    } else {
                                        badge = "badge-secondary";
                                        text = "已取消";
                                    }
                                %>
                                <span class="badge <%= badge %>"><%= text %></span>
                            </td>
                            <td><%= reg.getCreatedAt() %></td>
                            <td>
                                <% if ("pending".equals(status)) { %>
                                    <button onclick="approveRegistration(<%= reg.getRegistrationId() %>)" 
                                            class="btn btn-small btn-success">通过</button>
                                    <button onclick="rejectRegistration(<%= reg.getRegistrationId() %>)" 
                                            class="btn btn-small btn-danger">拒绝</button>
                                <% } else if ("approved".equals(status)) { %>
                                    <button onclick="cancelRegistration(<%= reg.getRegistrationId() %>, 'pending')" 
                                            class="btn btn-small btn-warning">取消批准</button>
                                    <button onclick="rejectRegistration(<%= reg.getRegistrationId() %>)" 
                                            class="btn btn-small btn-danger">拒绝</button>
                                <% } else if ("rejected".equals(status)) { %>
                                    <button onclick="approveRegistration(<%= reg.getRegistrationId() %>)" 
                                            class="btn btn-small btn-success">批准</button>
                                    <button onclick="cancelRegistration(<%= reg.getRegistrationId() %>, 'pending')" 
                                            class="btn btn-small btn-warning">恢复待审核</button>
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
            margin-bottom: 30px;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }
        
        .data-table th,
        .data-table td {
            padding: 10px;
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
        
        .badge-secondary {
            background-color: #95a5a6;
        }
        
        .btn-success {
            background-color: #27ae60;
        }
        
        .btn-success:hover {
            background-color: #229954;
        }
        
        .empty-state {
            text-align: center;
            padding: 50px;
            color: #7f8c8d;
        }
    </style>
    
    <script>
        function approveRegistration(id) {
            if (confirm('确定通过此报名申请吗？')) {
                fetch('${pageContext.request.contextPath}/admin/approve-registration?id=' + id, {
                    method: 'POST'
                }).then(response => {
                    if (response.ok) {
                        alert('审核通过！');
                        location.reload();
                    } else {
                        alert('操作失败，请重试。');
                    }
                });
            }
        }
        
        function rejectRegistration(id) {
            if (confirm('确定拒绝此报名申请吗？')) {
                fetch('${pageContext.request.contextPath}/admin/reject-registration?id=' + id, {
                    method: 'POST'
                }).then(response => {
                    if (response.ok) {
                        alert('已拒绝！');
                        location.reload();
                    } else {
                        alert('操作失败，请重试。');
                    }
                });
            }
        }
        
        function cancelRegistration(id, targetStatus) {
            const message = targetStatus === 'pending' ? '确定要恢复为待审核状态吗？' : '确定要取消批准吗？';
            if (confirm(message)) {
                const url = targetStatus === 'pending' 
                    ? '${pageContext.request.contextPath}/admin/cancel-registration?id=' + id
                    : '${pageContext.request.contextPath}/admin/reject-registration?id=' + id;
                    
                fetch(url, {
                    method: 'POST'
                }).then(response => {
                    if (response.ok) {
                        alert('操作成功！');
                        location.reload();
                    } else {
                        alert('操作失败，请重试。');
                    }
                });
            }
        }
    </script>
</body>
</html>
