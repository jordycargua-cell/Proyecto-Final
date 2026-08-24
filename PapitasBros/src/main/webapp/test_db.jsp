<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="conexion.ConexionBD"%>
<%@page import="DAO.ProductoDAO"%>
<%@page import="modelo.Producto"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Crear Tabla y Poblar Datos</title>
</head>
<body style="background: #111; color: #fff; font-family: sans-serif; padding: 20px;">
    <h2>Creando tabla e insertando platillos...</h2>
    <%
        try (Connection con = ConexionBD.getConexion()) {
            if (con != null) {
                Statement st = con.createStatement();
                
                // 1. Crear la tabla si no existe
                String createTable = "CREATE TABLE IF NOT EXISTS productos ("
                        + "id_producto INT AUTO_INCREMENT PRIMARY KEY, "
                        + "nombre VARCHAR(100) NOT NULL, "
                        + "descripcion TEXT, "
                        + "precio DECIMAL(10,2) NOT NULL, "
                        + "imagen_url VARCHAR(255)"
                        + ")";
                st.executeUpdate(createTable);

                // 2. Limpiar registros viejos
                st.executeUpdate("DELETE FROM productos");
                
                // 3. Insertar los 10 productos
                String sql = "INSERT INTO productos (nombre, descripcion, precio, imagen_url) VALUES (?, ?, ?, ?)";
                PreparedStatement ps = con.prepareStatement(sql);
                
                String[][] datos = {
                    {"Papas Clásicas", "Papas fritas crujientes sazonadas con sal marina", "2.50", "https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=500"},
                    {"Salchipapa Especial", "Papas fritas con salchicha premium y salsas", "3.50", "https://images.unsplash.com/photo-1585109649139-366815a0d713?w=500"},
                    {"Papas Queso & Bacon", "Bañadas en salsa de queso cheddar y tocineta", "4.50", "https://images.unsplash.com/photo-1585109649139-366815a0d713?w=500"},
                    {"Hamburguesa Clásica", "Carne de res, queso cheddar, lechuga y tomate", "4.50", "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500"},
                    {"Burger BBQ Bacon", "Carne de res, bacon crujiente y cebolla caramelizada", "5.50", "https://images.unsplash.com/photo-1586190848861-99aa4a171e90?w=500"},
                    {"Hot Dog Gigante", "Salchicha gigante, papas al hilo y salsas especiales", "3.00", "https://images.unsplash.com/photo-1619740455993-9e612b1af08a?w=500"},
                    {"Nuggets de Pollo (8 pcs)", "Pechuga empanizada crujiente con salsa a elección", "3.80", "https://images.unsplash.com/photo-1562967914-608f82629710?w=500"},
                    {"Alitas BBQ (6 pcs)", "Alitas bañadas en salsa BBQ artesanal", "4.80", "https://images.unsplash.com/photo-1527477396000-e27163b481c2?w=500"},
                    {"Gaseosa Personal", "Lata helada de 355ml (varios sabores)", "1.50", "https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=500"},
                    {"Milkshake Chocolate", "Batido cremoso de chocolate con crema batida", "2.80", "https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=500"}
                };

                for (String[] p : datos) {
                    ps.setString(1, p[0]);
                    ps.setString(2, p[1]);
                    ps.setDouble(3, Double.parseDouble(p[2]));
                    ps.setString(4, p[3]);
                    ps.executeUpdate();
                }
                out.print("<h3 style='color: #10b981;'>¡Tabla creada y 10 Platillos insertados con éxito!</h3>");
            }
        } catch (Exception e) {
            out.print("<h3 style='color: #ef4444;'>Error: " + e.getMessage() + "</h3>");
        }

        // Probar la lectura desde ProductoDAO
        ProductoDAO dao = new ProductoDAO();
        List<Producto> lista = dao.listar();
        out.print("<p><strong>Total registrado en la base de datos:</strong> " + lista.size() + "</p>");
    %>
    <br><br>
    <a href="ClienteServlet" style="color: #60a5fa; font-size: 1.2rem; font-weight: bold;">Ver el Menú de Clientes →</a>
</body>
</html>