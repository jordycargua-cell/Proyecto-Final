package DAO;

import conexion.ConexionBD;
import modelo.DetallePedido;
import modelo.Pedido;
import modelo.Producto;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PedidoDAO {

    // Guarda la orden del cliente y genera las líneas de detalle
    public int registrarPedido(Pedido pedido) {
        int idGenerado = 0;
        String sqlPedido = "INSERT INTO pedidos (cliente_nombre, cedula, total, estado) VALUES (?, ?, ?, 'Pendiente')";
        String sqlDetalle = "INSERT INTO detalle_pedidos (id_pedido, id_producto, cantidad, precio_unitario) VALUES (?, ?, ?, ?)";
        
        Connection con = null;
        try {
            con = ConexionBD.getConexion();
            if (con != null) {
                con.setAutoCommit(false); // Transacción manual

                // Insertar cabecera del pedido
                PreparedStatement psPedido = con.prepareStatement(sqlPedido, Statement.RETURN_GENERATED_KEYS);
                psPedido.setString(1, pedido.getClienteNombre() != null ? pedido.getClienteNombre() : "Cliente General");
                psPedido.setString(2, pedido.getCedula() != null ? pedido.getCedula() : "S/N");
                psPedido.setDouble(3, pedido.getTotal());
                psPedido.executeUpdate();

                ResultSet rs = psPedido.getGeneratedKeys();
                if (rs.next()) {
                    idGenerado = rs.getInt(1);
                }

                // Insertar el detalle de los productos comprados
                if (idGenerado > 0 && pedido.getDetalles() != null) {
                    PreparedStatement psDetalle = con.prepareStatement(sqlDetalle);
                    for (DetallePedido det : pedido.getDetalles()) {
                        psDetalle.setInt(1, idGenerado);
                        psDetalle.setInt(2, det.getIdProducto());
                        psDetalle.setInt(3, det.getCantidad());
                        psDetalle.setDouble(4, det.getPrecioUnitario());
                        psDetalle.addBatch();
                    }
                    psDetalle.executeBatch();
                }

                con.commit(); // Confirmar cambios en la base de datos
            }
        } catch (SQLException e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            System.err.println("Error al registrar pedido: " + e.getMessage());
        } finally {
            if (con != null) {
                try {
                    con.close();
                } catch (SQLException e) {
                    System.err.println("Error al cerrar conexión: " + e.getMessage());
                }
            }
        }
        return idGenerado;
    }

    // Obtener un pedido específico por ID (necesario para recibos e historial)
    public Pedido obtenerPorId(int idPedido) {
        Pedido p = null;
        String sql = "SELECT * FROM pedidos WHERE id_pedido = ? OR id_pedidos = ?";
        
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, idPedido);
            ps.setInt(2, idPedido);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    p = new Pedido();
                    try {
                        p.setIdPedido(rs.getInt("id_pedido"));
                    } catch (SQLException ex) {
                        p.setIdPedido(rs.getInt("id_pedidos"));
                    }

                    try { p.setClienteNombre(rs.getString("cliente_nombre")); } catch (SQLException e) {}
                    try { p.setCedula(rs.getString("cedula")); } catch (SQLException e) {}

                    p.setFechaPedido(rs.getTimestamp("fecha_pedido"));
                    p.setTotal(rs.getDouble("total"));
                    p.setEstado(rs.getString("estado"));
                    p.setDetalles(obtenerDetallesPorPedido(p.getIdPedido()));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error al obtener pedido por ID: " + e.getMessage());
        }
        return p;
    }

    // Consulta órdenes pendientes para el cajero
    public List<Pedido> listarOrdenesPendientes() {
        List<Pedido> lista = new ArrayList<>();
        String sql = "SELECT * FROM pedidos WHERE LOWER(estado) = 'pendiente' ORDER BY id_pedido DESC";
        
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Pedido p = new Pedido();
                
                try {
                    p.setIdPedido(rs.getInt("id_pedido"));
                } catch (SQLException ex) {
                    p.setIdPedido(rs.getInt("id_pedidos"));
                }

                try { p.setClienteNombre(rs.getString("cliente_nombre")); } catch (SQLException e) {}
                try { p.setCedula(rs.getString("cedula")); } catch (SQLException e) {}

                p.setFechaPedido(rs.getTimestamp("fecha_pedido"));
                p.setTotal(rs.getDouble("total"));
                p.setEstado(rs.getString("estado"));
                
                p.setDetalles(obtenerDetallesPorPedido(p.getIdPedido()));
                lista.add(p);
            }
        } catch (SQLException e) {
            System.err.println("Error al listar pedidos pendientes: " + e.getMessage());
        }
        return lista;
    }

    // Consulta historial total de ventas realizadas
    public List<Pedido> listarTodasLasVentas() {
        List<Pedido> lista = new ArrayList<>();
        String sql = "SELECT * FROM pedidos ORDER BY id_pedido DESC";
        
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Pedido p = new Pedido();
                try {
                    p.setIdPedido(rs.getInt("id_pedido"));
                } catch (SQLException ex) {
                    p.setIdPedido(rs.getInt("id_pedidos"));
                }

                try { p.setClienteNombre(rs.getString("cliente_nombre")); } catch (SQLException e) {}
                try { p.setCedula(rs.getString("cedula")); } catch (SQLException e) {}

                p.setFechaPedido(rs.getTimestamp("fecha_pedido"));
                p.setTotal(rs.getDouble("total"));
                p.setEstado(rs.getString("estado"));
                p.setDetalles(obtenerDetallesPorPedido(p.getIdPedido()));
                lista.add(p);
            }
        } catch (SQLException e) {
            System.err.println("Error al listar historial de ventas: " + e.getMessage());
        }
        return lista;
    }

    // Cambiar estado a 'Atendido'
    public boolean marcarComoAtendido(int idPedido) {
        String sql = "UPDATE pedidos SET estado = 'Atendido' WHERE id_pedido = ? OR id_pedidos = ?";
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPedido);
            ps.setInt(2, idPedido);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error al actualizar estado del pedido: " + e.getMessage());
            return false;
        }
    }

    // Método auxiliar para consultar los productos de la orden
    private List<DetallePedido> obtenerDetallesPorPedido(int idPedido) {
        List<DetallePedido> detalles = new ArrayList<>();
        String sql = "SELECT d.*, p.nombre FROM detalle_pedidos d " +
                     "INNER JOIN productos p ON d.id_producto = p.id_producto " +
                     "WHERE d.id_pedido = ?";
        
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPedido);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DetallePedido det = new DetallePedido();
                    
                    try {
                        det.setIdDetalle(rs.getInt("id_detalle"));
                    } catch (SQLException ex) {
                        det.setIdDetalle(rs.getInt("id_detalle_pedido"));
                    }

                    det.setIdPedido(rs.getInt("id_pedido"));
                    det.setIdProducto(rs.getInt("id_producto"));
                    det.setCantidad(rs.getInt("cantidad"));
                    det.setPrecioUnitario(rs.getDouble("precio_unitario"));
                    
                    Producto prod = new Producto();
                    prod.setNombre(rs.getString("nombre"));
                    det.setProducto(prod);
                    
                    detalles.add(det);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error al obtener detalle del pedido: " + e.getMessage());
        }
        return detalles;
    }
}