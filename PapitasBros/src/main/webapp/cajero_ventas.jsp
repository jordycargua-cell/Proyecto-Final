<%@page import="java.util.List"%>
<%@page import="DAO.PedidoDAO"%>
<%@page import="modelo.Pedido"%>
<%@page import="modelo.DetallePedido"%>
<%@page import="modelo.Usuario"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String contextPath = request.getContextPath();

    // Validar sesión del Cajero
    Usuario cajero = (Usuario) session.getAttribute("cajeroLogueado");
    if (cajero == null) {
        response.sendRedirect(contextPath + "/login_cajero.jsp");
        return;
    }

    // Intentar obtener la lista enviada desde el Servlet
    List<Pedido> historialVentas = (List<Pedido>) request.getAttribute("historialVentas");

    // Si se accede directamente a la página JSP, consultar el DAO
    if (historialVentas == null) {
        PedidoDAO pDao = new PedidoDAO();
        historialVentas = pDao.listarTodasLasVentas();
    }

    // Cálculo del total de ingresos acumulados
    double totalGanancias = 0.0;
    if (historialVentas != null) {
        for (Pedido p : historialVentas) {
            totalGanancias += p.getTotal();
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Papitas Bros - Historial de Ventas</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body { 
            background: #0f1115; 
            color: #fff; 
            padding: 30px; 
            min-height: 100vh;
        }

        /* Barra superior de navegación */
        .nav-cajero { 
            display: flex; 
            justify-content: space-between; 
            align-items: center;
            margin-bottom: 30px; 
            background: #161b22;
            padding: 18px 25px;
            border-radius: 12px;
            border: 1px solid #30363d;
            box-shadow: 0 4px 15px rgba(0,0,0,0.3);
        }

        .nav-cajero h2 {
            font-size: 1.4rem;
            color: #f8fafc;
        }

        .nav-links {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .nav-links a { 
            color: #94a3b8; 
            text-decoration: none; 
            font-weight: 600;
            transition: color 0.3s;
        }

        .nav-links a:hover {
            color: #3b82f6;
        }

        .user-greeting {
            color: #e2e8f0;
            font-size: 0.95rem;
        }

        .btn-cerrar {
            background: #ef4444;
            color: white !important;
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 0.9rem;
            transition: background 0.3s;
        }

        .btn-cerrar:hover {
            background: #dc2626;
        }

        /* Contenedor principal */
        .main-container {
            max-width: 1200px;
            margin: 0 auto;
        }

        .main-container h1 {
            font-size: 1.8rem;
            margin-bottom: 20px;
            color: #f8fafc;
        }

        /* Tarjeta de Resumen de Ingresos */
        .card-ingresos {
            background: #161b22;
            border: 1px solid #30363d;
            border-radius: 12px;
            padding: 20px 30px;
            margin-bottom: 25px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
        }

        .card-ingresos h3 {
            color: #94a3b8;
            font-size: 1.1rem;
            font-weight: 500;
        }

        .total-amount {
            font-size: 2rem;
            font-weight: 800;
            color: #10b981;
        }

        /* Estilos de la Tabla */
        .table-container {
            background: #161b22;
            border: 1px solid #30363d;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 10px 25px rgba(0,0,0,0.3);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

        thead {
            background: #21262d;
        }

        th {
            padding: 16px 20px;
            color: #cbd5e1;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid #30363d;
        }

        td {
            padding: 16px 20px;
            border-bottom: 1px solid #21262d;
            color: #e2e8f0;
            font-size: 0.95rem;
            vertical-align: middle;
        }

        tbody tr:hover {
            background: rgba(255, 255, 255, 0.02);
        }

        tbody tr:last-child td {
            border-bottom: none;
        }

        /* Badges de Estado */
        .badge {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
        }

        .badge-pendiente {
            background: rgba(245, 158, 11, 0.15);
            color: #f59e0b;
            border: 1px solid rgba(245, 158, 11, 0.3);
        }

        .badge-atendido {
            background: rgba(16, 185, 129, 0.15);
            color: #10b981;
            border: 1px solid rgba(16, 185, 129, 0.3);
        }

        .detalles-item {
            color: #94a3b8;
            font-size: 0.9rem;
            line-height: 1.5;
        }
    </style>
</head>
<body>

    <!-- Menú Superior -->
    <div class="nav-cajero">
        <h2>Panel Cajero | Papitas Bros 🍟</h2>
        <div class="nav-links">
            <span class="user-greeting">Hola, <strong><%= cajero.getUsername() %></strong></span>
            <a href="<%=contextPath%>/CajeroServlet?accion=pendientes">Órdenes Pendientes</a>
            <a href="<%=contextPath%>/cajero_ventas.jsp" style="color: #f59e0b;">Historial de Ventas</a>
            <a href="<%=contextPath%>/LoginCajeroServlet?accion=cerrarSesion" class="btn-cerrar">Cerrar Sesión</a>
        </div>
    </div>

    <!-- Sección Principal -->
    <div class="main-container">
        <h1>Historial General de Ventas 📊</h1>

        <!-- Total Recaudado -->
        <div class="card-ingresos">
            <h3>Ingresos Totales Acumulados:</h3>
            <div class="total-amount">$<%= String.format("%.2f", totalGanancias) %></div>
        </div>

        <!-- Tabla de Historial -->
        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>N° Orden</th>
                        <th>Fecha y Hora</th>
                        <th>Detalle de Productos</th>
                        <th>Estado</th>
                        <th>Total Recaudado</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (historialVentas != null && !historialVentas.isEmpty()) {
                        for (Pedido p : historialVentas) { %>
                        <tr>
                            <td><strong>#00<%= p.getIdPedido() %></strong></td>
                            <td><%= (p.getFechaPedido() != null) ? p.getFechaPedido() : "N/A" %></td>
                            <td class="detalles-item">
                                <% if (p.getDetalles() != null && !p.getDetalles().isEmpty()) {
                                    for (DetallePedido d : p.getDetalles()) { 
                                        String nombreProd = (d.getProducto() != null) ? d.getProducto().getNombre() : "Producto Desconocido"; %>
                                        • <%= d.getCantidad() %>x <%= nombreProd %><br>
                                <%  } 
                                   } else { %>
                                    <em>Sin detalles registrados</em>
                                <% } %>
                            </td>
                            <td>
                                <% if ("Pendiente".equalsIgnoreCase(p.getEstado())) { %>
                                    <span class="badge badge-pendiente">Pendiente</span>
                                <% } else { %>
                                    <span class="badge badge-atendido">Atendido</span>
                                <% } %>
                            </td>
                            <td><strong>$<%= String.format("%.2f", p.getTotal()) %></strong></td>
                        </tr>
                    <%   }
                       } else { %>
                        <tr>
                            <td colspan="5" style="text-align:center; color: #94a3b8; padding: 40px;">
                                No hay ventas registradas aún.
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>