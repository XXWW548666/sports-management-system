<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.User" %>
<%@ page import="com.haut.sports.entity.AthleteRegistration" %>
<%@ page import="com.haut.sports.entity.Referee" %>
<%@ page import="com.haut.sports.entity.Volunteer" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    @SuppressWarnings("unchecked")
    List<AthleteRegistration> athleteRegistrations = (List<AthleteRegistration>) request.getAttribute("athleteRegistrations");
    @SuppressWarnings("unchecked")
    List<Referee> refereeApplications = (List<Referee>) request.getAttribute("refereeApplications");
    @SuppressWarnings("unchecked")
    List<Volunteer> volunteerApplications = (List<Volunteer>) request.getAttribute("volunteerApplications");
    Integer totalCount = (Integer) request.getAttribute("totalCount");
    
    if (totalCount == null) totalCount = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的报名 - 河南工业大学运动会管理系统</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: "Microsoft YaHei", Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .header {
            background: white;
            padding: 20px 30px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .header h1 {
            color: #333;
            font-size: 24px;
        }
        
        .header .user-info {
            color: #666;
            font-size: 14px;
        }
        
        .summary {
            background: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .summary h2 {
            color: #333;
            margin-bottom: 15px;
            font-size: 18px;
        }
        
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
        }
        
        .summary-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 8px;
            text-align: center;
        }
        
        .summary-card.athlete {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        
        .summary-card.referee {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
        
        .summary-card.volunteer {
            background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
        }
        
        .summary-card h3 {
            font-size: 14px;
            margin-bottom: 10px;
            opacity: 0.9;
        }
        
        .summary-card .count {
            font-size: 32px;
            font-weight: bold;
        }
        
        .section {
            background: white;
            padding: 25px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid #f0f0f0;
        }
        
        .section-header h2 {
            color: #333;
            font-size: 20px;
        }
        
        .section-header .badge {
            background: #667eea;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 14px;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }
        
        .data-table th {
            background: #f8f9fa;
            padding: 12px;
            text-align: left;
            font-weight: 600;
            color: #555;
            border-bottom: 2px solid #dee2e6;
        }
        
        .data-table td {
            padding: 12px;
            border-bottom: 1px solid #e9ecef;
        }
        
        .data-table tr:hover {
            background: #f8f9fa;
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 500;
        }
        
        .status-pending {
            background: #fff3cd;
            color: #856404;
        }
        
        .status-approved {
            background: #d4edda;
            color: #155724;
        }
        
        .status-rejected {
            background: #f8d7da;
            color: #721c24;
        }
        
        .empty-state {
            text-align: center;
            padding: 40px;
            color: #999;
        }
        
        .empty-state i {
            font-size: 48px;
            margin-bottom: 15px;
            opacity: 0.5;
        }
        
        .btn {
            display: inline-block;
            padding: 10px 20px;
            background: #667eea;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            transition: all 0.3s;
        }
        
        .btn:hover {
            background: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        }
        
        .btn-back {
            background: #6c757d;
        }
        
        .btn-back:hover {
            background: #5a6268;
        }
        
        .nav-buttons {
            margin-top: 20px;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>📋 我的报名</h1>
            <div class="user-info">
                欢迎，<%= currentUser.getRealName() %> (<%= currentUser.getUsername() %>)
            </div>
        </div>
        
        <div class="summary">
            <h2>报名统计</h2>
            <div class="summary-grid">
                <div class="summary-card athlete">
                    <h3>运动员报名</h3>
                    <div class="count"><%= athleteRegistrations != null ? athleteRegistrations.size() : 0 %></div>
                </div>
                <div class="summary-card referee">
                    <h3>裁判员报名</h3>
                    <div class="count"><%= refereeApplications != null ? refereeApplications.size() : 0 %></div>
                </div>
                <div class="summary-card volunteer">
                    <h3>志愿者报名</h3>
                    <div class="count"><%= volunteerApplications != null ? volunteerApplications.size() : 0 %></div>
                </div>
                <div class="summary-card">
                    <h3>总计</h3>
                    <div class="count"><%= totalCount %></div>
                </div>
            </div>
        </div>
        
        <!-- 运动员报名 -->
        <div class="section">
            <div class="section-header">
                <h2>🏃 运动员报名</h2>
                <span class="badge"><%= athleteRegistrations != null ? athleteRegistrations.size() : 0 %> 项</span>
            </div>
            
            <% if (athleteRegistrations != null && !athleteRegistrations.isEmpty()) { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>报名编号</th>
                            <th>项目名称</th>
                            <th>团队名称</th>
                            <th>报名时间</th>
                            <th>审核状态</th>
                            <th>成绩</th>
                            <th>排名</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (AthleteRegistration reg : athleteRegistrations) { 
                            String statusClass = "status-pending";
                            String statusText = "待审核";
                            
                            if ("approved".equals(reg.getStatus())) {
                                statusClass = "status-approved";
                                statusText = "已批准";
                            } else if ("rejected".equals(reg.getStatus())) {
                                statusClass = "status-rejected";
                                statusText = "已拒绝";
                            }
                        %>
                        <tr>
                            <td>#<%= reg.getRegistrationId() %></td>
                            <td><%= reg.getEventName() != null ? reg.getEventName() : "-" %></td>
                            <td><%= reg.getTeamName() != null ? reg.getTeamName() : "-" %></td>
                            <td><%= reg.getCreatedAt() %></td>
                            <td><span class="status-badge <%= statusClass %>"><%= statusText %></span></td>
                            <td><%= reg.getScore() != null ? reg.getScore() : "-" %></td>
                            <td><%= reg.getRanking() != null ? reg.getRanking() : "-" %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } else { %>
                <div class="empty-state">
                    <div>📭</div>
                    <p>暂无运动员报名记录</p>
                </div>
            <% } %>
        </div>
        
        <!-- 裁判员报名 -->
        <div class="section">
            <div class="section-header">
                <h2>👨‍⚖️ 裁判员报名</h2>
                <span class="badge"><%= refereeApplications != null ? refereeApplications.size() : 0 %> 项</span>
            </div>
            
            <% if (refereeApplications != null && !refereeApplications.isEmpty()) { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>申请编号</th>
                            <th>项目名称</th>
                            <th>申请时间</th>
                            <th>审核状态</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Referee referee : refereeApplications) { 
                            String statusClass = "status-pending";
                            String statusText = "待审核";
                            
                            if ("approved".equals(referee.getStatus())) {
                                statusClass = "status-approved";
                                statusText = "已批准";
                            } else if ("rejected".equals(referee.getStatus())) {
                                statusClass = "status-rejected";
                                statusText = "已拒绝";
                            }
                        %>
                        <tr>
                            <td>#<%= referee.getRefereeId() %></td>
                            <td><%= referee.getEventName() != null ? referee.getEventName() : "-" %></td>
                            <td><%= referee.getRegistrationTime() %></td>
                            <td><span class="status-badge <%= statusClass %>"><%= statusText %></span></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } else { %>
                <div class="empty-state">
                    <div>📭</div>
                    <p>暂无裁判员报名记录</p>
                </div>
            <% } %>
        </div>
        
        <!-- 志愿者报名 -->
        <div class="section">
            <div class="section-header">
                <h2>🤝 志愿者报名</h2>
                <span class="badge"><%= volunteerApplications != null ? volunteerApplications.size() : 0 %> 项</span>
            </div>
            
            <% if (volunteerApplications != null && !volunteerApplications.isEmpty()) { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>申请编号</th>
                            <th>项目名称</th>
                            <th>申请时间</th>
                            <th>审核状态</th>
                            <th>分配任务</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Volunteer volunteer : volunteerApplications) { 
                            String statusClass = "status-pending";
                            String statusText = "待审核";
                            
                            if ("approved".equals(volunteer.getStatus())) {
                                statusClass = "status-approved";
                                statusText = "已批准";
                            } else if ("rejected".equals(volunteer.getStatus())) {
                                statusClass = "status-rejected";
                                statusText = "已拒绝";
                            }
                        %>
                        <tr>
                            <td>#<%= volunteer.getVolunteerId() %></td>
                            <td><%= volunteer.getEventName() != null ? volunteer.getEventName() : "-" %></td>
                            <td><%= volunteer.getRegistrationTime() %></td>
                            <td><span class="status-badge <%= statusClass %>"><%= statusText %></span></td>
                            <td><%= volunteer.getAssignedTask() != null ? volunteer.getAssignedTask() : "-" %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } else { %>
                <div class="empty-state">
                    <div>📭</div>
                    <p>暂无志愿者报名记录</p>
                </div>
            <% } %>
        </div>
        
        <div class="nav-buttons">
            <a href="<%= request.getContextPath() %>/<%= currentUser.getUserType() %>/dashboard.jsp" class="btn btn-back">返回主页</a>
        </div>
    </div>
</body>
</html>
