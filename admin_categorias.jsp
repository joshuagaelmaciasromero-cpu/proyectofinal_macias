<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");

    String rolSesion = (String) session.getAttribute("rol");
    if (!"administrador".equals(rolSesion)) {
        response.sendRedirect("acceso.html");
        return;
    }

    String accion = request.getParameter("accion");
    if (accion == null) accion = "";

    String mensajeCat = "";
    String alertaCat = "success";

    if (conn != null) {
        try {
            if ("crear".equals(accion)) {
                String nombreCat = request.getParameter("nombre_categoria");
                String descCat = request.getParameter("descripcion");

                PreparedStatement psIns = conn.prepareStatement(
                    "INSERT INTO categorias (nombre_categoria, descripcion) VALUES (?, ?)"
                );
                psIns.setString(1, nombreCat.trim());
                psIns.setString(2, descCat != null ? descCat.trim() : "");
                psIns.executeUpdate();
                psIns.close();
                mensajeCat = "Categoría creada correctamente.";
            } else if ("actualizar".equals(accion)) {
                int idCat = Integer.parseInt(request.getParameter("id_categoria"));
                String nombreCat = request.getParameter("nombre_categoria");
                String descCat = request.getParameter("descripcion");

                PreparedStatement psUpd = conn.prepareStatement(
                    "UPDATE categorias SET nombre_categoria = ?, descripcion = ? WHERE id_categoria = ?"
                );
                psUpd.setString(1, nombreCat.trim());
                psUpd.setString(2, descCat != null ? descCat.trim() : "");
                psUpd.setInt(3, idCat);
                psUpd.executeUpdate();
                psUpd.close();
                mensajeCat = "Categoría actualizada correctamente.";
            } else if ("eliminar".equals(accion)) {
                int idCat = Integer.parseInt(request.getParameter("id_categoria"));
                PreparedStatement psDel = conn.prepareStatement(
                    "DELETE FROM categorias WHERE id_categoria = ?"
                );
                psDel.setInt(1, idCat);
                psDel.executeUpdate();
                psDel.close();
                mensajeCat = "Categoría eliminada correctamente.";
            }
        } catch (Exception ex) {
            alertaCat = "danger";
            mensajeCat = "No se pudo completar la operación en categorías: " + ex.getMessage();
        }
    }

    int editarCatId = 0;
    String editarNombreCat = "";
    String editarDescCat = "";

    if ("editar".equals(accion) && request.getParameter("id_categoria") != null && conn != null) {
        try {
            editarCatId = Integer.parseInt(request.getParameter("id_categoria"));
            PreparedStatement psSel = conn.prepareStatement(
                "SELECT id_categoria, nombre_categoria, descripcion FROM categorias WHERE id_categoria = ?"
            );
            psSel.setInt(1, editarCatId);
            ResultSet rsEdit = psSel.executeQuery();
            if (rsEdit.next()) {
                editarNombreCat = rsEdit.getString("nombre_categoria");
                editarDescCat = rsEdit.getString("descripcion") != null ? rsEdit.getString("descripcion") : "";
            }
            rsEdit.close();
            psSel.close();
        } catch (Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Administración de Categorías - Plataforma IA</title>
  <link rel="stylesheet" href="css/bootstrap.min.css">
  <link rel="stylesheet" href="css/font-awesome.min.css">
  <link rel="stylesheet" href="css/style.css">
  <link rel="stylesheet" href="css/tabla.css">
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
        <li><a href="admin_recursos.jsp"><i class="fa fa-cog"></i> Admin Recursos</a></li>
        <li class="active"><a href="admin_categorias.jsp"><i class="fa fa-tags"></i> Categorías</a></li>
        <li><a href="logout_ia.jsp">Salir</a></li>
      </ul>
    </div>
  </nav>

  <div class="container">
    <h2><i class="fa fa-tags"></i> Gestión de Categorías</h2>

    <% if (!mensajeCat.isEmpty()) { %>
      <div class="alert alert-<%= alertaCat %>"><%= mensajeCat %></div>
    <% } %>

    <div class="panel panel-default">
      <div class="panel-heading">
        <strong><%= (editarCatId > 0) ? ("Editar categoría #" + editarCatId) : "Nueva categoría" %></strong>
      </div>
      <div class="panel-body">
        <form method="POST" action="admin_categorias.jsp">
          <input type="hidden" name="accion" value="<%= (editarCatId > 0) ? "actualizar" : "crear" %>">
          <% if (editarCatId > 0) { %>
            <input type="hidden" name="id_categoria" value="<%= editarCatId %>">
          <% } %>

          <div class="form-group">
            <label for="nombre_categoria">Nombre de categoría</label>
            <input type="text" id="nombre_categoria" name="nombre_categoria" class="form-control"
                   value="<%= editarNombreCat.replace("\"", "&quot;") %>" required>
          </div>
          <div class="form-group">
            <label for="descripcion">Descripción</label>
            <input type="text" id="descripcion" name="descripcion" class="form-control"
                   value="<%= editarDescCat.replace("\"", "&quot;") %>">
          </div>

          <button type="submit" class="btn btn-primary">
            <i class="fa fa-save"></i> <%= (editarCatId > 0) ? "Actualizar" : "Guardar" %>
          </button>
          <% if (editarCatId > 0) { %>
            <a href="admin_categorias.jsp" class="btn btn-default">Cancelar</a>
          <% } %>
        </form>
      </div>
    </div>

    <div class="table-responsive">
      <table class="table table-bordered table-hover">
        <thead>
          <tr>
            <th>ID</th>
            <th>Categoría</th>
            <th>Descripción</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <%
            if (conn != null) {
              Statement stC = conn.createStatement();
              ResultSet rsC = stC.executeQuery("SELECT id_categoria, nombre_categoria, descripcion FROM categorias ORDER BY id_categoria ASC");
              while (rsC.next()) {
                int cid = rsC.getInt("id_categoria");
          %>
            <tr>
              <td><%= cid %></td>
              <td><%= rsC.getString("nombre_categoria") %></td>
              <td><%= rsC.getString("descripcion") != null ? rsC.getString("descripcion") : "" %></td>
              <td>
                <a href="admin_categorias.jsp?accion=editar&id_categoria=<%= cid %>" class="btn btn-info btn-xs">
                  <i class="fa fa-pencil"></i> Editar
                </a>
                <a href="admin_categorias.jsp?accion=eliminar&id_categoria=<%= cid %>"
                   class="btn btn-danger btn-xs"
                   onclick="return confirm('¿Eliminar esta categoría? Si tiene recursos asociados, MySQL bloqueará el borrado.');">
                  <i class="fa fa-trash"></i> Eliminar
                </a>
              </td>
            </tr>
          <%
              }
              rsC.close();
              stC.close();
              conn.close();
            }
          %>
        </tbody>
      </table>
    </div>
  </div>

  <script src="js/jquery.min.js"></script>
  <script src="js/bootstrap.min.js"></script>
</body>
</html>