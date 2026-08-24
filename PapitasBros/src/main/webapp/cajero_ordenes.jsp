<%@page import="modelo.Pedido"%>
<%@page import="modelo.DetallePedido"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Obtener las rutas absolutas para evitar fallos de redirección y enlaces
    String contextPath = request.getContextPath();

    List<Pedido> lista = (List<Pedido>) request.getAttribute("listaPendientes");
    
    // Si la persona entra directo al JSP sin pasar por el Servlet, redireccionar a CajeroServlet
    if (lista == null) {
        response.sendRedirect(contextPath + "/CajeroServlet?accion=pendientes");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel Cajero - Órdenes Pendientes | Papitas Bros</title>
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
            font-size: 1.5rem;
            color: #f8fafc;
        }

        .nav-links a { 
            color: #94a3b8; 
            text-decoration: none; 
            margin-left: 20px; 
            font-weight: 600;
            transition: color 0.3s;
        }

        .nav-links a:hover {
            color: #3b82f6;
        }

        .grid-ordenes { 
            display: grid; 
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); 
            gap: 22px; 
        }

        .card-orden { 
            background: #161b22; 
            border: 1px solid #30363d; 
            border-radius: 12px; 
            padding: 20px; 
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            box-shadow: 0 10px 25px rgba(0,0,0,0.4);
            transition: transform 0.2s;
        }

        .card-orden:hover {
            transform: translateY(-4px);
        }

        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }

        .card-header h3 {
            color: #ff5252;
            font-size: 1.3rem;
        }

        .badge-pendiente {
            background: rgba(239, 68, 68, 0.2);
            color: #ef4444;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
        }

        .cliente-info {
            font-size: 0.95rem;
            color: #cbd5e1;
            margin-bottom: 10px;
        }

        .detalles-lista {
            list-style: none;
            margin: 12px 0;
            background: #0f1115;
            padding: 12px;
            border-radius: 8px;
            max-height: 150px;
            overflow-y: auto;
        }

        .detalles-lista li {
            font-size: 0.9rem;
            color: #94a3b8;
            padding: 4px 0;
            border-bottom: 1px dashed #21262d;
        }

        .detalles-lista li:last-child {
            border-bottom: none;
        }

        .total-price {
            font-size: 1.3rem; 
            color: #10b981; 
            margin-top: 10px;
            text-align: right;
        }

        .btn-atender { 
            display: block; 
            width: 100%; 
            text-align: center; 
            background: linear-gradient(135deg, #10b981 0%, #059669 100%); 
            color: white; 
            padding: 12px; 
            border-radius: 8px; 
            text-decoration: none; 
            font-weight: bold; 
            margin-top: 15px; 
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.25);
        }

        .btn-atender:hover {
            opacity: 0.9;
            box-shadow: 0 6px 18px rgba(16, 185, 129, 0.4);
        }

        .empty-msg {
            text-align: center; 
            color: #94a3b8; 
            margin-top: 80px;
            font-size: 1.2rem;
            background: #161b22;
            padding: 40px;
            border-radius: 12px;
            border: 1px dashed #30363d;
            max-width: 500px;
            margin-left: auto;
            margin-right: auto;
        }
    </style>
</head>
<body>

    <!-- Menú de Navegación del Cajero -->
    <div class="nav-cajero">
        <h2>Órdenes Pendientes ⏳</h2>
        <div class="nav-links">
            <a href="<%=contextPath%>/CajeroServlet?accion=pendientes" style="color:#10b981;">Pendientes</a>
            <a href="<%=contextPath%>/CajeroServlet?accion=ventas">Historial de Ventas</a>
            <a href="<%=contextPath%>/Principal.jsp" style="color:#ef4444;">Cerrar Sesión</a>
        </div>
    </div>

    <!-- Lista de Pedidos en Espera de Pago/Entregas -->
    <% if (lista.isEmpty()) { %>
        <div class="empty-msg">
            <p>No hay órdenes pendientes en este momento 🎉</p>
        </div>
    <% } else { %>
        <div class="grid-ordenes">
            <% for (Pedido p : lista) { %>
                <div class="card-orden">
                    <div>
                        <div class="card-header">
                            <h3>Orden #00<%= p.getIdPedido() %></h3>
                            <span class="badge-pendiente">PENDIENTE</span>
                        </div>
                        
                        <div class="cliente-info">
                            <p><strong>Cliente:</strong> <%= p.getClienteNombre() %></p>
                            <p><strong>Cédula:</strong> <%= p.getCedula() %></p>
                        </div>
                        
                        <hr style="border-color: #30363d; margin: 10px 0;">
                        
                        <!-- Productos solicitados -->
                        <ul class="detalles-lista">
                            <% if (p.getDetalles() != null && !p.getDetalles().isEmpty()) {
                                for (DetallePedido d : p.getDetalles()) { %>
                                    <li>
                                        <strong><%= d.getCantidad() %>x</strong> 
                                        <%= (d.getProducto() != null) ? d.getProducto().getNombre() : "Producto" %>
                                    </li>
                            <%  } 
                               } else { %>
                                    <li>Sin detalles asignados</li>
                            <% } %>
                        </ul>
                    </div>

                    <div>
                        <p class="total-price">
                            <strong>Total: $<%= String.format("%.2f", p.getTotal()) %></strong>
                        </p>
                        
                        <!-- Envía la instrucción al CajeroServlet para actualizar en BD -->
                        <a href="<%=contextPath%>/CajeroServlet?accion=atender&id=<%= p.getIdPedido() %>" class="btn-atender">
                            ✓ Marcar como Atendido
                        </a>
                    </div>
                </div>
            <% } %>
        </div>
    <% } %>

</body>
</html>