package com.haut.sports.dao;

import com.haut.sports.entity.Referee;
import com.haut.sports.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 裁判员数据访问对象
 */
public class RefereeDAO {

    /**
     * 报名成为裁判员
     */
    public boolean registerReferee(Referee referee) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO referees (user_id, event_id, status) VALUES (?, ?, 'pending')";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, referee.getUserId());
            ps.setInt(2, referee.getEventId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps, null);
        }
    }

    /**
     * 检查用户是否已经报名该项目的裁判
     */
    public boolean hasRegistered(Integer userId, Integer eventId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM referees WHERE user_id = ? AND event_id = ?";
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
     * 获取用户的所有裁判报名记录
     */
    public List<Referee> getRefereesByUserId(Integer userId) {
        List<Referee> referees = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT r.*, e.event_name, e.event_date, e.event_time, e.location " +
                        "FROM referees r " +
                        "JOIN events e ON r.event_id = e.event_id " +
                        "WHERE r.user_id = ? " +
                        "ORDER BY r.registration_time DESC";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Referee referee = extractRefereeFromResultSet(rs);
                referees.add(referee);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return referees;
    }

    /**
     * 获取所有裁判报名记录（管理员用）
     */
    public List<Referee> getAllReferees() {
        List<Referee> referees = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT r.*, u.username, u.real_name, u.user_type, e.event_name " +
                        "FROM referees r " +
                        "JOIN users u ON r.user_id = u.user_id " +
                        "JOIN events e ON r.event_id = e.event_id " +
                        "ORDER BY r.registration_time DESC";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Referee referee = extractRefereeFromResultSet(rs);
                referee.setUserName(rs.getString("username"));
                referee.setRealName(rs.getString("real_name"));
                referee.setUserType(rs.getString("user_type"));
                referees.add(referee);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return referees;
    }

    /**
     * 更新裁判报名状态
     */
    public boolean updateRefereeStatus(Integer refereeId, String status) {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE referees SET status = ? WHERE referee_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, refereeId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, ps, null);
        }
    }

    /**
     * 获取某个项目的已批准裁判列表
     */
    public List<Referee> getApprovedRefereesByEvent(Integer eventId) {
        List<Referee> referees = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT r.*, u.real_name, u.user_type " +
                        "FROM referees r " +
                        "JOIN users u ON r.user_id = u.user_id " +
                        "WHERE r.event_id = ? AND r.status = 'approved'";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, eventId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Referee referee = extractRefereeFromResultSet(rs);
                referee.setRealName(rs.getString("real_name"));
                referee.setUserType(rs.getString("user_type"));
                referees.add(referee);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return referees;
    }
    
    /**
     * 获取用户在某个项目的裁判记录
     */
    public Referee getRefereeByUserAndEvent(Integer userId, Integer eventId) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM referees WHERE user_id = ? AND event_id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractRefereeFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * 从ResultSet中提取Referee对象
     */
    private Referee extractRefereeFromResultSet(ResultSet rs) throws SQLException {
        Referee referee = new Referee();
        referee.setRefereeId(rs.getInt("referee_id"));
        referee.setUserId(rs.getInt("user_id"));
        referee.setEventId(rs.getInt("event_id"));
        referee.setRegistrationTime(rs.getTimestamp("registration_time"));
        referee.setStatus(rs.getString("status"));
        
        // 如果有event_name字段
        try {
            referee.setEventName(rs.getString("event_name"));
        } catch (SQLException e) {
            // 字段不存在，忽略
        }
        
        return referee;
    }
}
