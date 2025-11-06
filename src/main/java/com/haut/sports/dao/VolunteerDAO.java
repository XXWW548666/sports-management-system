package com.haut.sports.dao;

import com.haut.sports.entity.Volunteer;
import com.haut.sports.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 志愿者数据访问对象
 */
public class VolunteerDAO {

    /**
     * 报名成为志愿者
     */
    public boolean registerVolunteer(Volunteer volunteer) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO volunteers (user_id, event_id, status) VALUES (?, ?, 'pending')";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, volunteer.getUserId());
            ps.setInt(2, volunteer.getEventId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps, null);
        }
    }

    /**
     * 检查用户是否已经报名该项目的志愿者
     */
    public boolean hasRegistered(Integer userId, Integer eventId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM volunteers WHERE user_id = ? AND event_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return false;
    }

    /**
     * 获取用户的所有志愿者报名记录
     */
    public List<Volunteer> getVolunteersByUserId(Integer userId) {
        List<Volunteer> volunteers = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT v.*, e.event_name, e.event_date, e.event_time, e.location " +
                        "FROM volunteers v " +
                        "JOIN events e ON v.event_id = e.event_id " +
                        "WHERE v.user_id = ? " +
                        "ORDER BY v.registration_time DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Volunteer volunteer = extractVolunteerFromResultSet(rs);
                volunteers.add(volunteer);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return volunteers;
    }

    /**
     * 获取所有志愿者报名记录（管理员用）
     */
    public List<Volunteer> getAllVolunteers() {
        List<Volunteer> volunteers = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT v.*, u.username, u.real_name, u.user_type, e.event_name " +
                        "FROM volunteers v " +
                        "JOIN users u ON v.user_id = u.user_id " +
                        "JOIN events e ON v.event_id = e.event_id " +
                        "ORDER BY v.registration_time DESC";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Volunteer volunteer = extractVolunteerFromResultSet(rs);
                volunteer.setUserName(rs.getString("username"));
                volunteer.setRealName(rs.getString("real_name"));
                volunteer.setUserType(rs.getString("user_type"));
                volunteers.add(volunteer);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return volunteers;
    }

    /**
     * 更新志愿者报名状态和分配任务
     */
    public boolean updateVolunteerStatus(Integer volunteerId, String status, String assignedTask) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE volunteers SET status = ?, assigned_task = ? WHERE volunteer_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setString(2, assignedTask);
            ps.setInt(3, volunteerId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps, null);
        }
    }

    /**
     * 获取某个项目的已批准志愿者列表
     */
    public List<Volunteer> getApprovedVolunteersByEvent(Integer eventId) {
        List<Volunteer> volunteers = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT v.*, u.real_name, u.user_type " +
                        "FROM volunteers v " +
                        "JOIN users u ON v.user_id = u.user_id " +
                        "WHERE v.event_id = ? AND v.status = 'approved'";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, eventId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Volunteer volunteer = extractVolunteerFromResultSet(rs);
                volunteer.setRealName(rs.getString("real_name"));
                volunteer.setUserType(rs.getString("user_type"));
                volunteers.add(volunteer);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return volunteers;
    }

    /**
     * 从ResultSet中提取Volunteer对象
     */
    private Volunteer extractVolunteerFromResultSet(ResultSet rs) throws SQLException {
        Volunteer volunteer = new Volunteer();
        volunteer.setVolunteerId(rs.getInt("volunteer_id"));
        volunteer.setUserId(rs.getInt("user_id"));
        volunteer.setEventId(rs.getInt("event_id"));
        volunteer.setRegistrationTime(rs.getTimestamp("registration_time"));
        volunteer.setStatus(rs.getString("status"));
        
        // assigned_task可能为null
        try {
            volunteer.setAssignedTask(rs.getString("assigned_task"));
        } catch (SQLException e) {
            // 字段不存在，忽略
        }
        
        // 如果有event_name字段
        try {
            volunteer.setEventName(rs.getString("event_name"));
        } catch (SQLException e) {
            // 字段不存在，忽略
        }
        
        return volunteer;
    }
}
