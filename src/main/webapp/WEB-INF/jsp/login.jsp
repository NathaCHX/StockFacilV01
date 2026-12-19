<%-- 
    Document   : login
    Created on : 17 nov 2026, 9:07:15 a. m.
    Author     : natha
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="comun/encabezado.jsp" %>

<div class="d-flex justify-content-center align-items-center py-4">
    <div class="card shadow-sm border-0 w-100" style="max-width: 390px; border-radius: 14px;">
        <div class="card-body p-4">
            <div class="text-center mb-3">
                <img src="${pageContext.request.contextPath}/img/IconoSF.png"
                     alt="StockFácil"
                     style="height: 54px; width: auto; object-fit: contain;"
                     class="mb-2">
                <h1 class="h4 mb-0 fw-bold">Iniciar sesión</h1>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger py-2">${error}</div>
            </c:if>

            <form id="formLogin" method="post" action="login">
                <label class="form-label fw-semibold" for="usuario">Usuario</label>
                <input id="usuario"
                       class="form-control mb-3"
                       name="usuario"
                       required
                       value="<c:out value='${param.usuario}'/>">

                <label class="form-label fw-semibold" for="clave">Contraseña</label>
                <input id="clave"
                       class="form-control mb-3"
                       name="clave"
                       type="password"
                       required>
                <button id="btnEntrar" type="submit" class="btn btn-primary w-100 fw-semibold py-2">Entrar</button>
            </form>
        </div>
    </div>
</div>
                       
<script>
    (function () {
        window.addEventListener('beforeunload', function () {
            console.warn('beforeunload disparado');
        });
    })();
</script>

<%@ include file="comun/pie.jsp" %>
