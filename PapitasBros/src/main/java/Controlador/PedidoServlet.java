package controlador;

import DAO.PedidoDAO;
import modelo.DetallePedido;
import modelo.Pedido;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/PedidoServlet")
public class PedidoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        
        String accion = request.getParameter("accion");

        if ("confirmarPedido".equals(accion)) {
            List<DetallePedido> carrito = (List<DetallePedido>) session.getAttribute("carrito");
            Double total = (Double) session.getAttribute("totalCarrito");

            if (carrito != null && !carrito.isEmpty()) {
                Pedido p = new Pedido();
                
                // Sanitización de parámetros recibidos
                String cliente = request.getParameter("txtCliente");
                String cedula = request.getParameter("txtCedula");
                
                p.setClienteNombre((cliente != null && !cliente.trim().isEmpty()) ? cliente.trim() : "Consumidor Final");
                p.setCedula((cedula != null && !cedula.trim().isEmpty()) ? cedula.trim() : "9999999999");
                p.setEstado("Pendiente");
                p.setFechaPedido(new Timestamp(System.currentTimeMillis()));
                
                // Cálculo de respaldo del total
                double totalCalculado = 0.0;
                for (DetallePedido det : carrito) {
                    totalCalculado += det.getSubtotal();
                }
                p.setTotal((total != null && total > 0) ? total : totalCalculado);
                p.setDetalles(carrito);

                PedidoDAO dao = new PedidoDAO();
                int idGenerado = dao.registrarPedido(p);

                if (idGenerado > 0) {
                    p.setIdPedido(idGenerado);
                    
                    // Almacenar en atributos/sesión para el recibo
                    session.setAttribute("ultimoPedido", p);
                    request.setAttribute("pedido", p);
                    
                    // Vaciar el carrito
                    session.removeAttribute("carrito");
                    session.removeAttribute("totalCarrito");

                    // Redirección directa hacia la plantilla del recibo
                    request.getRequestDispatcher("recibo.jsp").forward(request, response);
                    return;
                }
            }
        }
        
        // Redirección por defecto si la lista de compras está vacía o hay un fallo
        response.sendRedirect(request.getContextPath() + "/ClienteServlet?accion=verMenu");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String accion = request.getParameter("accion");
        
        // Permite consultar un pedido específico por ID mediante una petición GET
        if ("verRecibo".equals(accion)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                PedidoDAO dao = new PedidoDAO();
                Pedido p = dao.obtenerPorId(id);
                
                if (p != null) {
                    request.setAttribute("pedido", p);
                    request.getRequestDispatcher("recibo.jsp").forward(request, response);
                    return;
                }
            } catch (Exception e) {
                System.err.println("Error al obtener recibo: " + e.getMessage());
            }
        }
        
        // Si no es 'verRecibo', procesar normalmente mediante doPost
        doPost(request, response);
    }
}