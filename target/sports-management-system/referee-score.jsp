<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.haut.sports.entity.*" %>
<%@ page import="com.haut.sports.dao.ScoreDAO" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>为运动员打分 - 河南工业大学运动会管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        Event event = (Event) request.getAttribute("event");
        @SuppressWarnings("unchecked")
        List<AthleteRegistration> athletes = (List<AthleteRegistration>) request.getAttribute("athletes");
        Integer refereeId = (Integer) request.getAttribute("refereeId");
        
        ScoreDAO scoreDAO = new ScoreDAO();
    %>
    
    <div class="navbar">
        <div class="nav-content">
            <h1>河南工业大学运动会管理系统</h1>
            <div class="nav-links">
                <a href="${pageContext.request.contextPath}/referee-score" class="btn-back">← 返回上一级</a>
            </div>
        </div>
    </div>
    
    <div class="container">
        <div class="content">
            <h2>🏆 <%= event.getEventName() %> - 裁判评分</h2>
            <div class="event-info">
                <p><strong>比赛时间：</strong><%= event.getEventDate() %> <%= event.getEventTime() %></p>
                <p><strong>比赛地点：</strong><%= event.getLocation() %></p>
                <p><strong>项目说明：</strong><%= event.getDescription() != null ? event.getDescription() : "暂无" %></p>
            </div>
            
            <div class="scoring-instructions">
                <h3>📋 评分说明</h3>
                <ul>
                    <li>评分范围：0-100分</li>
                    <li>可以多次修改评分，系统会保存最新的分数</li>
                    <li>最终成绩 = 所有裁判评分的平均分（3人以上评分时去掉最高分和最低分）</li>
                    <li>排名将根据最终成绩自动计算</li>
                </ul>
            </div>
            
            <% if (athletes == null || athletes.isEmpty()) { %>
                <div class="empty-state">
                    <p>暂无已批准的参赛运动员</p>
                </div>
            <% } else { %>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>序号</th>
                            <th>运动员姓名</th>
                            <th>我的评分</th>
                            <th>当前平均分</th>
                            <th>当前排名</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% 
                        int index = 1;
                        for (AthleteRegistration athlete : athletes) {
                            Score existingScore = scoreDAO.getScoreByRefereeAndRegistration(refereeId, athlete.getRegistrationId());
                        %>
                        <tr data-registration-id="<%= athlete.getRegistrationId() %>">
                            <td><%= index++ %></td>
                            <td><strong><%= athlete.getRealName() %></strong></td>
                            <td class="my-score">
                                <% if (existingScore != null) { %>
                                    <span class="score-value"><%= String.format("%.2f", existingScore.getScoreValue()) %> 分</span>
                                <% } else { %>
                                    <span class="score-value not-scored">未打分</span>
                                <% } %>
                            </td>
                            <td class="avg-score">
                                <% if (athlete.getScore() != null) { %>
                                    <%= String.format("%.2f", athlete.getScore()) %> 分
                                <% } else { %>
                                    <span style="color: #999;">-</span>
                                <% } %>
                            </td>
                            <td class="ranking">
                                <% if (athlete.getRanking() != null && athlete.getRanking() > 0) { %>
                                    <% if (athlete.getRanking() == 1) { %>
                                        🥇 第1名
                                    <% } else if (athlete.getRanking() == 2) { %>
                                        🥈 第2名
                                    <% } else if (athlete.getRanking() == 3) { %>
                                        🥉 第3名
                                    <% } else { %>
                                        第<%= athlete.getRanking() %>名
                                    <% } %>
                                <% } else { %>
                                    <span style="color: #999;">-</span>
                                <% } %>
                            </td>
                            <td>
                                <button class="btn-score" onclick="openScoreModal(<%= athlete.getRegistrationId() %>, '<%= athlete.getRealName() %>', <%= existingScore != null ? existingScore.getScoreValue() : 0 %>, '<%= existingScore != null && existingScore.getComments() != null ? existingScore.getComments().replace("'", "\\'") : "" %>')">
                                    <%= existingScore != null ? "修改评分" : "立即打分" %>
                                </button>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>
    </div>
    
    <!-- 打分弹窗 -->
    <div id="scoreModal" class="modal">
        <div class="modal-content">
            <span class="close" onclick="closeScoreModal()">&times;</span>
            <h3>为 <span id="athleteName"></span> 打分</h3>
            <form id="scoreForm" onsubmit="submitScore(event)">
                <input type="hidden" id="registrationId" name="registrationId">
                <input type="hidden" name="refereeId" value="<%= refereeId %>">
                
                <div class="form-group">
                    <label for="scoreValue">评分（0-100分）*</label>
                    <input type="number" id="scoreValue" name="scoreValue" min="0" max="100" step="0.01" required>
                    <div class="score-slider">
                        <input type="range" id="scoreSlider" min="0" max="100" step="1" value="0" oninput="updateScoreInput(this.value)">
                        <div class="slider-labels">
                            <span>0</span>
                            <span>50</span>
                            <span>100</span>
                        </div>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="comments">评语（选填）</label>
                    <textarea id="comments" name="comments" rows="4" placeholder="可以填写评分理由、运动员表现等..."></textarea>
                </div>
                
                <div class="form-actions">
                    <button type="button" class="btn-cancel" onclick="closeScoreModal()">取消</button>
                    <button type="submit" class="btn-submit">提交评分</button>
                </div>
            </form>
        </div>
    </div>
    
    <style>
        .content {
            background-color: #fff;
            padding: 30px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        .event-info {
            background-color: #ecf0f1;
            padding: 15px;
            border-radius: 5px;
            margin: 20px 0;
        }
        
        .event-info p {
            margin: 8px 0;
        }
        
        .scoring-instructions {
            background-color: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px 20px;
            margin: 20px 0;
        }
        
        .scoring-instructions h3 {
            margin-top: 0;
            color: #856404;
        }
        
        .scoring-instructions ul {
            margin: 10px 0 0 20px;
            color: #856404;
        }
        
        .scoring-instructions li {
            margin: 5px 0;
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
        
        .score-value {
            color: #27ae60;
            font-weight: bold;
        }
        
        .score-value.not-scored {
            color: #e74c3c;
        }
        
        .btn-score {
            background-color: #3498db;
            color: white;
            padding: 8px 16px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
        }
        
        .btn-score:hover {
            background-color: #2980b9;
        }
        
        /* 模态框样式 */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }
        
        .modal-content {
            background-color: #fff;
            margin: 5% auto;
            padding: 30px;
            border-radius: 8px;
            width: 90%;
            max-width: 600px;
            position: relative;
            box-shadow: 0 4px 20px rgba(0,0,0,0.3);
        }
        
        .close {
            position: absolute;
            right: 20px;
            top: 15px;
            font-size: 28px;
            font-weight: bold;
            color: #aaa;
            cursor: pointer;
        }
        
        .close:hover {
            color: #000;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
            color: #333;
        }
        
        .form-group input[type="number"],
        .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            box-sizing: border-box;
        }
        
        .score-slider {
            margin-top: 15px;
        }
        
        .score-slider input[type="range"] {
            width: 100%;
        }
        
        .slider-labels {
            display: flex;
            justify-content: space-between;
            color: #666;
            font-size: 12px;
            margin-top: 5px;
        }
        
        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 25px;
        }
        
        .btn-cancel,
        .btn-submit {
            padding: 10px 24px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
        }
        
        .btn-cancel {
            background-color: #95a5a6;
            color: white;
        }
        
        .btn-cancel:hover {
            background-color: #7f8c8d;
        }
        
        .btn-submit {
            background-color: #27ae60;
            color: white;
        }
        
        .btn-submit:hover {
            background-color: #229954;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #7f8c8d;
            font-size: 18px;
        }
    </style>
    
    <script>
        function openScoreModal(registrationId, athleteName, currentScore, currentComments) {
            document.getElementById('registrationId').value = registrationId;
            document.getElementById('athleteName').textContent = athleteName;
            document.getElementById('scoreValue').value = currentScore || '';
            document.getElementById('scoreSlider').value = currentScore || 0;
            document.getElementById('comments').value = currentComments || '';
            document.getElementById('scoreModal').style.display = 'block';
        }
        
        function closeScoreModal() {
            document.getElementById('scoreModal').style.display = 'none';
        }
        
        function updateScoreInput(value) {
            document.getElementById('scoreValue').value = value;
        }
        
        // 同步输入框和滑块
        document.addEventListener('DOMContentLoaded', function() {
            const scoreInput = document.getElementById('scoreValue');
            const scoreSlider = document.getElementById('scoreSlider');
            
            scoreInput.addEventListener('input', function() {
                scoreSlider.value = this.value;
            });
        });
        
        function submitScore(event) {
            event.preventDefault();
            
            const formData = new FormData(event.target);
            const scoreValue = parseFloat(formData.get('scoreValue'));
            
            if (scoreValue < 0 || scoreValue > 100) {
                alert('评分必须在0-100之间！');
                return;
            }
            
            // 构建请求参数
            const params = new URLSearchParams();
            for (const [key, value] of formData.entries()) {
                params.append(key, value);
            }
            
            fetch('${pageContext.request.contextPath}/referee-score', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('评分成功！');
                    closeScoreModal();
                    location.reload(); // 刷新页面显示最新数据
                } else {
                    alert('评分失败：' + (data.message || '未知错误'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('提交失败，请重试');
            });
        }
        
        // 点击模态框外部关闭
        window.onclick = function(event) {
            const modal = document.getElementById('scoreModal');
            if (event.target == modal) {
                closeScoreModal();
            }
        }
    </script>
</body>
</html>
