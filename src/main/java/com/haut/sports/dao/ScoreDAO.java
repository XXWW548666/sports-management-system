package com.haut.sports.dao;

import com.haut.sports.entity.Score;
import com.haut.sports.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 评分数据访问对象
 */
public class ScoreDAO {
    
    /**
     * 提交或更新评分
     */
    public boolean submitScore(Score score) {
        String checkSql = "SELECT score_id FROM scores WHERE registration_id = ? AND referee_id = ?";
        String insertSql = "INSERT INTO scores (registration_id, referee_id, score_value, comments) VALUES (?, ?, ?, ?)";
        String updateSql = "UPDATE scores SET score_value = ?, comments = ?, scored_at = CURRENT_TIMESTAMP WHERE registration_id = ? AND referee_id = ?";
        
        try (Connection conn = DBUtil.getConnection()) {
            // 检查是否已存在评分
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setInt(1, score.getRegistrationId());
                checkStmt.setInt(2, score.getRefereeId());
                ResultSet rs = checkStmt.executeQuery();
                
                if (rs.next()) {
                    // 更新现有评分
                    try (PreparedStatement updateStmt = conn.prepareStatement(updateSql)) {
                        updateStmt.setDouble(1, score.getScoreValue());
                        updateStmt.setString(2, score.getComments());
                        updateStmt.setInt(3, score.getRegistrationId());
                        updateStmt.setInt(4, score.getRefereeId());
                        return updateStmt.executeUpdate() > 0;
                    }
                } else {
                    // 插入新评分
                    try (PreparedStatement insertStmt = conn.prepareStatement(insertSql)) {
                        insertStmt.setInt(1, score.getRegistrationId());
                        insertStmt.setInt(2, score.getRefereeId());
                        insertStmt.setDouble(3, score.getScoreValue());
                        insertStmt.setString(4, score.getComments());
                        return insertStmt.executeUpdate() > 0;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 获取某个运动员的所有评分
     */
    public List<Score> getScoresByRegistration(int registrationId) {
        List<Score> scores = new ArrayList<>();
        String sql = "SELECT s.*, u.real_name as referee_name " +
                    "FROM scores s " +
                    "JOIN referees r ON s.referee_id = r.referee_id " +
                    "JOIN users u ON r.user_id = u.user_id " +
                    "WHERE s.registration_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, registrationId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setRegistrationId(rs.getInt("registration_id"));
                score.setRefereeId(rs.getInt("referee_id"));
                score.setScoreValue(rs.getDouble("score_value"));
                score.setComments(rs.getString("comments"));
                score.setScoredAt(rs.getTimestamp("scored_at"));
                score.setRefereeName(rs.getString("referee_name"));
                scores.add(score);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return scores;
    }
    
    /**
     * 获取裁判已打分的记录
     */
    public Score getScoreByRefereeAndRegistration(int refereeId, int registrationId) {
        String sql = "SELECT * FROM scores WHERE referee_id = ? AND registration_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, refereeId);
            stmt.setInt(2, registrationId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setRegistrationId(rs.getInt("registration_id"));
                score.setRefereeId(rs.getInt("referee_id"));
                score.setScoreValue(rs.getDouble("score_value"));
                score.setComments(rs.getString("comments"));
                score.setScoredAt(rs.getTimestamp("scored_at"));
                return score;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    /**
     * 计算运动员的平均分（去掉最高分和最低分）
     * 如果评分数少于3个，则直接计算平均分
     */
    public Double calculateAverageScore(int registrationId) {
        List<Score> scores = getScoresByRegistration(registrationId);
        
        if (scores.isEmpty()) {
            return null;
        }
        
        if (scores.size() == 1) {
            return scores.get(0).getScoreValue();
        }
        
        if (scores.size() == 2) {
            return (scores.get(0).getScoreValue() + scores.get(1).getScoreValue()) / 2.0;
        }
        
        // 3个或以上评分：去掉最高分和最低分
        double sum = 0;
        double max = Double.MIN_VALUE;
        double min = Double.MAX_VALUE;
        
        for (Score score : scores) {
            double value = score.getScoreValue();
            sum += value;
            max = Math.max(max, value);
            min = Math.min(min, value);
        }
        
        return (sum - max - min) / (scores.size() - 2);
    }
    
    /**
     * 更新运动员的最终成绩到报名表
     */
    public boolean updateAthleteScore(int registrationId, double avgScore) {
        String sql = "UPDATE athlete_registrations SET score = ? WHERE registration_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setDouble(1, avgScore);
            stmt.setInt(2, registrationId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 计算并更新某个项目的所有排名
     */
    public boolean updateEventRankings(int eventId) {
        String sql = "UPDATE athlete_registrations ar " +
                    "JOIN ( " +
                    "    SELECT registration_id, " +
                    "           RANK() OVER (ORDER BY score DESC) as rank " +
                    "    FROM athlete_registrations " +
                    "    WHERE event_id = ? AND score IS NOT NULL AND status = 'approved' " +
                    ") ranked ON ar.registration_id = ranked.registration_id " +
                    "SET ar.ranking = ranked.rank";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, eventId);
            stmt.executeUpdate();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 获取某个项目的所有评分情况
     */
    public List<Score> getScoresByEvent(int eventId) {
        List<Score> scores = new ArrayList<>();
        String sql = "SELECT s.*, u1.real_name as athlete_name, u2.real_name as referee_name, e.event_name " +
                    "FROM scores s " +
                    "JOIN athlete_registrations ar ON s.registration_id = ar.registration_id " +
                    "JOIN users u1 ON ar.user_id = u1.user_id " +
                    "JOIN referees r ON s.referee_id = r.referee_id " +
                    "JOIN users u2 ON r.user_id = u2.user_id " +
                    "JOIN events e ON ar.event_id = e.event_id " +
                    "WHERE ar.event_id = ? " +
                    "ORDER BY ar.registration_id, s.scored_at";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, eventId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Score score = new Score();
                score.setScoreId(rs.getInt("score_id"));
                score.setRegistrationId(rs.getInt("registration_id"));
                score.setRefereeId(rs.getInt("referee_id"));
                score.setScoreValue(rs.getDouble("score_value"));
                score.setComments(rs.getString("comments"));
                score.setScoredAt(rs.getTimestamp("scored_at"));
                score.setAthleteName(rs.getString("athlete_name"));
                score.setRefereeName(rs.getString("referee_name"));
                score.setEventName(rs.getString("event_name"));
                scores.add(score);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return scores;
    }
}
