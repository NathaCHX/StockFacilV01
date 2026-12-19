<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../comun/encabezado.jsp" %>
<div class="d-flex justify-content-between align-items-center mb-3">
    <h1 class="h3">Productos</h1>
    <c:if test="${sessionScope.usuario.rol == 'ADMIN'}">
        <a class="btn btn-primary" href="productos?accion=nuevo">Nuevo producto</a>
    </c:if>
</div>

<form method="get" action="${pageContext.request.contextPath}/productos" class="row g-2 mb-3 bg-white p-3 rounded border">
    <div class="col-md-5">
        <label for="q" class="form-label small mb-1">Buscar por nombre o código</label>
        <input type="text" id="q" name="q" class="form-control"
               value="<c:out value='${q}'/>" placeholder="Ej. Agua, PRD-01">
    </div>
    <div class="col-md-4">
        <label for="categoria" class="form-label small mb-1">Categoría</label>
        <select id="categoria" name="categoria" class="form-select">
            <option value="">Todas las categorías</option>
            <c:forEach var="cat" items="${categorias}">
                <option value="${cat.idCategoria}"
                        <c:if test="${categoriaSeleccionada != null && categoriaSeleccionada == cat.idCategoria}">selected</c:if>>
                    <c:out value="${cat.nombre}"/>
                </option>
            </c:forEach>
        </select>
    </div>
    <div class="col-md-3 d-flex align-items-end gap-2">
        <button type="submit" class="btn btn-primary w-100">Buscar</button>
        <a href="${pageContext.request.contextPath}/productos" class="btn btn-outline-secondary">Limpiar</a>
    </div>
</form>

<table class="table table-striped bg-white">
    <thead>
        <tr>
            <th>Código</th>
            <th>Nombre</th>
            <th>Categoría</th>
            <th class="text-end">Precio</th>
            <th class="text-end">Stock</th>
            <th>Estado</th>
            <th></th>
        </tr>
    </thead>
    <tbody>
        <c:choose>
            <c:when test="${empty productos}">
                <tr>
                    <td colspan="7" class="text-center text-muted py-4">
                        No se encontraron productos con los filtros seleccionados.
                    </td>
                </tr>
            </c:when>
            <c:otherwise>
                <c:forEach var="p" items="${productos}">
                    <tr class="${p.stockBajo && p.activo ? 'table-warning' : ''}">
                        <td><c:out value="${p.codigo}"/></td>
                        <td><c:out value="${p.nombre}"/></td>
                        <td><c:out value="${p.nombreCategoria}"/></td>
                        <td class="text-end">₡${p.precio}</td>
                        <td class="text-end">
                            ${p.stock}
                            <c:if test="${p.stockBajo}">
                                <span class="badge text-bg-warning">bajo</span>
                            </c:if>
                        </td>
                        <td>${p.activo ? 'Activo' : 'Inactivo'}</td>
                        <td class="text-end">
                            <c:if test="${sessionScope.usuario.rol == 'ADMIN'}">
                                <a class="btn btn-sm btn-outline-secondary"
                                   href="${pageContext.request.contextPath}/productos?accion=editar&id=${p.idProducto}">Editar</a>
                                <c:if test="${p.activo}">
                                    <form method="post" action="${pageContext.request.contextPath}/productos" class="d-inline"
                                          onsubmit="return confirm('¿Desactivar este producto?')">
                                        <input type="hidden" name="accion" value="desactivar">
                                        <input type="hidden" name="id" value="${p.idProducto}">
                                        <button class="btn btn-sm btn-outline-danger">Desactivar</button>
                                    </form>
                                </c:if>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </tbody>
</table>

<%@ include file="../comun/pie.jsp" %>
