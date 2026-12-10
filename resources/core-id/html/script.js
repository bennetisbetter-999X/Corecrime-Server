let timeout;

window.addEventListener("message", function(event) {

    if (event.data.action === "showId") {

        const notification = document.getElementById("notification");
        const playerId = document.getElementById("playerId");

        playerId.textContent = event.data.id;

        notification.classList.add("show");

        clearTimeout(timeout);

        timeout = setTimeout(() => {
            notification.classList.remove("show");
        }, 5000);
    }
});