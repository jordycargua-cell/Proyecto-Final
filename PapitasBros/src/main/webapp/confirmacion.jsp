<%@page import="modelo.Pedido"%>
<%@page import="modelo.DetallePedido"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String contextPath = request.getContextPath();

    Pedido p = (Pedido) session.getAttribute("ultimoPedido");
    if (p == null) {
        response.sendRedirect(contextPath + "/ClienteServlet?accion=verMenu");
        return;
    }

    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm:ss");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>¡Gracias por tu compra! - Papitas Bros</title>
    <link rel="stylesheet" type="text/css" href="<%=contextPath%>/css/estilos.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body { 
            background: #0f1115; 
            color: #ffffff; 
            display: flex; 
            justify-content: center; 
            align-items: center; 
            min-height: 100vh; 
            padding: 20px; 
        }

        .ticket-card { 
            background: #161b22; 
            border: 1px solid rgba(255, 255, 255, 0.08); 
            border-radius: 20px; 
            max-width: 440px; 
            width: 100%; 
            padding: 35px 30px; 
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.6); 
            position: relative;
            overflow: hidden;
        }

        /* Línea decorativa superior */
        .ticket-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #ff5252, #10b981);
        }

        .ticket-header {
            text-align: center;
            margin-bottom: 20px;
        }

        .ticket-header h1 { 
            color: #10b981; 
            font-size: 1.8rem; 
            font-weight: 800;
            margin-bottom: 6px; 
        }

        .ticket-header p {
            color: #94a3b8; 
            font-size: 0.9rem;
        }

        .order-badge {
            display: inline-block;
            background: rgba(37, 99, 235, 0.15);
            color: #60a5fa;
            border: 1px solid rgba(37, 99, 235, 0.3);
            padding: 6px 16px;
            border-radius: 20px;
            font-weight: 700;
            font-size: 1rem;
            margin-top: 12px;
        }

        .ticket-detalles { 
            margin: 22px 0; 
            background: #0d1117;
            border: 1px solid #30363d;
            border-radius: 12px;
            padding: 18px; 
        }

        .client-info {
            font-size: 0.9rem;
            color: #cbd5e1;
            margin-bottom: 6px;
            display: flex;
            justify-content: space-between;
        }

        .client-info span {
            color: #94a3b8;
        }

        .divider {
            border: 0;
            border-top: 1px dashed #30363d;
            margin: 14px 0;
        }

        .item { 
            display: flex; 
            justify-content: space-between; 
            margin-bottom: 8px; 
            font-size: 0.95rem; 
            color: #f8fafc; 
        }

        .item-sub {
            color: #94a3b8;
            font-weight: 400;
        }

        .total-container {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 15px;
            padding-top: 10px;
            border-top: 1px solid #30363d;
        }

        .total-label {
            font-size: 1.1rem;
            font-weight: 700;
            color: #cbd5e1;
        }

        .total-price {
            color: #10b981; 
            font-size: 1.8rem;
            font-weight: 800;
        }

        .btn-volver { 
            display: block; 
            text-align: center;
            text-decoration: none; 
            padding: 14px; 
            background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%); 
            color: white; 
            border-radius: 10px; 
            font-weight: 700; 
            font-size: 1rem;
            margin-top: 25px; 
            box-shadow: 0 4px 15px rgba(37, 99, 235, 0.3);
            transition: all 0.2s ease; 
        }

        .btn-volver:hover { 
            opacity: 0.95;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 99, 235, 0.4);
        }
    </style>
</head>
<body>

    <div class="ticket-card">
        <div class="ticket-header">
            <h1>¡Gracias por tu compra! 🍟</h1>
            <p>Tu pedido ha sido enviado con éxito al cajero.</p>
            <div class="order-badge">Orden #00<%= p.getIdPedido() %></div>
        </div>

        <div class="ticket-detalles">
            <div class="client-info">
                <span>Cliente:</span>
                <strong><%= (p.getClienteNombre() != null && !p.getClienteNombre().trim().isEmpty()) ? p.getClienteNombre() : "Cliente General" %></strong>
            </div>
            <div class="client-info">
                <span>Cédula / C.I.:</span>
                <strong><%= (p.getCedula() != null && !p.getCedula().trim().isEmpty()) ? p.getCedula() : "S/N" %></strong>
            </div>
            <% if (p.getFechaPedido() != null) { %>
            <div class="client-info">
                <span>Fecha:</span>
                <strong><%= sdf.format(p.getFechaPedido()) %></strong>
            </div>
            <% } %>

            <hr class="divider">

            <% if (p.getDetalles() != null && !p.getDetalles().isEmpty()) {
                for (DetallePedido d : p.getDetalles()) { 
                    String nombreProd = (d.getProducto() != null) ? d.getProducto().getNombre() : "Producto";
            %>
                <div class="item">
                    <span><%= d.getCantidad() %>x <%= nombreProd %></span>
                    <span>$<%= String.format("%.2f", d.getSubtotal()) %></span>
                </div>
            <%  } 
               } %>

            <div class="total-container">
                <span class="total-label">Total a pagar:</span>
                <span class="total-price">$<%= String.format("%.2f", p.getTotal()) %></span>
            </div>
        </div>

        <a href="<%=contextPath%>/ClienteServlet?accion=verMenu" class="btn-volver">← Realizar Otro Pedido</a>
    </div>

</body>
</html>