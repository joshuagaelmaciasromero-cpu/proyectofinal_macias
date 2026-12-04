<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");
    String nombre = request.getParameter("nombre");
    String correo = request.getParameter("correo");
    String password = request.getParameter("password");
    String rol = request.getParameter("rol");

    if (rol == null || (!"usuario".equals(rol) && !"administrador".equals(rol))) {
        rol = "usuario";
    }

    String mensaje = "";
    String tipoAlerta = "danger";

    if (conn != null && nombre != null && correo != null && password != null &&
        !nombre.trim().isEmpty() && !correo.trim().isEmpty() && !password.trim().isEmpty()) {
        try {
            PreparedStatement psCheck = conn.prepareStatement("SELECT id_usuario FROM usuarios WHERE correo = ? LIMIT 1");
            psCheck.setString(1, correo.trim());
            ResultSet rsCheck = psCheck.executeQuery();

            if (rsCheck.next()) {
                mensaje = "Ese correo electrónico ya está registrado.";
            } else {
                PreparedStatement psIns = conn.prepareStatement(
                    "INSERT INTO usuarios (nombre, correo, password_hash, rol) VALUES (?, ?, ?, ?)"
                );
                psIns.setString(1, nombre.trim());
                psIns.setString(2, correo.trim());
                psIns.setString(3, password.trim());
                psIns.setString(4, rol);

                int filas = psIns.executeUpdate();
                if (filas > 0) {
                    tipoAlerta = "success";
                    mensaje = "Cuenta creada correctamente. Ya puedes iniciar sesión.";
                }
                psIns.close();
            }
            rsCheck.close();
            psCheck.close();
        } catch (SQLException ex) {
            mensaje = "No se pudo completar el registro: " + ex.getMessage();
        } finally {
            conn.close();
        }
    } else {
        mensaje = "Completa todos los campos obligatorios para registrar tu cuenta.";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Registro de Usuario - Plataforma IA</title>
  <link rel="stylesheet" href="css/bootstrap.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <div class="container" style="margin-top: 40px;">
    <div class="alert alert-<%= tipoAlerta %>"><%= mensaje %></div>
    <a href="acceso.html" class="btn btn-primary">Ir a Acceso / Registro</a>
    <a href="recursos_ia.jsp" class="btn btn-default">Ir al Catálogo</a>
  </div>
</body>
</html>