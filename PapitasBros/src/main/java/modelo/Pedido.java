package modelo;

import java.io.Serializable;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class Pedido implements Serializable {

    private static final long serialVersionUID = 1L;

    private int idPedido;
    private String clienteNombre;
    private String cedula;
    private Timestamp fechaPedido;
    private double total;
    private String estado; // 'Pendiente' o 'Atendido'
    private List<DetallePedido> detalles = new ArrayList<>(); // Previene NullPointerException

    public Pedido() {
    }

    public Pedido(int idPedido, String clienteNombre, String cedula, Timestamp fechaPedido, double total, String estado) {
        this.idPedido = idPedido;
        this.clienteNombre = clienteNombre;
        this.cedula = cedula;
        this.fechaPedido = fechaPedido;
        this.total = total;
        this.estado = estado;
    }

    // Getters y Setters
    public int getIdPedido() { 
        return idPedido; 
    }
    
    public void setIdPedido(int idPedido) { 
        this.idPedido = idPedido; 
    }

    public String getClienteNombre() { 
        return clienteNombre; 
    }
    
    public void setClienteNombre(String clienteNombre) { 
        this.clienteNombre = clienteNombre; 
    }

    public String getCedula() { 
        return cedula; 
    }
    
    public void setCedula(String cedula) { 
        this.cedula = cedula; 
    }

    public Timestamp getFechaPedido() { 
        return fechaPedido; 
    }
    
    public void setFechaPedido(Timestamp fechaPedido) { 
        this.fechaPedido = fechaPedido; 
    }

    public double getTotal() { 
        return total; 
    }
    
    public void setTotal(double total) { 
        this.total = total; 
    }

    public String getEstado() { 
        return estado; 
    }
    
    public void setEstado(String estado) { 
        this.estado = estado; 
    }

    public List<DetallePedido> getDetalles() { 
        return detalles; 
    }
    
    public void setDetalles(List<DetallePedido> detalles) { 
        this.detalles = (detalles != null) ? detalles : new ArrayList<>(); 
    }

    // Métodos auxiliares de negocio
    
    /**
     * Agrega un detalle de producto al pedido
     */
    public void agregarDetalle(DetallePedido detalle) {
        if (this.detalles == null) {
            this.detalles = new ArrayList<>();
        }
        this.detalles.add(detalle);
    }

    /**
     * Recalcula automáticamente el total del pedido sumando el subtotal de cada ítem
     */
    public double calcularTotal() {
        double suma = 0.0;
        if (detalles != null) {
            for (DetallePedido det : detalles) {
                suma += det.getSubtotal();
            }
        }
        this.total = suma;
        return this.total;
    }

    @Override
    public String toString() {
        return "Pedido{" +
                "idPedido=" + idPedido +
                ", clienteNombre='" + clienteNombre + '\'' +
                ", cedula='" + cedula + '\'' +
                ", fechaPedido=" + fechaPedido +
                ", total=" + total +
                ", estado='" + estado + '\'' +
                ", numItems=" + (detalles != null ? detalles.size() : 0) +
                '}';
    }
}