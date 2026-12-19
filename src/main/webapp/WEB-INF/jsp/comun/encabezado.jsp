<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>StockFácil</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
        <style>
            
            :root {
            --sf-header-bg: #132a2e;
            --sf-header-accent: #1f8a5b;
            --sf-bg-base: #eef2f4;
            --sf-pattern-dot: rgba(19, 42, 46, 0.065);
        }

        body.sf-body {
            min-height: 100vh;
                background-color: var(--sf-bg-base);
                background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='160' height='160' viewBox='0 0 160 160'%3E%3Cg fill='none' stroke='%23132a2e' stroke-opacity='0.1' stroke-width='1.5' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M18 24h7l5 24h24l5-16H32'/%3E%3Ccircle cx='35' cy='54' r='2.5'/%3E%3Ccircle cx='51' cy='54' r='2.5'/%3E%3Cpath d='M104 22l18-9 18 9v20l-18 9-18-9z'/%3E%3Cpath d='M104 22l18 9 18-9M122 31v20'/%3E%3Cpath d='M26 106l14-14h16v16l-14 14z'/%3E%3Ccircle cx='49' cy='99' r='2'/%3E%3Cpath d='M106 102h30l-3 30h-24z'/%3E%3Cpath d='M114 102v-6a7 7 0 0 1 14 0v6'/%3E%3C/g%3E%3C/svg%3E");
                background-repeat: repeat;
                background-size: 160px 160px;
        }

        .navbar.sf-navbar {
            background: linear-gradient(90deg, var(--sf-header-bg) 0%, #1b3d42 100%);
            border-bottom: 3px solid var(--sf-header-accent);
        }
            
        .logo-nav {
            height: 58px; /* o 56px–75px si quieres algo más grande, pero siempre limitando height */
            max-height: 60px;
            width: auto;
            object-fit: contain;
            display: block;
        }

        .navbar-brand .logo-nav {
            transition: transform 0.2s ease, filter 0.2s ease;
        }

        .navbar-brand:hover .logo-nav {
            transform: scale(1.05);
            filter: brightness(1.08);
        }
        </style>
    </head>
    <body class="sf-body">
        <%-- Semana 10: el menú solo aparece si hay alguien con sesión. Semana 11 y 12: Usuarios y Reportes solo para ADMIN. --%> 
        <nav class="navbar navbar-expand navbar-dark sf-navbar mb-4">
            <div class="container">
                <a class="navbar-brand d-flex align-items-center gap-2" href="${pageContext.request.contextPath}/">
                    <img src="${pageContext.request.contextPath}/img/IconoSF.png" alt="StockFácil" class="logo-nav">
                    tock facil
                </a>
                <c:if test="${not empty sessionScope.usuario}">
                    <ul class="navbar-nav me-auto">
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/categorias">Categorías</a></li>
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/proveedores">Proveedores</a></li>
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/productos">Productos</a></li>
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/movimientos">Movimientos</a></li>
                            <c:if test="${sessionScope.usuario.rol == 'ADMIN'}">
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/usuarios">Usuarios</a></li>   
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/reportes">Reportes</a></li>
                                                         
                                
                            </c:if>
                    </ul>
                    <span class="navbar-text me-3">
                        <c:out value="${sessionScope.usuario.nombre}"/> (<c:out value="${sessionScope.usuario.rol}"/>)
                    </span>
                    <a class="btn btn-outline-light btn-sm" href="${pageContext.request.contextPath}/logout">Salir</a>
                </c:if>
            </div>
        </nav>
        <main class="container">
