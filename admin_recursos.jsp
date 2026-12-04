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

    String mensajeCrud = "";
    String alertaCrud = "success";

    Integer idUsuarioSesion = (Integer) session.getAttribute("id_usuario");
    int idAutor = (idUsuarioSesion != null) ? idUsuarioSesion : 1;

    if (conn != null) {
        try {
            if ("crear".equals(accion)) {
                String titulo = request.getParameter("titulo");
                int idCategoria = Integer.parseInt(request.getParameter("id_categoria"));
                String tipoIa = request.getParameter("tipo_ia");
                String contenido = request.getParameter("contenido");
                String fechaPub = request.getParameter("fecha_publicacion");

                String sqlIns = "INSERT INTO recursos_ia (id_usuario, id_categoria, titulo, tipo_ia, contenido, fecha_publicacion) VALUES (?, ?, ?, ?, ?, ?)";
                PreparedStatement psIns = conn.prepareStatement(sqlIns);
                psIns.setInt(1, idAutor);
                psIns.setInt(2, idCategoria);
                psIns.setString(3, titulo.trim());
                psIns.setString(4, tipoIa);
                psIns.setString(5, contenido.trim());
                psIns.setDate(6, java.sql.Date.valueOf(fechaPub));
                psIns.executeUpdate();
                psIns.close();
                mensajeCrud = "Recurso creado correctamente.";
            } else if ("actualizar".equals(accion)) {
                int idRecurso = Integer.parseInt(request.getParameter("id_recurso"));
                String titulo = request.getParameter("titulo");
                int idCategoria = Integer.parseInt(request.getParameter("id_categoria"));
                String tipoIa = request.getParameter("tipo_ia");
                String contenido = request.getParameter("contenido");
                String fechaPub = request.getParameter("fecha_publicacion");

                String sqlUpd = "UPDATE recursos_ia SET id_categoria = ?, titulo = ?, tipo_ia = ?, contenido = ?, fecha_publicacion = ? WHERE id_recurso = ?";
                PreparedStatement psUpd = conn.prepareStatement(sqlUpd);
                psUpd.setInt(1, idCategoria);
                psUpd.setString(2, titulo.trim());
                psUpd.setString(3, tipoIa);
                psUpd.setString(4, contenido.trim());
                psUpd.setDate(5, java.sql.Date.valueOf(fechaPub));
                psUpd.setInt(6, idRecurso);
                psUpd.executeUpdate();
                psUpd.close();
                mensajeCrud = "Recurso actualizado correctamente.";
            } else if ("eliminar".equals(accion)) {
                int idRecurso = Integer.parseInt(request.getParameter("id_recurso"));
                String sqlDel = "DELETE FROM recursos_ia WHERE id_recurso = ?";
                PreparedStatement psDel = conn.prepareStatement(sqlDel);
                psDel.setInt(1, idRecurso);
                psDel.executeUpdate();
                psDel.close();
                mensajeCrud = "Recurso eliminado correctamente.";
            }
        } catch (Exception ex) {
            alertaCrud = "danger";
            mensajeCrud = "Error en operación CRUD: " + ex.getMessage();
        }
    }

    int editarId = 0;
    String editarTitulo = "";
    int editarCategoria = 1;
    String editarTipo = "IA Generativa";
    String editarContenido = "";
    String editarFecha = "2026-12-03";

    if ("editar".equals(accion) && request.getParameter("id_recurso") != null && conn != null) {
        try {
            editarId = Integer.parseInt(request.getParameter("id_recurso"));
            PreparedStatement psSel = conn.prepareStatement("SELECT * FROM recursos_ia WHERE id_recurso = ?");
            psSel.setInt(1, editarId);
            ResultSet rsEdit = psSel.executeQuery();
            if (rsEdit.next()) {
                editarTitulo = rsEdit.getString("titulo");
                editarCategoria = rsEdit.getInt("id_categoria");
                editarTipo = rsEdit.getString("tipo_ia");
                editarContenido = rsEdit.getString("contenido");
                editarFecha = rsEdit.getDate("fecha_publicacion").toString();
            }
            rsEdit.close();
            psSel.close();
        } catch (Exception ignored) {}
    }

    String tituloSeguro = (editarTitulo != null) ? editarTitulo.replace("\"", "&quot;") : "";
    String contenidoSeguro = (editarContenido != null) ? editarContenido : "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Administración de Recursos IA (CRUD)</title>
  <link rel="stylesheet" href="css/font-awesome.min.css">
    <link rel="stylesheet" href="css/bootstrap.min.css">
  <link rel="stylesheet" href="css/style.css">
  <link rel="stylesheet" href="css/tabla.css">
  <link rel="stylesheet" href="css/ventanas.css">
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
        <li class="active"><a href="admin_recursos.jsp"><i class="fa fa-cog"></i> Admin CRUD</a></li>
        <% if (session.getAttribute("usuario_nombre") != null) { %>
          <li><a href="logout_ia.jsp">Salir (<%= session.getAttribute("usuario_nombre") %>)</a></li>
        <% } else { %>
          <li><a href="acceso.html">Acceso / Registro</a></li>
        <% } %>
      </ul>
    </div>
  </nav>

  <div class="container">
    <h2><i class="fa fa-database"></i> Gestión de Recursos IA (CRUD)</h2>

    <% if (!mensajeCrud.isEmpty()) { %>
      <div class="alert alert-<%= alertaCrud %>"><%= mensajeCrud %></div>
    <% } %>

    <div class="panel panel-default">
      <div class="panel-heading">
        <strong><%= (editarId > 0) ? ("Editar recurso #" + editarId) : "Agregar nuevo recurso" %></strong>
      </div>
      <div class="panel-body">
        <form method="POST" action="admin_recursos.jsp">
          <input type="hidden" name="accion" value="<%= (editarId > 0) ? "actualizar" : "crear" %>">
          <% if (editarId > 0) { %>
            <input type="hidden" name="id_recurso" value="<%= editarId %>">
          <% } %>

          <div class="row">
            <div class="col-md-5">
              <div class="form-group">
                <label for="titulo">Título</label>
                <input type="text" id="titulo" name="titulo" class="form-control" value="<%= tituloSeguro %>" required>
              </div>
            </div>
            <div class="col-md-3">
              <div class="form-group">
                <label for="id_categoria">Categoría</label>
                <select id="id_categoria" name="id_categoria" class="form-control" required>
                  <%
                    if (conn != null) {
                      Statement stC = conn.createStatement();
                      ResultSet rsC = stC.executeQuery("SELECT id_categoria, nombre_categoria FROM categorias ORDER BY id_categoria ASC");
                      while (rsC.next()) {
                        int cid = rsC.getInt("id_categoria");
                        String sel = (cid == editarCategoria) ? "selected" : "";
                  %>
                    <option value="<%= cid %>" <%= sel %>><%= rsC.getString("nombre_categoria") %></option>
                  <%
                      }
                      rsC.close();
                      stC.close();
                    }
                  %>
                </select>
              </div>
            </div>
            <div class="col-md-2">
              <div class="form-group">
                <label for="tipo_ia">Tipo IA</label>
                <select id="tipo_ia" name="tipo_ia" class="form-control">
                  <option value="IA Generativa" <%= "IA Generativa".equals(editarTipo) ? "selected" : "" %>>IA Generativa</option>
                  <option value="IA Agéntica" <%= "IA Agéntica".equals(editarTipo) ? "selected" : "" %>>IA Agéntica</option>
                  <option value="Ambas" <%= "Ambas".equals(editarTipo) ? "selected" : "" %>>Ambas</option>
                </select>
              </div>
            </div>
            <div class="col-md-2">
              <div class="form-group">
                <label for="fecha_publicacion">Fecha</label>
                <input type="date" id="fecha_publicacion" name="fecha_publicacion" class="form-control" value="<%= editarFecha %>" required>
              </div>
            </div>
          </div>

          <div class="form-group">
            <label for="contenido">Contenido / Guía / Normativa</label>
            <textarea id="contenido" name="contenido" rows="3" class="form-control" required><%= contenidoSeguro %></textarea>
          </div>

          <button type="submit" class="btn btn-primary">
            <i class="fa fa-save"></i> <%= (editarId > 0) ? "Actualizar recurso" : "Guardar recurso" %>
          </button>
          <% if (editarId > 0) { %>
            <a href="admin_recursos.jsp" class="btn btn-default">Cancelar edición</a>
          <% } %>
        </form>
      </div>
    </div>

    <div class="table-responsive">
      <table class="table table-bordered table-hover">
        <thead>
          <tr>
            <th>ID</th>
            <th>Título</th>
            <th>Categoría</th>
            <th>Tipo IA</th>
            <th>Fecha</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <%
            if (conn != null) {
              String sqlLista =
                "SELECT r.id_recurso, r.titulo, r.tipo_ia, r.fecha_publicacion, c.nombre_categoria " +
                "FROM recursos_ia r " +
                "INNER JOIN categorias c ON r.id_categoria = c.id_categoria " +
                "ORDER BY r.id_recurso DESC";
              Statement stL = conn.createStatement();
              ResultSet rsL = stL.executeQuery(sqlLista);
              while (rsL.next()) {
                int rid = rsL.getInt("id_recurso");
          %>
            <tr>
              <td><%= rid %></td>
              <td><%= rsL.getString("titulo") %></td>
              <td><%= rsL.getString("nombre_categoria") %></td>
              <td><%= rsL.getString("tipo_ia") %></td>
              <td><%= rsL.getDate("fecha_publicacion") %></td>
              <td>
                <a href="admin_recursos.jsp?accion=editar&id_recurso=<%= rid %>" class="btn btn-info btn-xs">
                  <i class="fa fa-pencil"></i> Editar
                </a>
                <a href="admin_recursos.jsp?accion=eliminar&id_recurso=<%= rid %>"
                   class="btn btn-danger btn-xs"
                   onclick="return confirm('¿Eliminar este recurso?');">
                  <i class="fa fa-trash"></i> Eliminar
                </a>
              </td>
            </tr>
          <%
              }
              rsL.close();
              stL.close();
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