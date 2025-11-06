package com.haut.sports.servlet;

import com.haut.sports.dao.EventDAO;
import com.haut.sports.dao.VolunteerDAO;
import com.haut.sports.dao.RefereeDAO;
import com.haut.sports.dao.AthleteRegistrationDAO;
import com.haut.sports.entity.Event;
import com.haut.sports.entity.User;
import com.haut.sports.entity.Volunteer;
import com.haut.sports.entity.Referee;
import com.haut.sports.entity.AthleteRegistration;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

/**
 * 志愿者Servlet
 */
@WebServlet("/volunteer/*")
public class VolunteerServlet extends HttpServlet {
    private VolunteerDAO volunteerDAO = new VolunteerDAO();
    private EventDAO eventDAO = new EventDAO();
    private RefereeDAO refereeDAO = new RefereeDAO();
    private AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // 显示志愿者报名页面
            showVolunteerPage(request, response);
        } else if (pathInfo.equals("/register")) {
            // 显示报名表单
            showRegisterForm(request, response);
        } else if (pathInfo.equals("/my-applications")) {
            // 查看我的志愿者申请
            viewMyApplications(request, response);
        } else {
            response.sendError(404);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo != null && pathInfo.equals("/register")) {
            // 处理志愿者报名
            handleRegister(request, response);
        } else {
            response.sendError(404);
        }
    }

    /**
     * 显示志愿者报名主页
     */
    private void showVolunteerPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 获取所有可报名的项目
        List<Event> events = eventDAO.getAllEvents();
        request.setAttribute("events", events);
        
        // 获取用户已报名信息
        int userId = user.getUserId();
        
        // 获取已报名的志愿者项目
        List<Volunteer> myVolunteers = volunteerDAO.getVolunteersByUserId(userId);
        java.util.Set<Integer> registeredAsVolunteer = new java.util.HashSet<>();
        for (Volunteer v : myVolunteers) {
            registeredAsVolunteer.add(v.getEventId());
        }
        
        // 获取已报名的裁判项目
        List<Referee> myReferees = refereeDAO.getRefereesByUserId(userId);
        java.util.Set<Integer> registeredAsReferee = new java.util.HashSet<>();
        for (Referee r : myReferees) {
            registeredAsReferee.add(r.getEventId());
        }
        
        // 获取已报名的运动员项目
        List<AthleteRegistration> myAthletes = athleteDAO.getRegistrationsByUser(userId);
        java.util.Set<Integer> registeredAsAthlete = new java.util.HashSet<>();
        for (AthleteRegistration a : myAthletes) {
            registeredAsAthlete.add(a.getEventId());
        }
        
        request.setAttribute("registeredAsVolunteer", registeredAsVolunteer);
        request.setAttribute("registeredAsReferee", registeredAsReferee);
        request.setAttribute("registeredAsAthlete", registeredAsAthlete);
        
        request.getRequestDispatcher("/volunteer-list.jsp").forward(request, response);
    }

    /**
     * 显示报名表单
     */
    private void showRegisterForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String eventIdStr = request.getParameter("eventId");
        if (eventIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/volunteer/");
            return;
        }

        try {
            Integer eventId = Integer.parseInt(eventIdStr);
            Event event = eventDAO.getEventById(eventId);
            
            if (event == null) {
                response.sendError(404, "项目不存在");
                return;
            }

            // 检查是否已经报名
            if (volunteerDAO.hasRegistered(user.getUserId(), eventId)) {
                request.setAttribute("error", "您已经报名该项目的志愿者");
                request.setAttribute("event", event);
                request.getRequestDispatcher("/volunteer-register.jsp").forward(request, response);
                return;
            }

            request.setAttribute("event", event);
            request.getRequestDispatcher("/volunteer-register.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(400, "无效的项目ID");
        }
    }

    /**
     * 处理志愿者报名
     */
    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String eventIdStr = request.getParameter("eventId");
        
        try {
            Integer eventId = Integer.parseInt(eventIdStr);
            
            // 检查是否已经报名
            if (volunteerDAO.hasRegistered(user.getUserId(), eventId)) {
                request.setAttribute("error", "您已经报名该项目的志愿者");
                response.sendRedirect(request.getContextPath() + "/volunteer/my-applications");
                return;
            }

            // 创建志愿者报名
            Volunteer volunteer = new Volunteer(user.getUserId(), eventId);
            boolean success = volunteerDAO.registerVolunteer(volunteer);

            if (success) {
                response.sendRedirect(request.getContextPath() + "/volunteer/my-applications?success=true");
            } else {
                request.setAttribute("error", "报名失败，请稍后重试");
                Event event = eventDAO.getEventById(eventId);
                request.setAttribute("event", event);
                request.getRequestDispatcher("/volunteer-register.jsp").forward(request, response);
            }
        } catch (NumberFormatException e) {
            response.sendError(400, "无效的项目ID");
        }
    }

    /**
     * 查看我的志愿者申请
     */
    private void viewMyApplications(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Volunteer> volunteers = volunteerDAO.getVolunteersByUserId(user.getUserId());
        request.setAttribute("volunteers", volunteers);
        request.getRequestDispatcher("/my-volunteer-applications.jsp").forward(request, response);
    }
}
