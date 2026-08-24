<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="DAO.ProductoDAO"%>
<%@page import="modelo.Producto"%>
<%@page import="modelo.DetallePedido"%>
<%@page import="modelo.Pedido"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%
    String contextPath = request.getContextPath();

    List<Producto> listaProductos = (List<Producto>) request.getAttribute("listaProductos");
    if (listaProductos == null) {
        ProductoDAO pDao = new ProductoDAO();
        listaProductos = pDao.listar();
    }
    
    List<DetallePedido> carrito = (List<DetallePedido>) session.getAttribute("carrito");
    Double totalCarrito = (Double) session.getAttribute("totalCarrito");
    if (totalCarrito == null) totalCarrito = 0.0;

    // Recibo generado enviado tras completar el pedido
    Pedido recibo = (Pedido) request.getAttribute("reciboGenerado");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Papitas Bros - Menú Interactivo</title>
    <style>
        * { 
            margin: 0; 
            padding: 0; 
            box-sizing: border-box; 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
        }

        body { 
            background-color: #0f1115; 
            color: #ffffff; 
            min-height: 100vh; 
            padding: 25px 40px; 
        }

        /* Barra Superior (Navbar) ajustada al estilo de Principal.jsp */
        .navbar { 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            background: rgba(22, 27, 34, 0.8);
            backdrop-filter: blur(12px);
            border: 1px solid rgba(255, 255, 255, 0.08);
            padding: 16px 30px; 
            border-radius: 16px; 
            margin-bottom: 30px; 
            box-shadow: 0 10px 25px rgba(0,0,0,0.5); 
        }

        .navbar h1 { 
            font-size: 1.8rem; 
            font-weight: 800; 
            color: #ff5252;
            letter-spacing: -0.5px;
        }

        .btn-inicio { 
            background: rgba(255, 255, 255, 0.08); 
            color: #cbd5e1; 
            text-decoration: none; 
            padding: 9px 18px; 
            border-radius: 10px; 
            font-weight: 600; 
            border: 1px solid rgba(255, 255, 255, 0.1);
            transition: all 0.3s ease; 
        }

        .btn-inicio:hover { 
            background: rgba(255, 255, 255, 0.18); 
            color: #fff;
        }

        /* Distribución General */
        .main-container { 
            display: flex; 
            gap: 30px; 
            align-items: flex-start; 
        }

        .menu-section { 
            flex: 1; 
        }

        .section-title { 
            font-size: 1.5rem; 
            margin-bottom: 20px; 
            border-bottom: 2px solid #ff5252; 
            padding-bottom: 8px; 
            display: inline-block; 
            color: #f8fafc;
        }

        /* Rejilla de Productos */
        .products-grid { 
            display: grid; 
            grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); 
            gap: 22px; 
        }

        .card-product { 
            background: #161b22; 
            border: 1px solid rgba(255, 255, 255, 0.08); 
            border-radius: 16px; 
            overflow: hidden; 
            display: flex; 
            flex-direction: column; 
            justify-content: space-between; 
            transition: transform 0.3s ease, box-shadow 0.3s ease; 
        }

        .card-product:hover { 
            transform: translateY(-5px); 
            box-shadow: 0 12px 25px rgba(0,0,0,0.6); 
            border-color: rgba(255, 82, 82, 0.3);
        }

        .card-img { 
            width: 100%; 
            height: 150px; 
            object-fit: cover; 
            background-color: #0d1117;
        }

        .card-body { 
            padding: 16px; 
            display: flex; 
            flex-direction: column; 
            flex-grow: 1; 
            justify-content: space-between; 
        }

        .card-title { 
            font-size: 1.1rem; 
            font-weight: 700; 
            margin-bottom: 6px; 
            color: #f8fafc;
        }

        .card-desc { 
            font-size: 0.85rem; 
            color: #94a3b8; 
            margin-bottom: 14px; 
            line-height: 1.4; 
        }

        .card-footer { 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            margin-top: 10px; 
        }

        .price { 
            font-size: 1.25rem; 
            font-weight: 800; 
            color: #10b981; 
        }

        .btn-add { 
            background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%); 
            color: white; 
            text-decoration: none; 
            padding: 8px 14px; 
            border-radius: 8px; 
            font-size: 0.85rem; 
            font-weight: 600; 
            transition: all 0.2s; 
            box-shadow: 0 4px 12px rgba(37, 99, 235, 0.25);
        }

        .btn-add:hover { 
            opacity: 0.9;
            transform: translateY(-1px);
        }

        /* Sidebar Carrito */
        .cart-sidebar { 
            width: 360px; 
            background: #161b22; 
            border: 1px solid rgba(255, 255, 255, 0.08); 
            border-radius: 16px; 
            padding: 22px; 
            box-shadow: 0 10px 30px rgba(0,0,0,0.5); 
            position: sticky; 
            top: 25px; 
        }

        .cart-header { 
            font-size: 1.3rem; 
            font-weight: 700; 
            margin-bottom: 18px; 
            color: #f8fafc;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            padding-bottom: 10px;
        }

        .cart-items { 
            max-height: 230px; 
            overflow-y: auto; 
            margin-bottom: 15px; 
            padding-right: 5px; 
        }

        .cart-item { 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
            padding: 10px 0; 
            border-bottom: 1px solid rgba(255, 255, 255, 0.05); 
        }

        .cart-item-info { flex: 1; }
        .cart-item-title { font-size: 0.95rem; font-weight: 600; color: #e2e8f0; }
        .cart-item-sub { font-size: 0.8rem; color: #94a3b8; }
        .cart-item-price { font-weight: 700; color: #10b981; margin-left: 10px; }
        .cart-empty { color: #64748b; text-align: center; padding: 35px 0; font-size: 0.95rem; }
        
        .form-label { 
            font-size: 0.8rem; 
            color: #94a3b8; 
            display: block; 
            margin-top: 10px; 
            margin-bottom: 4px; 
            font-weight: 600;
        }

        .form-input { 
            width: 100%; 
            padding: 10px 12px; 
            background: #0d1117; 
            border: 1px solid #30363d; 
            color: white; 
            border-radius: 8px; 
            outline: none; 
            font-size: 0.85rem; 
            transition: border-color 0.2s;
        }

        .form-input:focus { 
            border-color: #2563eb; 
        }

        .cart-footer { 
            border-top: 1px solid rgba(255, 255, 255, 0.1); 
            padding-top: 16px; 
            margin-top: 15px; 
        }

        .total-row { 
            display: flex; 
            justify-content: space-between; 
            font-size: 1.3rem; 
            font-weight: 700; 
            margin-bottom: 15px; 
        }

        .btn-buy { 
            flex: 1; 
            background: linear-gradient(135deg, #10b981 0%, #059669 100%); 
            color: white; 
            border: none; 
            text-align: center; 
            padding: 12px; 
            border-radius: 8px; 
            font-weight: 700; 
            cursor: pointer; 
            transition: all 0.2s; 
            box-shadow: 0 4px 15px rgba(16, 185, 129, 0.3);
        }

        .btn-buy:hover { 
            opacity: 0.9; 
            transform: translateY(-1px);
        }

        .btn-clear { 
            background: rgba(239, 68, 68, 0.2); 
            color: #ef4444; 
            text-decoration: none; 
            padding: 12px; 
            border-radius: 8px; 
            font-weight: 600; 
            transition: 0.2s; 
            display: flex; 
            align-items: center; 
            justify-content: center; 
            border: 1px solid rgba(239, 68, 68, 0.3);
        }

        .btn-clear:hover { 
            background: #ef4444; 
            color: white; 
        }

        /* Modal Flotante de Recibo / Ticket impreso */
        .modal-overlay { 
            position: fixed; 
            top: 0; 
            left: 0; 
            width: 100%; 
            height: 100%; 
            background: rgba(0,0,0,0.85); 
            backdrop-filter: blur(5px);
            display: flex; 
            justify-content: center; 
            align-items: center; 
            z-index: 1000; 
        }

        .ticket-modal { 
            background: #ffffff; 
            color: #000000; 
            font-family: 'Courier New', Courier, monospace; 
            width: 340px; 
            padding: 25px; 
            border-radius: 8px; 
            box-shadow: 0 0 30px rgba(255,255,255,0.25); 
        }

        .ticket-line { 
            border-bottom: 1px dashed #000; 
            margin: 12px 0; 
        }

        .btn-close-modal { 
            background: #10b981; 
            color: white; 
            padding: 12px; 
            border-radius: 8px; 
            text-decoration: none; 
            display: block; 
            text-align: center; 
            margin-top: 18px; 
            font-weight: bold; 
            font-family: sans-serif; 
            transition: background 0.2s;
        }

        .btn-close-modal:hover {
            background: #059669;
        }
    </style>
</head>
<body>

    <!-- Encabezado Principal -->
    <div class="navbar">
        <h1>Papitas Bros 🍟</h1>
        <a href="<%=contextPath%>/Principal.jsp" class="btn-inicio">← Menú Principal</a>
    </div>

    <div class="main-container">
        <!-- Catálogo de Productos -->
        <div class="menu-section">
            <h2 class="section-title">Nuestros Platillos</h2>
            <div class="products-grid">
                <% 
                    if (listaProductos != null && !listaProductos.isEmpty()) {
                        for (Producto p : listaProductos) {
                %>
                <div class="card-product">
                    <img src="<%= (p.getImagenUrl() != null && !p.getImagenUrl().isEmpty()) ? p.getImagenUrl() : contextPath + "/img/default.png" %>" alt="<%= p.getNombre() %>" class="card-img">
                    <div class="card-body">
                        <div>
                            <h3 class="card-title"><%= p.getNombre() %></h3>
                            <p class="card-desc"><%= p.getDescripcion() %></p>
                        </div>
                        <div class="card-footer">
                            <span class="price">$<%= String.format("%.2f", p.getPrecio()) %></span>
                            <a href="<%=contextPath%>/ClienteServlet?accion=agregar&id=<%= p.getIdProducto() %>" class="btn-add">+ Agregar</a>
                        </div>
                    </div>
                </div>
                <% 
                        }
                    } else { 
                %>
                    <p style="color: #94a3b8;">No hay productos disponibles en el menú actualmente.</p>
                <% } %>
            </div>
        </div>

        <!-- Sidebar Carrito de Compras -->
        <div class="cart-sidebar">
            <div class="cart-header">🛒 Mi Carrito</div>

            <div class="cart-items">
                <% if (carrito != null && !carrito.isEmpty()) { 
                    for (DetallePedido item : carrito) {
                        String nombreProducto = (item.getProducto() != null) ? item.getProducto().getNombre() : "Producto";
                %>
                    <div class="cart-item">
                        <div class="cart-item-info">
                            <div class="cart-item-title"><%= nombreProducto %></div>
                            <div class="cart-item-sub">Cant: <%= item.getCantidad() %> x $<%= String.format("%.2f", item.getPrecioUnitario()) %></div>
                        </div>
                        <div class="cart-item-price">$<%= String.format("%.2f", item.getSubtotal()) %></div>
                    </div>
                <% 
                    }
                } else { 
                %>
                    <div class="cart-empty">El carrito está vacío</div>
                <% } %>
            </div>

            <% if (carrito != null && !carrito.isEmpty()) { %>
                <form action="<%=contextPath%>/ClienteServlet" method="POST">
                    <input type="hidden" name="accion" value="comprar">

                    <label class="form-label">Nombre del Cliente:</label>
                    <input type="text" name="clienteNombre" class="form-input" placeholder="Ej. Juan Pérez" required>

                    <label class="form-label">Cédula / CI:</label>
                    <input type="text" name="cedula" class="form-input" placeholder="Ej. 1726354890" required>

                    <div class="cart-footer">
                        <div class="total-row">
                            <span>Total:</span>
                            <span style="color: #10b981;">$<%= String.format("%.2f", totalCarrito) %></span>
                        </div>
                        <div style="display: flex; gap: 10px;">
                            <a href="<%=contextPath%>/ClienteServlet?accion=limpiar" class="btn-clear" title="Vaciar Carrito">🗑️</a>
                            <button type="submit" class="btn-buy">Confirmar Pedido</button>
                        </div>
                    </div>
                </form>
            <% } %>
        </div>
    </div>

    <!-- VENTANA MODAL (Comprobante impreso enviado a caja) -->
    <% if (recibo != null) { 
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm:ss");
    %>
    <div class="modal-overlay">
        <div class="ticket-modal">
            <div style="text-align: center;">
                <h2 style="font-size: 1.3rem;">🍟 PAPITAS BROS 🍟</h2>
                <p style="font-size: 0.8rem; margin-top: 4px;"><strong>COMPROBANTE DE PEDIDO</strong></p>
                <p style="font-size: 0.8rem;">N° Ticket: #<%= recibo.getIdPedido() %></p>
                <small style="font-size: 0.75rem;"><%= (recibo.getFechaPedido() != null) ? sdf.format(recibo.getFechaPedido()) : "" %></small>
            </div>

            <div class="ticket-line"></div>

            <p style="font-size: 0.85rem;"><strong>Cliente:</strong> <%= recibo.getClienteNombre() %></p>
            <p style="font-size: 0.85rem;"><strong>C.I.:</strong> <%= recibo.getCedula() %></p>

            <div class="ticket-line"></div>

            <table style="width: 100%; font-size: 0.85rem; border-collapse: collapse;">
                <% if (recibo.getDetalles() != null) {
                    for (DetallePedido dp : recibo.getDetalles()) { 
                        String itemNombre = (dp.getProducto() != null) ? dp.getProducto().getNombre() : "Producto";
                %>
                <tr>
                    <td style="padding: 2px 0;"><%= dp.getCantidad() %>x <%= itemNombre %></td>
                    <td style="text-align: right; padding: 2px 0;">$<%= String.format("%.2f", dp.getSubtotal()) %></td>
                </tr>
                <%  } 
                   } %>
            </table>

            <div class="ticket-line"></div>

            <div style="display: flex; justify-content: space-between; font-size: 1rem; font-weight: bold;">
                <span>TOTAL:</span>
                <span>$<%= String.format("%.2f", recibo.getTotal()) %></span>
            </div>

            <div class="ticket-line"></div>

            <p style="text-align: center; font-size: 0.8rem; font-weight: bold; color: #16a34a;">
                ¡Pedido enviado a Caja con éxito!
            </p>

            <a href="<%=contextPath%>/ClienteServlet" class="btn-close-modal">Aceptar / Realizar otro Pedido</a>
        </div>
    </div>
    <% } %>

</body>
</html>