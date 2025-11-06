package com.haut.sports.dao;

import com.haut.sports.entity.AthleteRegistration;
import com.haut.sports.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 运动员报名数据访问对象
 */
public class AthleteRegistrationDAO {

    /**
     * 创建报名
     */
    public boolean createRegistration(AthleteRegistration registration) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO athlete_registrations (user_id, event_id, team_name, emergency_contact, emergency_phone, remarks, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, registration.getUserId());
            ps.setInt(2, registration.getEventId());
            ps.setString(3, registration.getTeamName());
            ps.setString(4, registration.getEmergencyContact());
            ps.setString(5, registration.getEmergencyPhone());
            ps.setString(6, registration.getRemarks());
            ps.setString(7, "pending");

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
     * 根据用户ID和项目ID查询报名
     */
    public AthleteRegistration getRegistrationByUserAndEvent(int userId, int eventId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        AthleteRegistration registration = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT ar.*, u.real_name, e.event_name FROM athlete_registrations ar " +
                        "LEFT JOIN users u ON ar.user_id = u.user_id " +
                        "LEFT JOIN events e ON ar.event_id = e.event_id " +
                        "WHERE ar.user_id = ? AND ar.event_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            rs = ps.executeQuery();

            if (rs.next()) {
                registration = extractRegistrationFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return registration;
    }
    
    /**
     * 根据报名ID获取报名记录
     */
    public AthleteRegistration getRegistrationById(int registrationId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        AthleteRegistration registration = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT ar.*, u.real_name, e.event_name FROM athlete_registrations ar " +
                        "LEFT JOIN users u ON ar.user_id = u.user_id " +
                        "LEFT JOIN events e ON ar.event_id = e.event_id " +
                        "WHERE ar.registration_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, registrationId);
            rs = ps.executeQuery();

            if (rs.next()) {
                registration = extractRegistrationFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return registration;
    }

    /**
     * 根据项目ID获取所有报名
     */
    public List<AthleteRegistration> getRegistrationsByEvent(int eventId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<AthleteRegistration> registrations = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT ar.*, u.username, u.real_name, e.event_name FROM athlete_registrations ar " +
                        "LEFT JOIN users u ON ar.user_id = u.user_id " +
                        "LEFT JOIN events e ON ar.event_id = e.event_id " +
                        "WHERE ar.event_id = ? ORDER BY ar.ranking";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, eventId);
            rs = ps.executeQuery();

            while (rs.next()) {
                registrations.add(extractRegistrationFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return registrations;
    }

    /**
     * 根据用户ID获取所有报名
     */
    public List<AthleteRegistration> getRegistrationsByUser(int userId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<AthleteRegistration> registrations = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT ar.*, e.event_name, e.event_date, e.event_time, e.location FROM athlete_registrations ar " +
                        "LEFT JOIN events e ON ar.event_id = e.event_id " +
                        "WHERE ar.user_id = ? ORDER BY ar.registration_time DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                registrations.add(extractRegistrationFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return registrations;
    }

    /**
     * 获取所有报名
     */
    public List<AthleteRegistration> getAllRegistrations() {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<AthleteRegistration> registrations = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT ar.*, u.real_name, e.event_name FROM athlete_registrations ar " +
                        "LEFT JOIN users u ON ar.user_id = u.user_id " +
                        "LEFT JOIN events e ON ar.event_id = e.event_id " +
                        "ORDER BY ar.registration_time DESC";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                registrations.add(extractRegistrationFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }

        return registrations;
    }

    /**
     * 更新报名状态
     */
    public boolean updateRegistrationStatus(int registrationId, String status) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE athlete_registrations SET status = ? WHERE registration_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, registrationId);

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
     * 更新成绩和排名
     */
    public boolean updateScoreAndRanking(int registrationId, double score, int ranking) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE athlete_registrations SET score = ?, ranking = ? WHERE registration_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setDouble(1, score);
            ps.setInt(2, ranking);
            ps.setInt(3, registrationId);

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
     * 删除报名
     */
    public boolean deleteRegistration(int registrationId) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM athlete_registrations WHERE registration_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, registrationId);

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
     * 从结果集提取报名对象
     */
    private AthleteRegistration extractRegistrationFromResultSet(ResultSet rs) throws SQLException {
        AthleteRegistration registration = new AthleteRegistration();
        registration.setRegistrationId(rs.getInt("registration_id"));
        registration.setUserId(rs.getInt("user_id"));
        registration.setEventId(rs.getInt("event_id"));
        registration.setRegistrationTime(rs.getTimestamp("registration_time"));
        registration.setStatus(rs.getString("status"));
        
        // 处理可能为null的字段
        try {
            registration.setTeamName(rs.getString("team_name"));
        } catch (Exception e) {}
        
        try {
            registration.setEmergencyContact(rs.getString("emergency_contact"));
        } catch (Exception e) {}
        
        try {
            registration.setEmergencyPhone(rs.getString("emergency_phone"));
        } catch (Exception e) {}
        
        try {
            registration.setRemarks(rs.getString("remarks"));
        } catch (Exception e) {}
        
        try {
            registration.setScore(rs.getBigDecimal("score"));
        } catch (Exception e) {
            registration.setScore(null);
        }
        
        try {
            registration.setRanking(rs.getInt("ranking"));
        } catch (Exception e) {
            registration.setRanking(null);
        }
        
        // 关联查询字段
        try {
            registration.setRealName(rs.getString("real_name"));
        } catch (Exception e) {}
        
        try {
            registration.setEventName(rs.getString("event_name"));
        } catch (Exception e) {}
        
        return registration;
    }
}
