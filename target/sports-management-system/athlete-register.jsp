<%@ page language="java" pageEncoding="UTF-8"%>
<%@ page import="com.haut.sports.entity.Event" %>
<%
    com.haut.sports.entity.User user = (com.haut.sports.entity.User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    // 检查是否是学生或教师
    if (!"student".equals(user.getUserType()) && !"teacher".equals(user.getUserType())) {
        response.sendRedirect(request.getContextPath() + "/");
        return;
    }
    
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
    <title>报名参赛 - <%= event.getEventName() %></title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>报名参赛</h1>
            <div class="user-info">
                <span>欢迎，<%= user.getRealName() %></span>
                <% if ("student".equals(user.getUserType())) { %>
                    <a href="${pageContext.request.contextPath}/student/dashboard.jsp" class="btn btn-small">控制台</a>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/teacher/dashboard.jsp" class="btn btn-small">控制台</a>
                <% } %>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-small">退出</a>
            </div>
        </header>
        
        <div class="content">
            <div class="action-bar">
                <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" class="btn">← 返回项目详情</a>
            </div>
            
            <div class="event-info-card">
                <h2><%= event.getEventName() %></h2>
                <div class="event-meta">
                    <span class="meta-item">
                        <strong>类型：</strong>
                        <% if ("individual".equals(event.getEventType())) { %>
                            个人项目
                        <% } else { %>
                            团体项目
                        <% } %>
                    </span>
                    <span class="meta-item">
                        <strong>时间：</strong><%= event.getEventDate() %> <%= event.getEventTime() %>
                    </span>
                    <span class="meta-item">
                        <strong>地点：</strong><%= event.getLocation() %>
                    </span>
                </div>
            </div>
            
            <form action="${pageContext.request.contextPath}/athlete/register" method="post" class="form-card">
                <input type="hidden" name="eventId" value="<%= event.getEventId() %>">
                
                <h3>填写报名信息</h3>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="error-message">
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <div class="form-group">
                    <label>姓名</label>
                    <input type="text" value="<%= user.getRealName() %>" disabled>
                </div>
                
                <div class="form-group">
                    <label>学号/工号</label>
                    <input type="text" value="<%= user.getUsername() %>" disabled>
                </div>
                
                <div class="form-group">
                    <label>院系</label>
                    <input type="text" value="<%= user.getDepartment() != null ? user.getDepartment() : "" %>" disabled>
                </div>
                
                <% if ("team".equals(event.getEventType())) { %>
                <div class="form-group">
                    <label for="teamName">团队名称 <span class="required">*</span></label>
                    <input type="text" id="teamName" name="teamName" required>
                    <small>如果是团体项目，请填写团队名称</small>
                </div>
                <% } %>
                
                <div class="form-group">
                    <label for="emergencyContact">紧急联系人 <span class="required">*</span></label>
                    <input type="text" id="emergencyContact" name="emergencyContact" required>
                </div>
                
                <div class="form-group">
                    <label for="emergencyPhone">紧急联系电话 <span class="required">*</span></label>
                    <input type="tel" id="emergencyPhone" name="emergencyPhone" 
                           pattern="[0-9]{11}" required>
                    <small>请输入11位手机号码</small>
                </div>
                
                <div class="form-group">
                    <label for="remarks">备注</label>
                    <textarea id="remarks" name="remarks" rows="4" 
                              placeholder="如有特殊情况请说明"></textarea>
                </div>
                
                <div class="form-group">
                    <label>
                        <input type="checkbox" name="agreement" required>
                        我已阅读并同意遵守比赛规则，确认身体健康，适合参加此项目。
                    </label>
                </div>
                
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">提交报名</button>
                    <a href="${pageContext.request.contextPath}/event/detail?id=<%= event.getEventId() %>" 
                       class="btn">取消</a>
                </div>
            </form>
            
            <div class="rules-card">
                <h3>比赛规则</h3>
                <div class="rules-content">
                    <%= event.getRules() != null ? event.getRules() : "暂无规则说明" %>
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
            margin-bottom: 20px;
        }
        
        .event-info-card {
            background-color: #f8f9fa;
            padding: 20px;
            border-radius: 5px;
            margin-bottom: 30px;
        }
        
        .event-info-card h2 {
            color: #2c3e50;
            margin-bottom: 15px;
        }
        
        .event-meta {
            display: flex;
            gap: 30px;
            flex-wrap: wrap;
            color: #7f8c8d;
        }
        
        .meta-item {
            font-size: 14px;
        }
        
        .form-card {
            max-width: 600px;
            margin: 0 auto 30px;
        }
        
        .form-card h3 {
            color: #2c3e50;
            margin-bottom: 25px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
            color: #34495e;
        }
        
        .form-group input[type="text"],
        .form-group input[type="tel"],
        .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            box-sizing: border-box;
        }
        
        .form-group input[disabled] {
            background-color: #f8f9fa;
            color: #7f8c8d;
        }
        
        .form-group textarea {
            resize: vertical;
            font-family: inherit;
        }
        
        .form-group small {
            display: block;
            margin-top: 5px;
            color: #7f8c8d;
            font-size: 12px;
        }
        
        .required {
            color: #e74c3c;
        }
        
        .form-actions {
            margin-top: 30px;
            display: flex;
            gap: 10px;
        }
        
        .error-message {
            background-color: #fee;
            color: #c00;
            padding: 12px;
            border-radius: 4px;
            margin-bottom: 20px;
            border-left: 4px solid #c00;
        }
        
        .rules-card {
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
            background-color: #fffef8;
            border: 1px solid #f0e68c;
            border-radius: 5px;
        }
        
        .rules-card h3 {
            color: #2c3e50;
            margin-bottom: 15px;
        }
        
        .rules-content {
            line-height: 1.8;
            color: #34495e;
            white-space: pre-wrap;
        }
    </style>
</body>
</html>
