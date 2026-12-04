<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");
    String correo = request.getParameter("correo");
    String password = request.getParameter("password");

    String mensaje = "";
    String tipoAlerta = "danger";
    boolean autenticado = false;
    String destino = "recursos_ia.jsp";

    if (conn != null && correo != null && password != null &&
        !correo.trim().isEmpty() && !password.trim().isEmpty()) {
        try {
            String sqlLogin = "SELECT id_usuario, nombre, correo, rol FROM usuarios WHERE correo = ? AND password_hash = ? LIMIT 1";
            PreparedStatement ps = conn.prepareStatement(sqlLogin);
            ps.setString(1, correo.trim());
            ps.setString(2, password.trim());

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                autenticado = true;
                String rolUsuario = rs.getString("rol");

                session.setAttribute("id_usuario", rs.getInt("id_usuario"));
                session.setAttribute("usuario_nombre", rs.getString("nombre"));
                session.setAttribute("usuario_correo", rs.getString("correo"));
                session.setAttribute("rol", rolUsuario);

                if ("administrador".equals(rolUsuario)) {
                    destino = "admin_recursos.jsp";
                }

                tipoAlerta = "success";
                mensaje = "Bienvenido, " + rs.getString("nombre") + " (" + rolUsuario + ").";
            } else {
                mensaje = "Correo o contraseña incorrectos.";
            }
            rs.close();
            ps.close();
        } catch (SQLException ex) {
            mensaje = "Error al validar credenciales: " + ex.getMessage();
        } finally {
            conn.close();
        }
    } else {
        mensaje = "Ingresa tu correo y contraseña.";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Inicio de Sesión - Plataforma IA</title>
  <link rel="stylesheet" href="css/bootstrap.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <div class="container" style="margin-top: 40px;">
    <div class="alert alert-<%= tipoAlerta %>"><%= mensaje %></div>
    <% if (autenticado) { %>
      <a href="<%= destino %>" class="btn btn-primary">Continuar</a>
      <a href="recursos_ia.jsp" class="btn btn-default">Ver Catálogo</a>
      <a href="logout_ia.jsp" class="btn btn-link">Cerrar sesión</a>
    <% } else { %>
      <a href="acceso.html" class="btn btn-primary">Volver a intentar</a>
    <% } %>
  </div>
</body>
</html>