package com.haut.sports.servlet;

import com.haut.sports.dao.RefereeDAO;
import com.haut.sports.dao.VolunteerDAO;
import com.haut.sports.entity.Referee;
import com.haut.sports.entity.User;
import com.haut.sports.entity.Volunteer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

/**
 * 管理员审核裁判和志愿者申请的Servlet
 */
@WebServlet("/admin/applications/*")
public class AdminApplicationServlet extends HttpServlet {
    private RefereeDAO refereeDAO = new RefereeDAO();
    private VolunteerDAO volunteerDAO = new VolunteerDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // 显示审核主页
            showApplicationsPage(request, response);
        } else if (pathInfo.equals("/referees")) {
            // 裁判申请列表
            showRefereesPage(request, response);
        } else if (pathInfo.equals("/volunteers")) {
            // 志愿者申请列表
            showVolunteersPage(request, response);
        } else {
            response.sendError(404);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo != null && pathInfo.equals("/approve-referee")) {
            // 审核裁判申请
            approveReferee(request, response);
        } else if (pathInfo != null && pathInfo.equals("/approve-volunteer")) {
            // 审核志愿者申请
            approveVolunteer(request, response);
        } else {
            response.sendError(404);
        }
    }

    /**
     * 显示审核主页
     */
    private void showApplicationsPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"admin".equals(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 获取所有裁判和志愿者申请
        List<Referee> referees = refereeDAO.getAllReferees();
        List<Volunteer> volunteers = volunteerDAO.getAllVolunteers();
        
        request.setAttribute("referees", referees);
        request.setAttribute("volunteers", volunteers);
        request.getRequestDispatcher("/admin/applications.jsp").forward(request, response);
    }

    /**
     * 显示裁判申请列表
     */
    private void showRefereesPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"admin".equals(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Referee> referees = refereeDAO.getAllReferees();
        request.setAttribute("referees", referees);
        request.getRequestDispatcher("/admin/referees.jsp").forward(request, response);
    }

    /**
     * 显示志愿者申请列表
     */
    private void showVolunteersPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"admin".equals(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Volunteer> volunteers = volunteerDAO.getAllVolunteers();
        request.setAttribute("volunteers", volunteers);
        request.getRequestDispatcher("/admin/volunteers.jsp").forward(request, response);
    }

    /**
     * 审核裁判申请
     */
    private void approveReferee(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"admin".equals(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String refereeIdStr = request.getParameter("refereeId");
        String status = request.getParameter("status");
        
        try {
            Integer refereeId = Integer.parseInt(refereeIdStr);
            boolean success = refereeDAO.updateRefereeStatus(refereeId, status);
            
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/applications/referees?success=true");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/applications/referees?error=true");
            }
        } catch (NumberFormatException e) {
            response.sendError(400, "无效的申请ID");
        }
    }

    /**
     * 审核志愿者申请
     */
    private void approveVolunteer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"admin".equals(user.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String volunteerIdStr = request.getParameter("volunteerId");
        String status = request.getParameter("status");
        String assignedTask = request.getParameter("assignedTask");
        
        try {
            Integer volunteerId = Integer.parseInt(volunteerIdStr);
            boolean success = volunteerDAO.updateVolunteerStatus(volunteerId, status, assignedTask);
            
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/applications/volunteers?success=true");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/applications/volunteers?error=true");
            }
        } catch (NumberFormatException e) {
            response.sendError(400, "无效的申请ID");
        }
    }
}
