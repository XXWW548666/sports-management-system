package com.haut.sports.entity;

import java.sql.Timestamp;

/**
 * 裁判员实体类
 */
public class Referee {
    private Integer refereeId;
    private Integer userId;
    private Integer eventId;
    private Timestamp registrationTime;
    private String status; // pending, approved, rejected
    
    // 关联查询字段
    private String userName;
    private String realName;
    private String eventName;
    private String userType;

    public Referee() {
    }

    public Referee(Integer userId, Integer eventId) {
        this.userId = userId;
        this.eventId = eventId;
    }

    // Getters and Setters
    public Integer getRefereeId() {
        return refereeId;
    }

    public void setRefereeId(Integer refereeId) {
        this.refereeId = refereeId;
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

    public Timestamp getRegistrationTime() {
        return registrationTime;
    }

    public void setRegistrationTime(Timestamp registrationTime) {
        this.registrationTime = registrationTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public String getEventName() {
        return eventName;
    }

    public void setEventName(String eventName) {
        this.eventName = eventName;
    }

    public String getUserType() {
        return userType;
    }

    public void setUserType(String userType) {
        this.userType = userType;
    }

    @Override
    public String toString() {
        return "Referee{" +
                "refereeId=" + refereeId +
                ", userId=" + userId +
                ", eventId=" + eventId +
                ", status='" + status + '\'' +
                '}';
    }
}
