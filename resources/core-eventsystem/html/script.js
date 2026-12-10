const eventMenu = document.getElementById("eventMenu");
const eventAdminMenu = document.getElementById("eventAdminMenu");
const startBtn = document.getElementById("startBtn");
const closeBtn = document.getElementById("closeBtn");
const closeJoinPhaseBtn = document.getElementById("closeJoinPhaseBtn");
const closeEventBtn = document.getElementById("closeEventBtn");
const closeAdminBtn = document.getElementById("closeAdminBtn");

let timeout;
let notificationQueue = [];
let isShowingNotification = false;
let globalAnnouncementQueue = [];
let isShowingGlobalAnnouncement = false;

function showNextNotification() {
    if (notificationQueue.length === 0) {
        isShowingNotification = false;
        return;
    }

    isShowingNotification = true;
    const message = notificationQueue.shift();
    const notification = document.getElementById("notification");
    const notificationMessage = document.getElementById("notificationMessage");

    notificationMessage.textContent = message;
    notification.classList.add("show");

    clearTimeout(timeout);

    timeout = setTimeout(() => {
        notification.classList.remove("show");
        setTimeout(showNextNotification, 300);
    }, 5000);
}

function playGlobalAnnouncementSound() {
    if (typeof GetParentResourceName !== "function") {
        return;
    }

    fetch(`https://${GetParentResourceName()}/playGlobalAnnouncementSound`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    }).catch(() => {});
}

function showNextGlobalAnnouncement() {
    if (globalAnnouncementQueue.length === 0) {
        isShowingGlobalAnnouncement = false;
        return;
    }

    isShowingGlobalAnnouncement = true;
    const announcement = globalAnnouncementQueue.shift();
    const globalAnnouncement = document.getElementById("globalAnnouncement");
    const titleElement = document.getElementById("globalAnnouncementTitle");
    const messageElement = document.getElementById("globalAnnouncementMessage");

    titleElement.textContent = announcement.title;
    messageElement.textContent = announcement.message;
    globalAnnouncement.classList.add("show");
    playGlobalAnnouncementSound();

    setTimeout(() => {
        globalAnnouncement.classList.remove("show");
        setTimeout(showNextGlobalAnnouncement, 500);
    }, 6000); // Anzeigezeit für Global Announcements
}

function resetCreateMenuDefaults() {
    document.getElementById("eventName").value = "";
    document.getElementById("announcement").value = "";
    document.getElementById("joinTime").value = "5";
    document.getElementById("eventMode").value = "1vs1";
    document.getElementById("eventMap").value = "br_hafen";
}

window.addEventListener("message", function(event) {
    const data = event.data;

    if (data.action === "open") {
        resetCreateMenuDefaults();
        eventAdminMenu.classList.remove("show");
        eventMenu.classList.add("show");
        return;
    }

    if (data.action === "close") {
        eventMenu.classList.remove("show");
        eventAdminMenu.classList.remove("show");
        return;
    }

    if (data.action === "openEventMenu") {
        const eventData = data.data || {};
        const adminEventName = document.getElementById("adminEventName");
        const adminEventMode = document.getElementById("adminEventMode");
        const adminEventMap = document.getElementById("adminEventMap");
        const adminJoinStatus = document.getElementById("adminJoinStatus");
        const adminEventStatus = document.getElementById("adminEventStatus");
        const adminParticipantCount = document.getElementById("adminParticipantCount");
        const participantList = document.getElementById("participantList");

        if (adminEventName) {
            adminEventName.textContent = eventData.eventName || "Kein Event aktiv";
        }
        if (adminEventMode) {
            adminEventMode.textContent = eventData.modeLabel || "-";
        }
        if (adminEventMap) {
            adminEventMap.textContent = eventData.mapLabel || "-";
        }
        if (adminJoinStatus) {
            adminJoinStatus.textContent = eventData.joinOpen ? "Offen" : "Geschlossen";
        }
        if (adminEventStatus) {
            adminEventStatus.textContent = eventData.eventStatus || "Kein Event aktiv";
        }
        if (adminParticipantCount) {
            adminParticipantCount.textContent = (eventData.participants || []).length;
        }

        if (participantList) {
            participantList.innerHTML = "";

            const participants = eventData.participants || [];
            if (participants.length === 0) {
                participantList.innerHTML = "<p>Keine Teilnehmer</p>";
            } else {
                participants.forEach(participant => {
                    const item = document.createElement("div");
                    item.className = "participant-item";
                    item.innerHTML = `<span>ID ${participant.id}</span><span>${participant.name}</span>`;
                    participantList.appendChild(item);
                });
            }
        }

        eventAdminMenu.classList.add("show");

        return;
    }

    if (data.action === "closeEventMenu") {
        eventAdminMenu.classList.remove("show");
        return;
    }

    if (data.action === "showGlobalAnnouncement") {
        if (data.message && data.message.toString().trim() !== "") {
            globalAnnouncementQueue.push({ title: data.title || "", message: data.message.toString() });
            if (!isShowingGlobalAnnouncement) {
                showNextGlobalAnnouncement();
            }
        }
        return;
    }

    if (data.action === "showNotification") {
        if (!data.message || data.message.toString().trim() === "") {
            return;
        }

        notificationQueue.push(data.message.toString());
        if (!isShowingNotification) {
            showNextNotification();
        }
        return;
    }
});

startBtn.addEventListener("click", function() {
    const eventName = document.getElementById("eventName").value || "";
    const announcement = document.getElementById("announcement").value || "";
    const joinTime = document.getElementById("joinTime").value || "5";
    const modeId = document.getElementById("eventMode").value;
    const mapId = document.getElementById("eventMap").value;

    if (!eventName || eventName.trim() === "") {
        alert("Bitte gib einen Eventnamen ein!");
        return;
    }

    if (!announcement || announcement.trim() === "") {
        alert("Bitte gib ein Announcement ein!");
        return;
    }

    fetch(`https://${GetParentResourceName()}/createEvent`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({
            eventName: eventName,
            announcement: announcement,
            joinTime: joinTime,
            modeId: modeId,
            mapId: mapId
        })
    });

    resetCreateMenuDefaults();
});

closeBtn.addEventListener("click", function() {
    fetch(`https://${GetParentResourceName()}/closeMenu`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});

closeJoinPhaseBtn.addEventListener("click", function() {
    fetch(`https://${GetParentResourceName()}/closeJoinPhase`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});

closeEventBtn.addEventListener("click", function() {
    fetch(`https://${GetParentResourceName()}/closeEventFromMenu`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});

closeAdminBtn.addEventListener("click", function() {
    fetch(`https://${GetParentResourceName()}/closeMenu`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});

document.addEventListener("keydown", function(event) {
    if (event.key === "Escape") {
        if (eventMenu.classList.contains("show") || eventAdminMenu.classList.contains("show")) {
            fetch(`https://${GetParentResourceName()}/closeMenu`, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({})
            });
        }
    }
});