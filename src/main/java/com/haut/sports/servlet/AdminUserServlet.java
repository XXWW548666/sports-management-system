package com.haut.sports.servlet;

import com.haut.sports.dao.UserDAO;
import com.haut.sports.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 管理员用户管理Servlet
 * 注意：URL映射在web.xml中配置，不使用@WebServlet注解
 */
public class AdminUserServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        // 检查管理员权限
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            if ("edit".equals(action)) {
                // 编辑用户
                showEditForm(request, response);
            } else if ("delete".equals(action)) {
                // 删除用户
                deleteUser(request, response);
            } else {
                // 显示用户列表
                listUsers(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "操作失败：" + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        
        // 检查管理员权限
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getUserType())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            if ("update".equals(action)) {
                // 更新用户信息
                updateUser(request, response);
            } else if ("updatePassword".equals(action)) {
                // 更新密码
                updatePassword(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "操作失败：" + e.getMessage());
        }
    }

    /**
     * 显示用户列表
     */
    private void listUsers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<User> users = userDAO.getAllUsers();
        request.setAttribute("users", users);
        request.getRequestDispatcher("/admin/users.jsp").forward(request, response);
    }

    /**
     * 显示编辑表单
     */
    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("id"));
        User user = userDAO.getUserById(userId);
        request.setAttribute("user", user);
        request.getRequestDispatcher("/admin/user-edit.jsp").forward(request, response);
    }

    /**
     * 更新用户信息
     */
    private void updateUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        
        User user = new User();
        user.setUserId(userId);
        user.setRealName(request.getParameter("realName"));
        user.setUserType(request.getParameter("userType"));
        user.setDepartment(request.getParameter("department"));
        user.setMajor(request.getParameter("major"));
        user.setGrade(request.getParameter("grade"));
        user.setClassName(request.getParameter("className"));
        user.setPhone(request.getParameter("phone"));
        user.setEmail(request.getParameter("email"));

        if (userDAO.adminUpdateUser(user)) {
            response.sendRedirect(request.getContextPath() + "/admin/users?success=update");
        } else {
            request.setAttribute("error", "更新用户信息失败！");
            request.setAttribute("user", user);
            request.getRequestDispatcher("/admin/user-edit.jsp").forward(request, response);
        }
    }

    /**
     * 更新用户密码
     */
    private void updatePassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        String newPassword = request.getParameter("newPassword");

        if (userDAO.updatePassword(userId, newPassword)) {
            response.sendRedirect(request.getContextPath() + "/admin/users?success=password");
        } else {
            User user = userDAO.getUserById(userId);
            request.setAttribute("error", "修改密码失败！");
            request.setAttribute("user", user);
            request.getRequestDispatcher("/admin/user-edit.jsp").forward(request, response);
        }
    }

    /**
     * 删除用户
     */
    private void deleteUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("id"));
        
        // 防止删除自己
        User currentUser = (User) request.getSession().getAttribute("user");
        if (currentUser.getUserId() == userId) {
            response.sendRedirect(request.getContextPath() + "/admin/users?error=self");
            return;
        }

        if (userDAO.deleteUser(userId)) {
            response.sendRedirect(request.getContextPath() + "/admin/users?success=delete");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/users?error=delete");
        }
    }
}
