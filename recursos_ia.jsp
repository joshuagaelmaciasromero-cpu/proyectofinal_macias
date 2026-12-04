<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String filtroCategoria = request.getParameter("categoria");
    String filtroTipo = request.getParameter("tipo");
    String textoBuscar = request.getParameter("q");

    if (filtroCategoria == null) filtroCategoria = "";
    if (filtroTipo == null) filtroTipo = "";
    if (textoBuscar == null) textoBuscar = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Catálogo Dinámico de IA - Plataforma IA Generativa y Agéntica</title>
  <link rel="stylesheet" href="css/font-awesome.min.css">
  <link rel="stylesheet" href="css/bootstrap.min.css">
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
        <li><a href="index.html">Catálogo Estático</a></li>
        <li class="active"><a href="recursos_ia.jsp">Catálogo MySQL</a></li>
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
    <div class="page-header" style="margin-top: 10px;">
      <h2><i class="fa fa-book"></i> Catálogo desde Base de Datos (MySQL)</h2>
      <p class="text-muted">Consulta tips, guías y normativas filtrando por categoría, tipo de IA o palabra clave.</p>
    </div>

    <form method="GET" action="recursos_ia.jsp" class="well">
      <div class="row">
        <div class="col-md-4">
          <label for="q">Palabra clave</label>
          <input type="text" id="q" name="q" class="form-control" value="<%= textoBuscar.replace("\"", "&quot;") %>" placeholder="Ej. prompt, agente, privacidad...">
        </div>
        <div class="col-md-3">
          <label for="categoria">Categoría</label>
          <select id="categoria" name="categoria" class="form-control">
            <option value="">Todas</option>
            <%
              if (conn != null) {
                Statement stCat = conn.createStatement();
                ResultSet rsCat = stCat.executeQuery("SELECT nombre_categoria FROM categorias ORDER BY id_categoria ASC");
                while (rsCat.next()) {
                  String nombreCat = rsCat.getString("nombre_categoria");
                  String selCat = nombreCat.equals(filtroCategoria) ? "selected" : "";
            %>
              <option value="<%= nombreCat %>" <%= selCat %>><%= nombreCat %></option>
            <%
                }
                rsCat.close();
                stCat.close();
              }
            %>
          </select>
        </div>
        <div class="col-md-3">
          <label for="tipo">Tipo de IA</label>
          <select id="tipo" name="tipo" class="form-control">
            <option value="">Todos</option>
            <option value="IA Generativa" <%= "IA Generativa".equals(filtroTipo) ? "selected" : "" %>>IA Generativa</option>
            <option value="IA Agéntica" <%= "IA Agéntica".equals(filtroTipo) ? "selected" : "" %>>IA Agéntica</option>
            <option value="Ambas" <%= "Ambas".equals(filtroTipo) ? "selected" : "" %>>Ambas</option>
          </select>
        </div>
        <div class="col-md-2" style="margin-top: 25px;">
          <button type="submit" class="btn btn-primary btn-block"><i class="fa fa-filter"></i> Filtrar</button>
        </div>
      </div>
    </form>

    <div class="row">
      <%
        if (conn != null) {
          StringBuilder sql = new StringBuilder(
            "SELECT r.id_recurso, r.titulo, r.tipo_ia, r.contenido, r.fecha_publicacion, c.nombre_categoria " +
            "FROM recursos_ia r " +
            "INNER JOIN categorias c ON r.id_categoria = c.id_categoria " +
            "WHERE 1=1 "
          );

          if (!filtroCategoria.trim().isEmpty()) {
            sql.append("AND c.nombre_categoria = ? ");
          }
          if (!filtroTipo.trim().isEmpty()) {
            sql.append("AND r.tipo_ia = ? ");
          }
          if (!textoBuscar.trim().isEmpty()) {
            sql.append("AND (r.titulo LIKE ? OR r.contenido LIKE ?) ");
          }
          sql.append("ORDER BY r.fecha_publicacion DESC, r.id_recurso DESC");

          PreparedStatement ps = conn.prepareStatement(sql.toString());
          int idx = 1;
          if (!filtroCategoria.trim().isEmpty()) {
            ps.setString(idx++, filtroCategoria.trim());
          }
          if (!filtroTipo.trim().isEmpty()) {
            ps.setString(idx++, filtroTipo.trim());
          }
          if (!textoBuscar.trim().isEmpty()) {
            String patron = "%" + textoBuscar.trim() + "%";
            ps.setString(idx++, patron);
            ps.setString(idx++, patron);
          }

          ResultSet rs = ps.executeQuery();
          boolean hayResultados = false;
          while (rs.next()) {
            hayResultados = true;
            int idRec = rs.getInt("id_recurso");
            String cuerpo = rs.getString("contenido");
            String extracto = (cuerpo != null && cuerpo.length() > 140) ? (cuerpo.substring(0, 140) + "...") : cuerpo;
      %>
        <div class="col-md-6" style="margin-bottom: 20px;">
          <div class="panel panel-default">
            <div class="panel-heading">
              <strong><%= rs.getString("nombre_categoria") %></strong>
              <span class="pull-right label label-info"><%= rs.getString("tipo_ia") %></span>
            </div>
            <div class="panel-body">
              <h4><%= rs.getString("titulo") %></h4>
              <p><%= extracto %></p>
              <small class="text-muted">Publicado: <%= rs.getDate("fecha_publicacion") %></small>
            </div>
            <div class="panel-footer">
              <a href="detalle_recurso.jsp?id=<%= idRec %>" class="btn btn-default btn-sm">
                Leer contenido completo <i class="fa fa-arrow-right"></i>
              </a>
            </div>
          </div>
        </div>
      <%
          }
          if (!hayResultados) {
      %>
        <div class="col-md-12">
          <div class="alert alert-warning">No se encontraron recursos con ese criterio.</div>
        </div>
      <%
          }
          rs.close();
          ps.close();
          conn.close();
        }
      %>
    </div>
  </div>

  <script src="js/jquery.min.js"></script>
  <script src="js/bootstrap.min.js"></script>
</body>
</html>