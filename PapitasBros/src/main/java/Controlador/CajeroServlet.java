package controlador;

import DAO.PedidoDAO;
import modelo.Pedido;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/CajeroServlet")
public class CajeroServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Control de seguridad: Verificar si el cajero ha iniciado sesión
        HttpSession session = request.getSession();
        String usuario = (String) session.getAttribute("cajeroLogueado");
        
        if (usuario == null) {
            request.setAttribute("mensajeError", "Debe iniciar sesión para acceder al panel del cajero.");
            request.getRequestDispatcher("login_cajero.jsp").forward(request, response);
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null) {
            accion = "pendientes";
        }

        PedidoDAO dao = new PedidoDAO();

        switch (accion) {
            // 2. Marcar pedido como completado/atendido
            case "atender":
                try {
                    int idPedido = Integer.parseInt(request.getParameter("id"));
                    dao.marcarComoAtendido(idPedido);
                } catch (Exception e) {
                    System.err.println("Error al marcar pedido atendido: " + e.getMessage());
                }
                response.sendRedirect("CajeroServlet?accion=pendientes");
                break;

            // 3. Ver detalle o imprimir recibo de un pedido
            case "verRecibo":
                try {
                    int idRecibo = Integer.parseInt(request.getParameter("id"));
                    Pedido p = dao.obtenerPorId(idRecibo);
                    request.setAttribute("pedido", p);
                    request.getRequestDispatcher("recibo.jsp").forward(request, response);
                } catch (Exception e) {
                    response.sendRedirect("CajeroServlet?accion=pendientes");
                }
                break;

            // 4. Mostrar Historial de Ventas (Atendidas)
            case "ventas":
                List<Pedido> listaVentas = dao.listarTodasLasVentas();
                request.setAttribute("listaVentas", listaVentas);
                request.getRequestDispatcher("cajero_ventas.jsp").forward(request, response);
                break;

            // 5. Cerrar Sesión del Cajero
            case "cerrarSesion":
                session.removeAttribute("cajeroLogueado");
                session.invalidate();
                response.sendRedirect(request.getContextPath() + "/Principal.jsp");
                break;

            // 6. Por defecto: Mostrar Órdenes Pendientes
            case "pendientes":
            default:
                List<Pedido> listaPendientes = dao.listarOrdenesPendientes();
                request.setAttribute("listaPendientes", listaPendientes);
                request.getRequestDispatcher("cajero_ordenes.jsp").forward(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}