// Confirmación dinámica antes de vaciar el carrito de compras
document.addEventListener("DOMContentLoaded", function () {
    
    // Asignar evento al botón de vaciar carrito si existe en la página
    const btnLimpiar = document.querySelector(".btn-limpiar-cart");
    if (btnLimpiar) {
        btnLimpiar.addEventListener("click", function (event) {
            if (!confirm("¿Estás seguro de que deseas vaciar todos los productos del carrito?")) {
                event.preventDefault(); // Cancela la acción si presiona Cancelar
            }
        });
    }

    // Validación rápida antes de enviar el formulario del cajero
    const formLogin = document.querySelector("form[action='LoginCajeroServlet']");
    if (formLogin) {
        formLogin.addEventListener("submit", function (e) {
            const userInput = document.getElementById("txtUsuario");
            const passInput = document.getElementById("txtPassword");

            if (userInput.value.trim() === "" || passInput.value.trim() === "") {
                e.preventDefault();
                alert("Por favor completa el usuario y la contraseña para ingresar.");
            }
        });
    }
});