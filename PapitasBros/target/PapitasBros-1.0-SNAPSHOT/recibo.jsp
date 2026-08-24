<%@page import="modelo.Pedido"%>
<%@page import="modelo.DetallePedido"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String contextPath = request.getContextPath();

    // Se intenta obtener el pedido del request (enviado desde un Servlet) o de la sesión
    Pedido pedido = (Pedido) request.getAttribute("pedido");
    if (pedido == null) {
        pedido = (Pedido) session.getAttribute("ultimoPedido");
    }

    // Redirección si no existe un pedido válido que mostrar
    if (pedido == null) {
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
    <title>Recibo #<%= pedido.getIdPedido() %> - Papitas Bros</title>
    <link rel="stylesheet" type="text/css" href="<%=contextPath%>/css/estilos.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Courier New', Courier, monospace;
        }

        body {
            background-color: #0f1115;
            color: #000000;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }

        .ticket-paper {
            background: #ffffff;
            width: 320px;
            padding: 25px 20px;
            border-radius: 6px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5);
            border-top: 5px solid #ff5252;
        }

        .ticket-header {
            text-align: center;
            margin-bottom: 12px;
        }

        .ticket-title {
            font-size: 1.3rem;
            font-weight: bold;
        }

        .ticket-subtitle {
            font-size: 0.8rem;
            color: #444;
            margin-top: 2px;
        }

        .ticket-line {
            border-bottom: 1px dashed #000000;
            margin: 10px 0;
        }

        .ticket-info {
            font-size: 0.85rem;
            margin-bottom: 4px;
        }

        .table-items {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.85rem;
            margin: 10px 0;
        }

        .table-items td {
            padding: 3px 0;
            vertical-align: top;
        }

        .text-right {
            text-align: right;
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            font-size: 1.1rem;
            font-weight: bold;
            margin-top: 8px;
        }

        .ticket-footer {
            text-align: center;
            font-size: 0.78rem;
            color: #555;
            margin-top: 15px;
        }

        /* Botones de acción no imprimibles */
        .actions-bar {
            margin-top: 20px;
            display: flex;
            gap: 10px;
            font-family: 'Segoe UI', sans-serif;
        }

        .btn-action {
            padding: 10px 18px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            border: none;
            transition: opacity 0.2s;
        }

        .btn-print {
            background: #10b981;
            color: white;
        }

        .btn-back {
            background: #2563eb;
            color: white;
        }

        .btn-action:hover {
            opacity: 0.9;
        }

        /* Ocultar elementos en la impresión en papel */
        @media print {
            body {
                background: #ffffff;
                padding: 0;
            }
            .ticket-paper {
                box-shadow: none;
                border-top: none;
                width: 100%;
            }
            .actions-bar {
                display: none;
            }
        }
    </style>
</head>
<body>

    <div class="ticket-paper">
        <div class="ticket-header">
            <div class="ticket-title">🍟 PAPITAS BROS 🍟</div>
            <div class="ticket-subtitle">RUC: 1790012345001</div>
            <div class="ticket-subtitle">Comprobante de Venta</div>
        </div>

        <div class="ticket-line"></div>

        <div class="ticket-info"><strong>N° Pedido:</strong> #00<%= pedido.getIdPedido() %></div>
        <div class="ticket-info"><strong>Fecha:</strong> <%= (pedido.getFechaPedido() != null) ? sdf.format(pedido.getFechaPedido()) : "N/A" %></div>
        <div class="ticket-info"><strong>Cliente:</strong> <%= (pedido.getClienteNombre() != null && !pedido.getClienteNombre().trim().isEmpty()) ? pedido.getClienteNombre() : "Consumidor Final" %></div>
        <div class="ticket-info"><strong>C.I./RUC:</strong> <%= (pedido.getCedula() != null && !pedido.getCedula().trim().isEmpty()) ? pedido.getCedula() : "9999999999" %></div>

        <div class="ticket-line"></div>

        <table class="table-items">
            <% 
                if (pedido.getDetalles() != null && !pedido.getDetalles().isEmpty()) {
                    for (DetallePedido dp : pedido.getDetalles()) {
                        String nombreProducto = (dp.getProducto() != null) ? dp.getProducto().getNombre() : "Producto";
            %>
            <tr>
                <td><%= dp.getCantidad() %>x <%= nombreProducto %></td>
                <td class="text-right">$<%= String.format("%.2f", dp.getSubtotal()) %></td>
            </tr>
            <% 
                    }
                } 
            %>
        </table>

        <div class="ticket-line"></div>

        <div class="total-row">
            <span>TOTAL:</span>
            <span>$<%= String.format("%.2f", pedido.getTotal()) %></span>
        </div>

        <div class="ticket-line"></div>

        <div class="ticket-footer">
            ¡Gracias por preferir Papitas Bros!<br>
            Conserve este ticket para retirar su orden.
        </div>
    </div>

    <!-- Botones de Interacción -->
    <div class="actions-bar">
        <button onclick="window.print()" class="btn-action btn-print">🖨️ Imprimir Ticket</button>
        <a href="<%=contextPath%>/ClienteServlet?accion=verMenu" class="btn-action btn-back">← Menú Principal</a>
    </div>

</body>
</html>