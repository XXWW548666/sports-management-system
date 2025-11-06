package com.haut.sports.entity;

import java.sql.Timestamp;

/**
 * 评分记录实体类
 */
public class Score {
    private int scoreId;
    private int registrationId;
    private int refereeId;
    private double scoreValue;
    private String comments;
    private Timestamp scoredAt;
    
    // 关联信息（用于显示）
    private String athleteName;
    private String eventName;
    private String refereeName;
    
    public Score() {
    }
    
    public Score(int registrationId, int refereeId, double scoreValue, String comments) {
        this.registrationId = registrationId;
        this.refereeId = refereeId;
        this.scoreValue = scoreValue;
        this.comments = comments;
    }
    
    // Getters and Setters
    public int getScoreId() {
        return scoreId;
    }
    
    public void setScoreId(int scoreId) {
        this.scoreId = scoreId;
    }
    
    public int getRegistrationId() {
        return registrationId;
    }
    
    public void setRegistrationId(int registrationId) {
        this.registrationId = registrationId;
    }
    
    public int getRefereeId() {
        return refereeId;
    }
    
    public void setRefereeId(int refereeId) {
        this.refereeId = refereeId;
    }
    
    public double getScoreValue() {
        return scoreValue;
    }
    
    public void setScoreValue(double scoreValue) {
        this.scoreValue = scoreValue;
    }
    
    public String getComments() {
        return comments;
    }
    
    public void setComments(String comments) {
        this.comments = comments;
    }
    
    public Timestamp getScoredAt() {
        return scoredAt;
    }
    
    public void setScoredAt(Timestamp scoredAt) {
        this.scoredAt = scoredAt;
    }
    
    public String getAthleteName() {
        return athleteName;
    }
    
    public void setAthleteName(String athleteName) {
        this.athleteName = athleteName;
    }
    
    public String getEventName() {
        return eventName;
    }
    
    public void setEventName(String eventName) {
        this.eventName = eventName;
    }
    
    public String getRefereeName() {
        return refereeName;
    }
    
    public void setRefereeName(String refereeName) {
        this.refereeName = refereeName;
    }
}
