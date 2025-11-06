package com.haut.sports.entity;

import java.sql.Timestamp;

/**
 * 志愿者实体类
 */
public class Volunteer {
    private Integer volunteerId;
    private Integer userId;
    private Integer eventId;
    private Timestamp registrationTime;
    private String status; // pending, approved, rejected
    private String assignedTask;
    
    // 关联查询字段
    private String userName;
    private String realName;
    private String eventName;
    private String userType;

    public Volunteer() {
    }

    public Volunteer(Integer userId, Integer eventId) {
        this.userId = userId;
        this.eventId = eventId;
    }

    // Getters and Setters
    public Integer getVolunteerId() {
        return volunteerId;
    }

    public void setVolunteerId(Integer volunteerId) {
        this.volunteerId = volunteerId;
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

    public String getAssignedTask() {
        return assignedTask;
    }

    public void setAssignedTask(String assignedTask) {
        this.assignedTask = assignedTask;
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
        return "Volunteer{" +
                "volunteerId=" + volunteerId +
                ", userId=" + userId +
                ", eventId=" + eventId +
                ", status='" + status + '\'' +
                ", assignedTask='" + assignedTask + '\'' +
                '}';
    }
}
