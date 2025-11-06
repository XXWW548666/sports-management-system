package com.haut.sports.servlet;

import com.haut.sports.dao.*;
import com.haut.sports.entity.*;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 裁判打分Servlet
 */
public class RefereeScoreServlet extends HttpServlet {
    private RefereeDAO refereeDAO = new RefereeDAO();
    private AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();
    private ScoreDAO scoreDAO = new ScoreDAO();
    private EventDAO eventDAO = new EventDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("score".equals(action)) {
            // 显示某个项目的打分页面
            showScoringPage(request, response, currentUser);
        } else {
            // 显示裁判负责的所有项目
            showRefereeEvents(request, response, currentUser);
        }
    }
    
    /**
     * 显示裁判负责的所有项目
     */
    private void showRefereeEvents(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {
        
        // 获取该用户作为裁判的所有已批准的项目
        List<Referee> referees = refereeDAO.getRefereesByUserId(currentUser.getUserId());
        
        // 只显示已批准的
        referees.removeIf(ref -> !"approved".equals(ref.getStatus()));
        
        // 项目信息已在SQL查询中加载，无需额外设置
        
        request.setAttribute("referees", referees);
        request.getRequestDispatcher("/referee-score-list.jsp").forward(request, response);
    }
    
    /**
     * 显示某个项目的打分页面
     */
    private void showScoringPage(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {
        
        String eventIdStr = request.getParameter("eventId");
        if (eventIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/referee-score");
            return;
        }
        
        int eventId = Integer.parseInt(eventIdStr);
        
        // 验证该用户是否是这个项目的裁判
        Referee referee = refereeDAO.getRefereeByUserAndEvent(currentUser.getUserId(), eventId);
        if (referee == null || !"approved".equals(referee.getStatus())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "您不是该项目的裁判");
            return;
        }
        
        // 获取项目信息
        Event event = eventDAO.getEventById(eventId);
        
        // 获取该项目的所有已批准的运动员
        List<AthleteRegistration> athletes = athleteDAO.getRegistrationsByEvent(eventId);
        athletes.removeIf(ar -> !"approved".equals(ar.getStatus()));
        
        // 为每个运动员加载已有的评分（如果有）
        for (AthleteRegistration athlete : athletes) {
            Score existingScore = scoreDAO.getScoreByRefereeAndRegistration(
                referee.getRefereeId(), athlete.getRegistrationId());
            // 不在这里设置分数，让JSP直接使用existingScore
            
            // 加载该运动员的所有评分以计算平均分
            Double avgScore = scoreDAO.calculateAverageScore(athlete.getRegistrationId());
            if (avgScore != null) {
                athlete.setScore(new java.math.BigDecimal(avgScore));
            }
        }
        
        request.setAttribute("event", event);
        request.setAttribute("athletes", athletes);
        request.setAttribute("refereeId", referee.getRefereeId());
        request.getRequestDispatcher("/referee-score.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        
        try {
            int refereeId = Integer.parseInt(request.getParameter("refereeId"));
            int registrationId = Integer.parseInt(request.getParameter("registrationId"));
            double scoreValue = Double.parseDouble(request.getParameter("scoreValue"));
            String comments = request.getParameter("comments");
            
            // 验证分数范围
            if (scoreValue < 0 || scoreValue > 100) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"success\":false,\"message\":\"分数必须在0-100之间\"}");
                return;
            }
            
            // 提交评分
            Score score = new Score(registrationId, refereeId, scoreValue, comments);
            boolean success = scoreDAO.submitScore(score);
            
            if (success) {
                // 计算平均分
                Double avgScore = scoreDAO.calculateAverageScore(registrationId);
                if (avgScore != null) {
                    // 更新运动员的最终成绩
                    scoreDAO.updateAthleteScore(registrationId, avgScore);
                    
                    // 获取该运动员的项目ID并更新排名
                    AthleteRegistration athlete = athleteDAO.getRegistrationById(registrationId);
                    if (athlete != null) {
                        scoreDAO.updateEventRankings(athlete.getEventId());
                    }
                }
                
                response.setStatus(HttpServletResponse.SC_OK);
                response.getWriter().write("{\"success\":true,\"message\":\"评分成功\",\"avgScore\":" + 
                    (avgScore != null ? String.format("%.2f", avgScore) : "null") + "}");
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().write("{\"success\":false,\"message\":\"评分失败\"}");
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\":false,\"message\":\"参数格式错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\":false,\"message\":\"服务器错误\"}");
        }
    }
}
