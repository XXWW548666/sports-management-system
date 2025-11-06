package com.haut.sports.servlet;

import com.haut.sports.dao.AthleteRegistrationDAO;
import com.haut.sports.entity.AthleteRegistration;
import com.haut.sports.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 管理员报名管理Servlet
 * 注意：URL映射在web.xml中配置，不使用@WebServlet注解
 */
public class AdminRegistrationServlet extends HttpServlet {
    private AthleteRegistrationDAO registrationDAO = new AthleteRegistrationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("AdminRegistrationServlet: doGet called");
        
        // 检查管理员权限
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
            System.out.println("AdminRegistrationServlet: Access denied - not admin");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            // 获取所有报名
            List<AthleteRegistration> registrations = registrationDAO.getAllRegistrations();
            System.out.println("AdminRegistrationServlet: Found " + registrations.size() + " registrations");
            
            request.setAttribute("registrations", registrations);
            request.getRequestDispatcher("/admin/registrations.jsp").forward(request, response);
        } catch (Exception e) {
            System.out.println("AdminRegistrationServlet: Error - " + e.getMessage());
            e.printStackTrace();
            response.sendError(500, "获取报名列表失败：" + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        
        // 检查管理员权限
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String pathInfo = request.getRequestURI();
        String registrationIdStr = request.getParameter("id");
        
        System.out.println("AdminRegistrationServlet: doPost called with path=" + pathInfo + ", id=" + registrationIdStr);
        
        if (registrationIdStr == null || registrationIdStr.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try {
            int registrationId = Integer.parseInt(registrationIdStr);
            boolean success = false;

            if (pathInfo.endsWith("/approve-registration")) {
                // 通过申请
                success = registrationDAO.updateRegistrationStatus(registrationId, "approved");
                System.out.println("AdminRegistrationServlet: Approve result=" + success);
            } else if (pathInfo.endsWith("/reject-registration")) {
                // 拒绝申请
                success = registrationDAO.updateRegistrationStatus(registrationId, "rejected");
                System.out.println("AdminRegistrationServlet: Reject result=" + success);
            } else if (pathInfo.endsWith("/cancel-registration")) {
                // 取消批准，恢复为待审核
                success = registrationDAO.updateRegistrationStatus(registrationId, "pending");
                System.out.println("AdminRegistrationServlet: Cancel/Restore result=" + success);
            }

            if (success) {
                response.setStatus(HttpServletResponse.SC_OK);
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            }
        } catch (NumberFormatException e) {
            System.out.println("AdminRegistrationServlet: Invalid ID format - " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        } catch (Exception e) {
            System.out.println("AdminRegistrationServlet: Error processing request - " + e.getMessage());
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
