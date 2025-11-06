package com.haut.sports.dao;

import com.haut.sports.entity.Event;
import com.haut.sports.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 运动会项目数据访问对象
 */
public class EventDAO {

    /**
     * 创建新项目
     */
    public boolean createEvent(Event event) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO events (event_name, event_type, description, rules, event_date, event_time, location, max_participants, gender_limit, participant_type, status, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, event.getEventName());
            ps.setString(2, event.getEventType());
            ps.setString(3, event.getDescription());
            ps.setString(4, event.getRules());
            ps.setDate(5, event.getEventDate());
            ps.setTime(6, event.getEventTime());
            ps.setString(7, event.getLocation());
            ps.setInt(8, event.getMaxParticipants());
            ps.setString(9, event.getGenderLimit());
            ps.setString(10, event.getParticipantType());
            ps.setString(11, event.getStatus());
            ps.setInt(12, event.getCreatedBy());

            int result = ps.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    /**
     * 根据ID获取项目
     */
    public Event getEventById(int eventId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Event event = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM events WHERE event_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, eventId);
            rs = ps.executeQuery();

            if (rs.next()) {
                event = extractEventFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return event;
    }

    /**
     * 获取所有项目
     */
    public List<Event> getAllEvents() {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Event> events = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM events ORDER BY event_date, event_time";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                events.add(extractEventFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return events;
    }

    /**
     * 根据状态获取项目
     */
    public List<Event> getEventsByStatus(String status) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Event> events = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM events WHERE status = ? ORDER BY event_date, event_time";
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            rs = ps.executeQuery();

            while (rs.next()) {
                events.add(extractEventFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return events;
    }

    /**
     * 更新项目
     */
    public boolean updateEvent(Event event) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE events SET event_name = ?, event_type = ?, description = ?, rules = ?, event_date = ?, event_time = ?, location = ?, max_participants = ?, gender_limit = ?, participant_type = ?, status = ? WHERE event_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, event.getEventName());
            ps.setString(2, event.getEventType());
            ps.setString(3, event.getDescription());
            ps.setString(4, event.getRules());
            ps.setDate(5, event.getEventDate());
            ps.setTime(6, event.getEventTime());
            ps.setString(7, event.getLocation());
            ps.setInt(8, event.getMaxParticipants());
            ps.setString(9, event.getGenderLimit());
            ps.setString(10, event.getParticipantType());
            ps.setString(11, event.getStatus());
            ps.setInt(12, event.getEventId());

            int result = ps.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    /**
     * 删除项目
     */
    public boolean deleteEvent(int eventId) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM events WHERE event_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, eventId);

            int result = ps.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    /**
     * 从结果集提取项目对象
     */
    private Event extractEventFromResultSet(ResultSet rs) throws SQLException {
        Event event = new Event();
        event.setEventId(rs.getInt("event_id"));
        event.setEventName(rs.getString("event_name"));
        event.setEventType(rs.getString("event_type"));
        event.setDescription(rs.getString("description"));
        event.setRules(rs.getString("rules"));
        event.setEventDate(rs.getDate("event_date"));
        event.setEventTime(rs.getTime("event_time"));
        event.setLocation(rs.getString("location"));
        event.setMaxParticipants(rs.getInt("max_participants"));
        event.setGenderLimit(rs.getString("gender_limit"));
        event.setParticipantType(rs.getString("participant_type"));
        event.setStatus(rs.getString("status"));
        event.setCreatedBy(rs.getInt("created_by"));
        event.setCreatedAt(rs.getTimestamp("created_at"));
        return event;
    }
}
