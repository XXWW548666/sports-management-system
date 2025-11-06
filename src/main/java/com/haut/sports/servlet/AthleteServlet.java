package com.haut.sports.servlet;

import com.haut.sports.dao.AthleteRegistrationDAO;
import com.haut.sports.dao.EventDAO;
import com.haut.sports.entity.AthleteRegistration;
import com.haut.sports.entity.Event;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 运动员报名管理Servlet
 */
@WebServlet("/athlete/*")
public class AthleteServlet extends HttpServlet {
    private AthleteRegistrationDAO registrationDAO = new AthleteRegistrationDAO();
    private EventDAO eventDAO = new EventDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // 查看我的报名
            viewMyRegistrations(request, response);
        } else if (pathInfo.equals("/register")) {
            // 报名页面
            showRegisterPage(request, response);
        } else if (pathInfo.equals("/cancel")) {
            // 取消报名
            cancelRegistration(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String pathInfo = request.getPathInfo();
        
        if (pathInfo != null && pathInfo.equals("/register")) {
            registerForEvent(request, response);
        } else if (pathInfo != null && pathInfo.equals("/cancel")) {
            cancelRegistration(request, response);
        }
    }

    /**
     * 查看我的报名
     */
    private void viewMyRegistrations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer userId = (Integer) request.getSession().getAttribute("userId");
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        List<AthleteRegistration> registrations = registrationDAO.getRegistrationsByUser(userId);
        
        // 获取项目信息
        java.util.Map<Integer, Event> eventMap = new java.util.HashMap<>();
        for (AthleteRegistration reg : registrations) {
            Event event = eventDAO.getEventById(reg.getEventId());
            if (event != null) {
                eventMap.put(event.getEventId(), event);
            }
        }
        
        request.setAttribute("registrations", registrations);
        request.setAttribute("eventMap", eventMap);
        request.getRequestDispatcher("/my-registrations.jsp").forward(request, response);
    }

    /**
     * 显示报名页面
     */
    private void showRegisterPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer userId = (Integer) request.getSession().getAttribute("userId");
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String eventIdStr = request.getParameter("eventId");
        if (eventIdStr != null) {
            int eventId = Integer.parseInt(eventIdStr);
            Event event = eventDAO.getEventById(eventId);
            request.setAttribute("event", event);
            request.getRequestDispatcher("/athlete-register.jsp").forward(request, response);
        } else {
            List<Event> events = eventDAO.getAllEvents();
            request.setAttribute("events", events);
            request.getRequestDispatcher("/event-list.jsp").forward(request, response);
        }
    }

    /**
     * 报名参加项目
     */
    private void registerForEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Integer userId = (Integer) request.getSession().getAttribute("userId");
            if (userId == null) {
                response.sendRedirect(request.getContextPath() + "/login");
                return;
            }

            int eventId = Integer.parseInt(request.getParameter("eventId"));
            String teamName = request.getParameter("teamName");
            String emergencyContact = request.getParameter("emergencyContact");
            String emergencyPhone = request.getParameter("emergencyPhone");
            String remarks = request.getParameter("remarks");

            // 创建报名对象
            AthleteRegistration registration = new AthleteRegistration();
            registration.setUserId(userId);
            registration.setEventId(eventId);
            registration.setTeamName(teamName);
            registration.setEmergencyContact(emergencyContact);
            registration.setEmergencyPhone(emergencyPhone);
            registration.setRemarks(remarks);
            registration.setStatus("pending");

            if (registrationDAO.createRegistration(registration)) {
                response.sendRedirect(request.getContextPath() + "/athlete/");
            } else {
                request.setAttribute("error", "报名失败，请重试！");
                Event event = eventDAO.getEventById(eventId);
                request.setAttribute("event", event);
                request.getRequestDispatcher("/athlete-register.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "报名时发生错误：" + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/event/");
        }
    }

    /**
     * 取消报名
     */
    private void cancelRegistration(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int registrationId = Integer.parseInt(request.getParameter("id"));
        registrationDAO.deleteRegistration(registrationId);
        response.sendRedirect(request.getContextPath() + "/athlete/");
    }
}
