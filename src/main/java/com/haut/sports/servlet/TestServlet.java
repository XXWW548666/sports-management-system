package com.haut.sports.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * 测试Servlet - 验证路由是否正常工作
 */
@WebServlet("/test/hello")
public class TestServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        out.println("<html>");
        out.println("<head><title>测试页面</title></head>");
        out.println("<body>");
        out.println("<h1>Servlet 工作正常！</h1>");
        out.println("<p>如果你看到这个页面，说明Servlet映射是正常的。</p>");
        out.println("<p><a href='" + request.getContextPath() + "/admin/dashboard.jsp'>返回控制台</a></p>");
        out.println("</body>");
        out.println("</html>");
    }
}
