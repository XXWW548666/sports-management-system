package com.haut.sports.servlet;

import com.haut.sports.dao.AthleteRegistrationDAO;
import com.haut.sports.dao.RefereeDAO;
import com.haut.sports.dao.VolunteerDAO;
import com.haut.sports.entity.AthleteRegistration;
import com.haut.sports.entity.Referee;
import com.haut.sports.entity.Volunteer;
import com.haut.sports.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 统一的"我的报名"Servlet
 * 整合显示运动员、裁判员、志愿者的所有报名信息
 */
public class MyApplicationsServlet extends HttpServlet {
    private AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();
    private RefereeDAO refereeDAO = new RefereeDAO();
    private VolunteerDAO volunteerDAO = new VolunteerDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 检查登录状态
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            int userId = currentUser.getUserId();
            
            // 获取运动员报名信息
            List<AthleteRegistration> athleteRegistrations = 
                athleteDAO.getRegistrationsByUser(userId);
            
            // 获取裁判员报名信息
            List<Referee> refereeApplications = 
                refereeDAO.getRefereesByUserId(userId);
            
            // 获取志愿者报名信息
            List<Volunteer> volunteerApplications = 
                volunteerDAO.getVolunteersByUserId(userId);
            
            // 计算总数
            int totalCount = athleteRegistrations.size() + 
                           refereeApplications.size() + 
                           volunteerApplications.size();
            
            System.out.println("MyApplicationsServlet: User " + userId + 
                             " has " + athleteRegistrations.size() + " athlete registrations, " +
                             refereeApplications.size() + " referee applications, " +
                             volunteerApplications.size() + " volunteer applications");
            
            // 设置属性
            request.setAttribute("athleteRegistrations", athleteRegistrations);
            request.setAttribute("refereeApplications", refereeApplications);
            request.setAttribute("volunteerApplications", volunteerApplications);
            request.setAttribute("totalCount", totalCount);
            
            // 转发到统一的页面
            request.getRequestDispatcher("/my-applications.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("MyApplicationsServlet: Error - " + e.getMessage());
            e.printStackTrace();
            response.sendError(500, "获取报名信息失败：" + e.getMessage());
        }
    }
}
