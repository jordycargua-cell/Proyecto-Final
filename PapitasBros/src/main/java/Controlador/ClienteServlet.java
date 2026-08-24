package controlador;

import DAO.PedidoDAO;
import DAO.ProductoDAO;
import modelo.DetallePedido;
import modelo.Pedido;
import modelo.Producto;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "ClienteServlet", urlPatterns = {"/ClienteServlet"})
public class ClienteServlet extends HttpServlet {

    private final ProductoDAO productoDAO = new ProductoDAO();
    private final PedidoDAO pedidoDAO = new PedidoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        HttpSession session = request.getSession();

        // Inicializar carrito en sesión si no existe
        List<DetallePedido> carrito = (List<DetallePedido>) session.getAttribute("carrito");
        if (carrito == null) {
            carrito = new ArrayList<>();
        }

        if (accion == null || accion.isEmpty() || "verMenu".equals(accion)) {
            // Cargar menú principal del cliente
            cargarMenu(request, response);

        } else if ("agregar".equals(accion)) {
            // Agregar ítem al carrito de compras
            try {
                int idProd = Integer.parseInt(request.getParameter("id"));
                Producto p = productoDAO.obtenerPorId(idProd);

                if (p != null) {
                    boolean encontrado = false;
                    for (DetallePedido item : carrito) {
                        if (item.getIdProducto() == idProd) {
                            item.setCantidad(item.getCantidad() + 1);
                            encontrado = true;
                            break;
                        }
                    }
                    if (!encontrado) {
                        DetallePedido nuevo = new DetallePedido();
                        nuevo.setIdProducto(p.getIdProducto());
                        nuevo.setProducto(p);
                        nuevo.setCantidad(1);
                        nuevo.setPrecioUnitario(p.getPrecio());
                        carrito.add(nuevo);
                    }
                }
                session.setAttribute("carrito", carrito);
                actualizarTotal(session, carrito);
            } catch (NumberFormatException e) {
                System.err.println("Error al procesar ID de producto: " + e.getMessage());
            }
            response.sendRedirect("ClienteServlet");

        } else if ("limpiar".equals(accion)) {
            // Vaciar el carrito de compras
            session.removeAttribute("carrito");
            session.removeAttribute("totalCarrito");
            response.sendRedirect("ClienteServlet");

        } else if ("comprar".equals(accion)) {
            // Procesar y guardar la orden en Base de Datos
            Double total = (Double) session.getAttribute("totalCarrito");
            String nombre = request.getParameter("clienteNombre");
            String cedula = request.getParameter("cedula");

            if (carrito != null && !carrito.isEmpty() && total != null && total > 0) {
                Pedido pedido = new Pedido();
                pedido.setClienteNombre((nombre != null && !nombre.trim().isEmpty()) ? nombre.trim() : "Cliente General");
                pedido.setCedula((cedula != null && !cedula.trim().isEmpty()) ? cedula.trim() : "S/N");
                pedido.setTotal(total);
                pedido.setEstado("Pendiente");
                pedido.setFechaPedido(new Timestamp(System.currentTimeMillis()));
                pedido.setDetalles(new ArrayList<>(carrito));

                // Registrar en BD y obtener ID generado
                int numRecibo = pedidoDAO.registrarPedido(pedido);

                if (numRecibo > 0) {
                    pedido.setIdPedido(numRecibo);

                    // 1. Pasa como atributo para el Modal de 'cliente_menu.jsp'
                    request.setAttribute("reciboGenerado", pedido);
                    
                    // 2. Guarda en sesión por si se redirige a 'recibo.jsp'
                    session.setAttribute("ultimoPedido", pedido);

                    // Limpiar carrito tras venta exitosa
                    session.removeAttribute("carrito");
                    session.removeAttribute("totalCarrito");

                    // Renderizar menú con el modal activo
                    cargarMenu(request, response);
                    return;
                }
            }
            response.sendRedirect("ClienteServlet");

        } else {
            cargarMenu(request, response);
        }
    }

    private void cargarMenu(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Producto> listaProductos = productoDAO.listar();
        request.setAttribute("listaProductos", listaProductos);
        request.getRequestDispatcher("cliente_menu.jsp").forward(request, response);
    }

    private void actualizarTotal(HttpSession session, List<DetallePedido> carrito) {
        double total = 0;
        for (DetallePedido item : carrito) {
            total += item.getSubtotal();
        }
        session.setAttribute("totalCarrito", total);
    }
}