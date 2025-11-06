package com.haut.sports.servlet;

import com.haut.sports.dao.EventDAO;
import com.haut.sports.dao.AthleteRegistrationDAO;
import com.haut.sports.dao.RefereeDAO;
import com.haut.sports.dao.VolunteerDAO;
import com.haut.sports.entity.Event;
import com.haut.sports.entity.AthleteRegistration;
import com.haut.sports.entity.Referee;
import com.haut.sports.entity.Volunteer;
import com.haut.sports.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.util.List;
import java.util.Set;
import java.util.HashSet;

/**
 * 项目管理Servlet
 */
public class EventServlet extends HttpServlet {
    private EventDAO eventDAO = new EventDAO();
    private AthleteRegistrationDAO athleteDAO = new AthleteRegistrationDAO();
    private RefereeDAO refereeDAO = new RefereeDAO();
    private VolunteerDAO volunteerDAO = new VolunteerDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            // 列出所有项目
            listEvents(request, response);
        } else if (pathInfo.equals("/create")) {
            // 转发到创建项目页面
            request.getRequestDispatcher("/admin/event-create.jsp").forward(request, response);
        } else if (pathInfo.equals("/detail")) {
            // 查看项目详情
            viewEventDetail(request, response);
        } else if (pathInfo.equals("/edit")) {
            // 编辑项目
            editEvent(request, response);
        } else if (pathInfo.equals("/delete")) {
            // 删除项目
            deleteEvent(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String pathInfo = request.getPathInfo();
        
        if (pathInfo != null && pathInfo.equals("/create")) {
            createEvent(request, response);
        } else if (pathInfo != null && pathInfo.equals("/update")) {
            updateEvent(request, response);
        } else if (pathInfo != null && pathInfo.equals("/delete")) {
            deleteEvent(request, response);
        }
    }

    /**
     * 列出所有项目
     */
    private void listEvents(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Event> events = eventDAO.getAllEvents();
        request.setAttribute("events", events);
        
        // 获取当前用户的报名信息
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser != null) {
            int userId = currentUser.getUserId();
            
            // 创建已报名项目的ID集合
            Set<Integer> registeredAsAthlete = new HashSet<>();
            Set<Integer> registeredAsReferee = new HashSet<>();
            Set<Integer> registeredAsVolunteer = new HashSet<>();
            
            // 获取运动员报名
            List<AthleteRegistration> athleteRegs = athleteDAO.getRegistrationsByUser(userId);
            for (AthleteRegistration reg : athleteRegs) {
                registeredAsAthlete.add(reg.getEventId());
            }
            
            // 获取裁判员报名
            List<Referee> refereeRegs = refereeDAO.getRefereesByUserId(userId);
            for (Referee ref : refereeRegs) {
                registeredAsReferee.add(ref.getEventId());
            }
            
            // 获取志愿者报名
            List<Volunteer> volunteerRegs = volunteerDAO.getVolunteersByUserId(userId);
            for (Volunteer vol : volunteerRegs) {
                registeredAsVolunteer.add(vol.getEventId());
            }
            
            // 传递给JSP
            request.setAttribute("registeredAsAthlete", registeredAsAthlete);
            request.setAttribute("registeredAsReferee", registeredAsReferee);
            request.setAttribute("registeredAsVolunteer", registeredAsVolunteer);
        }
        
        request.getRequestDispatcher("/event-list.jsp").forward(request, response);
    }

    /**
     * 查看项目详情
     */
    private void viewEventDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int eventId = Integer.parseInt(request.getParameter("id"));
        Event event = eventDAO.getEventById(eventId);
        request.setAttribute("event", event);
        request.getRequestDispatcher("/event-detail.jsp").forward(request, response);
    }

    /**
     * 创建项目
     */
    private void createEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            // 获取表单数据
            String eventName = request.getParameter("eventName");
            String eventType = request.getParameter("eventType");
            String description = request.getParameter("description");
            String rules = request.getParameter("rules");
            Date eventDate = Date.valueOf(request.getParameter("eventDate"));
            Time eventTime = Time.valueOf(request.getParameter("eventTime") + ":00");
            String location = request.getParameter("location");
            int maxParticipants = Integer.parseInt(request.getParameter("maxParticipants"));
            String genderLimit = request.getParameter("genderLimit");
            String participantType = request.getParameter("participantType");
            
            // 获取当前登录用户ID
            Integer userId = (Integer) request.getSession().getAttribute("userId");
            if (userId == null) {
                request.setAttribute("error", "请先登录！");
                response.sendRedirect(request.getContextPath() + "/login");
                return;
            }

            // 创建Event对象
            Event event = new Event();
            event.setEventName(eventName);
            event.setEventType(eventType);
            event.setDescription(description);
            event.setRules(rules);
            event.setEventDate(eventDate);
            event.setEventTime(eventTime);
            event.setLocation(location);
            event.setMaxParticipants(maxParticipants);
            event.setGenderLimit(genderLimit);
            event.setParticipantType(participantType);
            event.setStatus("upcoming");
            event.setCreatedBy(userId);

            // 保存到数据库
            if (eventDAO.createEvent(event)) {
                response.sendRedirect(request.getContextPath() + "/event/");
            } else {
                request.setAttribute("error", "创建项目失败！");
                request.getRequestDispatcher("/admin/event-create.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "创建项目时发生错误：" + e.getMessage());
            request.getRequestDispatcher("/admin/event-create.jsp").forward(request, response);
        }
    }

    /**
     * 编辑项目
     */
    private void editEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int eventId = Integer.parseInt(request.getParameter("id"));
        Event event = eventDAO.getEventById(eventId);
        request.setAttribute("event", event);
        request.getRequestDispatcher("/admin/event-edit.jsp").forward(request, response);
    }

    /**
     * 更新项目
     */
    private void updateEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int eventId = Integer.parseInt(request.getParameter("eventId"));
        Event event = eventDAO.getEventById(eventId);

        // 更新字段
        event.setEventName(request.getParameter("eventName"));
        event.setEventType(request.getParameter("eventType"));
        event.setDescription(request.getParameter("description"));
        event.setRules(request.getParameter("rules"));
        event.setEventDate(Date.valueOf(request.getParameter("eventDate")));
        event.setEventTime(Time.valueOf(request.getParameter("eventTime")));
        event.setLocation(request.getParameter("location"));
        event.setMaxParticipants(Integer.parseInt(request.getParameter("maxParticipants")));
        event.setGenderLimit(request.getParameter("genderLimit"));
        event.setParticipantType(request.getParameter("participantType"));
        event.setStatus(request.getParameter("status"));

        if (eventDAO.updateEvent(event)) {
            response.sendRedirect(request.getContextPath() + "/event/");
        } else {
            request.setAttribute("error", "更新项目失败！");
            request.setAttribute("event", event);
            request.getRequestDispatcher("/admin/event-edit.jsp").forward(request, response);
        }
    }

    /**
     * 删除项目
     */
    private void deleteEvent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int eventId = Integer.parseInt(request.getParameter("id"));
        eventDAO.deleteEvent(eventId);
        response.sendRedirect(request.getContextPath() + "/event/");
    }
}
