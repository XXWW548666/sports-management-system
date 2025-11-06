package com.haut.sports.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.io.InputStream;
import java.util.Properties;

/**
 * 数据库连接工具类
 * 使用JDBC连接MySQL数据库
 */
public class DBUtil {
    private static String url;
    private static String username;
    private static String password;
    private static String driver;
    
    // 静态代码块，加载数据库配置
    static {
        try {
            // 加载配置文件
            Properties props = new Properties();
            InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("db.properties");
            if (in != null) {
                props.load(in);
                
                url = props.getProperty("db.url");
                username = props.getProperty("db.username");
                password = props.getProperty("db.password");
                driver = props.getProperty("db.driver");
                
                // 加载MySQL驱动
                Class.forName(driver);
            } else {
                throw new RuntimeException("无法找到db.properties配置文件");
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ExceptionInInitializerError("数据库配置初始化失败：" + e.getMessage());
        }
    }
    
    /**
     * 获取数据库连接
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
    
    /**
     * 关闭数据库连接资源
     */
    public static void close(Connection conn, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) {
                rs.close();
            }
            if (ps != null) {
                ps.close();
            }
            if (conn != null) {
                conn.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * 关闭数据库连接资源（无结果集）
     */
    public static void close(Connection conn, PreparedStatement ps) {
        close(conn, ps, null);
    }
}
