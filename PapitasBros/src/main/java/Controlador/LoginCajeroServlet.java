package controlador;

import DAO.UsuarioDAO;
import modelo.Usuario;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LoginCajeroServlet", urlPatterns = {"/LoginCajeroServlet"})
public class LoginCajeroServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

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
        String user = request.getParameter("txtUsuario");
        String pass = request.getParameter("txtPassword");

        HttpSession session = request.getSession();

        if ("ingresar".equals(accion) || (user != null && pass != null)) {

            // 1. Verificación primaria contra credenciales requeridas
            boolean credencialValida = "Palomo".equalsIgnoreCase(user) && "Deadpool".equals(pass);
            Usuario cajero = null;

            if (credencialValida) {
                cajero = new Usuario();
                cajero.setNombre("Palomo");
            } else {
                // 2. Consulta en BD como respaldo
                cajero = usuarioDAO.validar(user, pass);
            }

            if (cajero != null || credencialValida) {
                // Guardar nombre/objeto en sesión para dar acceso en CajeroServlet
                session.setAttribute("cajeroLogueado", "Palomo");
                
                // Redirigir al panel principal del cajero
                response.sendRedirect("CajeroServlet?accion=pendientes");
            } else {
                request.setAttribute("mensajeError", "Usuario o contraseña incorrectos.");
                request.getRequestDispatcher("login_cajero.jsp").forward(request, response);
            }

        } else if ("cerrarSesion".equals(accion)) {
            session.removeAttribute("cajeroLogueado");
            session.invalidate();
            response.sendRedirect("login_cajero.jsp");

        } else if ("atenderPedido".equals(accion)) {
            // Delegar acción directamente a CajeroServlet
            String idPedido = request.getParameter("idPedido");
            response.sendRedirect("CajeroServlet?accion=atender&id=" + idPedido);

        } else {
            response.sendRedirect("login_cajero.jsp");
        }
    }
}