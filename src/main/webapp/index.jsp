<%@ page language="java" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>首页 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>河南工业大学运动会管理系统</h1>
        </header>
        
        <div class="welcome-section">
            <h2>欢迎使用运动会管理系统</h2>
            <p>本系统用于管理班级、年级、专业、学院、学校各级运动会。</p>
            
            <div class="action-buttons">
                <a href="${pageContext.request.contextPath}/login" class="btn btn-primary">立即登录</a>
                <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary">注册账号</a>
            </div>
        </div>
        
        <div class="features">
            <h3>系统功能</h3>
            <ul>
                <li>管理员可以发布和管理运动会项目</li>
                <li>学生和老师可以报名参加运动项目</li>
                <li>学生和老师可以报名担任裁判员</li>
                <li>学生和老师可以报名担任志愿者</li>
                <li>裁判员可以对运动员进行打分</li>
                <li>查看实时得分和排名</li>
            </ul>
        </div>
    </div>
</body>
</html>
