package DAO;

import conexion.ConexionBD;
import modelo.Usuario;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UsuarioDAO {

    /**
     * Valida las credenciales ingresadas.
     * Soporta credenciales directas (Palomo / Deadpool) y verificación en la BD.
     */
    public Usuario validar(String user, String pass) {
        if (user == null || pass == null) return null;
        
        user = user.trim();
        pass = pass.trim();

        // 1. Acceso directo de respaldo (Hardcoded para Pruebas)
        if (user.equalsIgnoreCase("Palomo") && pass.equals("Deadpool")) {
            Usuario u = new Usuario();
            u.setIdUsuario(1);
            u.setUsername("Palomo");
            u.setPassword("Deadpool");
            u.setNombre("Palomo");
            u.setRol("CAJERO");
            return u;
        }

        // 2. Validación dinámica en Base de Datos
        String sql = "SELECT * FROM usuarios WHERE (LOWER(username) = LOWER(?) OR LOWER(usuario) = LOWER(?)) AND password = ?";
        
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, user);
            ps.setString(2, user);
            ps.setString(3, pass);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapearUsuario(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error SQL en validar usuario: " + e.getMessage());
        }

        return null;
    }

    /**
     * Obtiene un usuario por su ID
     */
    public Usuario obtenerPorId(int idUsuario) {
        String sql = "SELECT * FROM usuarios WHERE id_usuario = ? OR id = ?";
        
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, idUsuario);
            ps.setInt(2, idUsuario);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapearUsuario(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error al obtener usuario por ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Método auxiliar para mapear el ResultSet de forma tolerante a nombres de columnas.
     */
    private Usuario mapearUsuario(ResultSet rs) throws SQLException {
        Usuario u = new Usuario();

        // Mapeo de ID
        try {
            u.setIdUsuario(rs.getInt("id_usuario"));
        } catch (SQLException e) {
            try { u.setIdUsuario(rs.getInt("id")); } catch (SQLException ex) { u.setIdUsuario(0); }
        }

        // Mapeo de Username
        try {
            u.setUsername(rs.getString("username"));
        } catch (SQLException e) {
            try { u.setUsername(rs.getString("usuario")); } catch (SQLException ex) { u.setUsername(""); }
        }

        // Mapeo de Password
        try { u.setPassword(rs.getString("password")); } catch (SQLException e) { u.setPassword(""); }

        // Mapeo de Nombre
        try { u.setNombre(rs.getString("nombre")); } catch (SQLException e) { u.setNombre(u.getUsername()); }

        // Mapeo de Rol
        try { u.setRol(rs.getString("rol")); } catch (SQLException e) { u.setRol("CAJERO"); }

        return u;
    }
}