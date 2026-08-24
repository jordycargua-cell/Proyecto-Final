<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Papitas Bros - Acceso Cajero</title>
    <link rel="stylesheet" type="text/css" href="<%=contextPath%>/css/estilos.css">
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
            display: flex; 
            justify-content: center; 
            align-items: center; 
            padding: 20px;
        }

        .login-card { 
            background: #161b22; 
            border: 1px solid rgba(255, 255, 255, 0.08); 
            border-radius: 16px; 
            max-width: 400px; 
            width: 100%; 
            padding: 35px 30px; 
            box-shadow: 0 12px 35px rgba(0,0,0,0.6); 
            position: relative;
            overflow: hidden;
        }

        /* Indicador superior estético */
        .login-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #ff5252, #2563eb);
        }

        .login-title { 
            text-align: center; 
            margin-bottom: 20px; 
            font-size: 1.6rem; 
            font-weight: 800; 
            color: #ffffff; 
        }

        /* Caja de credenciales de prueba */
        .credentials-info {
            background: rgba(37, 99, 235, 0.1);
            border: 1px solid rgba(37, 99, 235, 0.3);
            border-radius: 10px;
            padding: 12px 14px;
            margin-bottom: 20px;
            font-size: 0.85rem;
            color: #93c5fd;
            line-height: 1.5;
        }

        .credentials-info strong {
            color: #ffffff;
        }

        .form-group { 
            margin-bottom: 18px; 
        }

        .form-label { 
            display: block; 
            margin-bottom: 6px; 
            font-weight: 600; 
            font-size: 0.88rem; 
            color: #94a3b8; 
        }

        .form-input { 
            width: 100%; 
            padding: 12px; 
            background: #0d1117; 
            border: 1px solid #30363d; 
            color: #ffffff; 
            border-radius: 8px; 
            outline: none; 
            font-size: 0.95rem; 
            transition: border-color 0.2s, box-shadow 0.2s; 
        }

        .form-input:focus { 
            border-color: #2563eb; 
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.2);
        }

        .btn-submit { 
            width: 100%; 
            background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%); 
            color: #ffffff; 
            border: none; 
            padding: 12px; 
            border-radius: 8px; 
            font-weight: 700; 
            font-size: 1rem; 
            cursor: pointer; 
            transition: all 0.2s; 
            margin-top: 8px; 
            box-shadow: 0 4px 15px rgba(37, 99, 235, 0.3);
        }

        .btn-submit:hover { 
            opacity: 0.95;
            transform: translateY(-1px);
        }

        .alert-danger { 
            background-color: rgba(239, 68, 68, 0.15); 
            color: #fca5a5; 
            padding: 12px; 
            border-radius: 8px; 
            margin-bottom: 20px; 
            text-align: center; 
            border: 1px solid rgba(239, 68, 68, 0.3); 
            font-size: 0.88rem; 
        }

        .link-back { 
            display: block; 
            text-align: center; 
            margin-top: 22px; 
            color: #64748b; 
            text-decoration: none; 
            font-size: 0.9rem; 
            font-weight: 600;
            transition: color 0.2s; 
        }

        .link-back:hover { 
            color: #cbd5e1; 
        }
    </style>
</head>
<body>

    <div class="login-card">
        <h2 class="login-title">Acceso Cajero 🔐</h2>

        <!-- Credenciales requeridas -->
        <div class="credentials-info">
            🔑 <strong>Credenciales de Acceso:</strong><br>
            • <strong>Usuario:</strong> Palomo<br>
            • <strong>Contraseña:</strong> Deadpool
        </div>

        <%
            String msj = (String) request.getAttribute("mensajeError");
            if (msj != null) {
        %>
            <div class="alert-danger">
                <%= msj %>
            </div>
        <% } %>

        <form action="<%=contextPath%>/LoginCajeroServlet" method="POST">
            <input type="hidden" name="accion" value="ingresar">

            <div class="form-group">
                <label for="txtUsuario" class="form-label">Usuario:</label>
                <input type="text" id="txtUsuario" name="txtUsuario" class="form-input" value="Palomo" placeholder="Ingrese usuario" required autocomplete="off">
            </div>

            <div class="form-group">
                <label for="txtPassword" class="form-label">Contraseña:</label>
                <input type="password" id="txtPassword" name="txtPassword" class="form-input" value="Deadpool" placeholder="Ingrese contraseña" required>
            </div>

            <button type="submit" class="btn-submit">Ingresar al Sistema</button>
        </form>

        <a href="<%=contextPath%>/Principal.jsp" class="link-back">← Volver al inicio</a>
    </div>

    <script src="<%=contextPath%>/js/scripts.js"></script>
</body>
</html>