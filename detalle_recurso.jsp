<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    int idRecurso = 0;
    try {
        idRecurso = Integer.parseInt(request.getParameter("id"));
    } catch (Exception ignored) {}

    String titulo = "";
    String tipoIa = "";
    String contenido = "";
    String fechaPub = "";
    String categoria = "";
    String autor = "";
    boolean encontrado = false;

    if (conn != null && idRecurso > 0) {
        try {
            String sql =
                "SELECT r.titulo, r.tipo_ia, r.contenido, r.fecha_publicacion, c.nombre_categoria, u.nombre AS autor " +
                "FROM recursos_ia r " +
                "INNER JOIN categorias c ON r.id_categoria = c.id_categoria " +
                "INNER JOIN usuarios u ON r.id_usuario = u.id_usuario " +
                "WHERE r.id_recurso = ? LIMIT 1";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idRecurso);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                encontrado = true;
                titulo = rs.getString("titulo");
                tipoIa = rs.getString("tipo_ia");
                contenido = rs.getString("contenido");
                fechaPub = rs.getDate("fecha_publicacion").toString();
                categoria = rs.getString("nombre_categoria");
                autor = rs.getString("autor");
            }
            rs.close();
            ps.close();
        } catch (Exception ignored) {}
        conn.close();
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Detalle de Recurso - Plataforma IA</title>
  <link rel="stylesheet" href="css/bootstrap.min.css">
  <link rel="stylesheet" href="css/font-awesome.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

  <nav class="navbar navbar-default">
    <div class="container">
      <div class="navbar-header">
        <a class="navbar-brand" href="index.html">
          <i class="fa fa-robot"></i> IA Generativa &amp; Agéntica
        </a>
      </div>
      <ul class="nav navbar-nav navbar-right">
        <li><a href="recursos_ia.jsp">Catálogo MySQL</a></li>
        <li><a href="normativas.html">Normativas y Ética</a></li>
        <li><a href="admin_recursos.jsp"><i class="fa fa-cog"></i> Admin CRUD</a></li>
        <% if (session.getAttribute("usuario_nombre") != null) { %>
          <li><a href="logout_ia.jsp">Salir (<%= session.getAttribute("usuario_nombre") %>)</a></li>
        <% } else { %>
          <li><a href="acceso.html">Acceso / Registro</a></li>
        <% } %>
      </ul>
    </div>
  </nav>

  <div class="container">
    <% if (encontrado) { %>
      <div class="panel panel-default" style="margin-top: 20px;">
        <div class="panel-heading">
          <span class="label label-primary"><%= categoria %></span>
          <span class="label label-info"><%= tipoIa %></span>
          <span class="pull-right text-muted">Publicado: <%= fechaPub %></span>
        </div>
        <div class="panel-body">
          <h2><%= titulo %></h2>
          <p class="text-muted"><i class="fa fa-user"></i> Autor: <%= autor %></p>
          <hr>
          <p style="white-space: pre-line; line-height: 1.7;"><%= contenido %></p>
        </div>
        <div class="panel-footer">
          <a href="recursos_ia.jsp" class="btn btn-default">
            <i class="fa fa-arrow-left"></i> Volver al catálogo
          </a>
        </div>
      </div>
    <% } else { %>
      <div class="alert alert-warning" style="margin-top: 20px;">
        El recurso solicitado no existe o no está disponible.
      </div>
      <a href="recursos_ia.jsp" class="btn btn-primary">Volver al catálogo</a>
    <% } %>
  </div>

  <script src="js/jquery.min.js"></script>
  <script src="js/bootstrap.min.js"></script>
</body>
</html>