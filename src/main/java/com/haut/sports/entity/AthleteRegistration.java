package com.haut.sports.entity;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * 运动员报名实体类
 */
public class AthleteRegistration {
    private Integer registrationId;
    private Integer userId;
    private Integer eventId;
    private String teamName;
    private String emergencyContact;
    private String emergencyPhone;
    private String remarks;
    private Timestamp registrationTime;
    private String status; // pending, approved, rejected, cancelled
    private BigDecimal score;
    private Integer ranking;
    
    // 关联查询字段
    private String userName;
    private String eventName;
    private String realName;

    public AthleteRegistration() {
    }

    public AthleteRegistration(Integer userId, Integer eventId) {
        this.userId = userId;
        this.eventId = eventId;
    }

    // Getters and Setters
    public Integer getRegistrationId() {
        return registrationId;
    }

    public void setRegistrationId(Integer registrationId) {
        this.registrationId = registrationId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public Integer getEventId() {
        return eventId;
    }

    public void setEventId(Integer eventId) {
        this.eventId = eventId;
    }

    public String getTeamName() {
        return teamName;
    }

    public void setTeamName(String teamName) {
        this.teamName = teamName;
    }

    public String getEmergencyContact() {
        return emergencyContact;
    }

    public void setEmergencyContact(String emergencyContact) {
        this.emergencyContact = emergencyContact;
    }

    public String getEmergencyPhone() {
        return emergencyPhone;
    }

    public void setEmergencyPhone(String emergencyPhone) {
        this.emergencyPhone = emergencyPhone;
    }

    public String getRemarks() {
        return remarks;
    }

    public void setRemarks(String remarks) {
        this.remarks = remarks;
    }

    public Timestamp getRegistrationTime() {
        return registrationTime;
    }

    public void setRegistrationTime(Timestamp registrationTime) {
        this.registrationTime = registrationTime;
    }

    public Timestamp getCreatedAt() {
        return registrationTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public BigDecimal getScore() {
        return score;
    }

    public void setScore(BigDecimal score) {
        this.score = score;
    }

    public Integer getRanking() {
        return ranking;
    }

    public void setRanking(Integer ranking) {
        this.ranking = ranking;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getEventName() {
        return eventName;
    }

    public void setEventName(String eventName) {
        this.eventName = eventName;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    @Override
    public String toString() {
        return "AthleteRegistration{" +
                "registrationId=" + registrationId +
                ", userId=" + userId +
                ", eventId=" + eventId +
                ", status='" + status + '\'' +
                ", score=" + score +
                ", ranking=" + ranking +
                '}';
    }
}
