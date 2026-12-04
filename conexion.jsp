<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    String url = "jdbc:mysql://localhost:3306/plataforma_ia_db?useUnicode=true&characterEncoding=utf8&useSSL=false";
    String usuarioBD = "root";
    String passwordBD = "";
    Connection conn = null;

    try {
        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection(url, usuarioBD, passwordBD);
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error de conexión a MySQL: " + e.getMessage() + "</div>");
    }
%>