package com.haut.sports.servlet;

import com.haut.sports.dao.EventDAO;
import com.haut.sports.dao.RefereeDAO;
import com.haut.sports.dao.VolunteerDAO;
import com.haut.sports.dao.AthleteRegistrationDAO;
import com.haut.sports.entity.Event;
import com.haut.sports.entity.Referee;
import com.haut.sports.entity.Volunteer;
import com.haut.sports.entity.AthleteRegistration;
import com.haut.sports.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

/**
 * 裁判员Servlet
 */
@WebServlet("/referee/*")
public class RefereeServlet extends HttpServlet {
    private RefereeDAO refereeDAO = new RefereeDAO();
    private EventDAO eventDAO = new EventDAO();
    private VolunteerDAO volunteerDAO = new VolunteerDAO();
    private AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // 显示裁判报名页面
            showRefereePage(request, response);
        } else if (pathInfo.equals("/register")) {
            // 显示报名表单
            showRegisterForm(request, response);
        } else if (pathInfo.equals("/my-applications")) {
            // 查看我的裁判申请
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
            // 处理裁判报名
            handleRegister(request, response);
        } else {
            response.sendError(404);
        }
    }

    /**
     * 显示裁判报名主页
     */
    private void showRefereePage(HttpServletRequest request, HttpServletResponse response)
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
        
        // 获取已报名的裁判项目
        List<Referee> myReferees = refereeDAO.getRefereesByUserId(userId);
        java.util.Set<Integer> registeredAsReferee = new java.util.HashSet<>();
        for (Referee r : myReferees) {
            registeredAsReferee.add(r.getEventId());
        }
        
        // 获取已报名的志愿者项目
        List<Volunteer> myVolunteers = volunteerDAO.getVolunteersByUserId(userId);
        java.util.Set<Integer> registeredAsVolunteer = new java.util.HashSet<>();
        for (Volunteer v : myVolunteers) {
            registeredAsVolunteer.add(v.getEventId());
        }
        
        // 获取已报名的运动员项目
        List<AthleteRegistration> myAthletes = athleteDAO.getRegistrationsByUser(userId);
        java.util.Set<Integer> registeredAsAthlete = new java.util.HashSet<>();
        for (AthleteRegistration a : myAthletes) {
            registeredAsAthlete.add(a.getEventId());
        }
        
        request.setAttribute("registeredAsReferee", registeredAsReferee);
        request.setAttribute("registeredAsVolunteer", registeredAsVolunteer);
        request.setAttribute("registeredAsAthlete", registeredAsAthlete);
        
        request.getRequestDispatcher("/referee-list.jsp").forward(request, response);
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
            response.sendRedirect(request.getContextPath() + "/referee/");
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
            if (refereeDAO.hasRegistered(user.getUserId(), eventId)) {
                request.setAttribute("error", "您已经报名该项目的裁判");
                request.setAttribute("event", event);
                request.getRequestDispatcher("/referee-register.jsp").forward(request, response);
                return;
            }

            request.setAttribute("event", event);
            request.getRequestDispatcher("/referee-register.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(400, "无效的项目ID");
        }
    }

    /**
     * 处理裁判报名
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
            if (refereeDAO.hasRegistered(user.getUserId(), eventId)) {
                request.setAttribute("error", "您已经报名该项目的裁判");
                response.sendRedirect(request.getContextPath() + "/referee/my-applications");
                return;
            }

            // 创建裁判报名
            Referee referee = new Referee(user.getUserId(), eventId);
            boolean success = refereeDAO.registerReferee(referee);

            if (success) {
                response.sendRedirect(request.getContextPath() + "/referee/my-applications?success=true");
            } else {
                request.setAttribute("error", "报名失败，请稍后重试");
                Event event = eventDAO.getEventById(eventId);
                request.setAttribute("event", event);
                request.getRequestDispatcher("/referee-register.jsp").forward(request, response);
            }
        } catch (NumberFormatException e) {
            response.sendError(400, "无效的项目ID");
        }
    }

    /**
     * 查看我的裁判申请
     */
    private void viewMyApplications(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Referee> referees = refereeDAO.getRefereesByUserId(user.getUserId());
        request.setAttribute("referees", referees);
        request.getRequestDispatcher("/my-referee-applications.jsp").forward(request, response);
    }
}
