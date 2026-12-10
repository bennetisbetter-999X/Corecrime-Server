const spawnMenu = document.getElementById('spawnMenu');
const spawnList = document.getElementById('spawnList');
const recordDuty = document.getElementById('recordDuty');
let pendingSpawns = [];
let acceptedRecord = false;

function renderSpawns(spawns){
    spawnList.innerHTML = '';
    spawns.forEach((spawn, index) => {
        const card = document.createElement('div');
        card.className = 'spawn-card';
        card.setAttribute('data-index', index + 1);
        card.innerHTML = `<div class="spawn-card-text"><h2>${spawn.label}</h2><p>${spawn.description || 'CORE CRIMELIFE Spawnpunkt'}</p></div><span class="spawn-arrow">▶</span>`;
        card.addEventListener('click', () => fetch(`https://${GetParentResourceName()}/selectSpawn`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({index:index+1})}));
        spawnList.appendChild(card);
    });
}

window.addEventListener('message', function(event) {
    const data = event.data || {};
    if (data.action === 'open') {
        pendingSpawns = data.spawns || [];
        renderSpawns(pendingSpawns);
        if (!acceptedRecord) {
            recordDuty.classList.add('show');
            spawnMenu.classList.remove('show');
        } else {
            spawnMenu.classList.add('show');
        }
    }
    if (data.action === 'close') { spawnMenu.classList.remove('show'); recordDuty.classList.remove('show'); }
});

document.getElementById('acceptRecord').addEventListener('click', () => {
    acceptedRecord = true;
    recordDuty.classList.remove('show');
    spawnMenu.classList.add('show');
    fetch(`https://${GetParentResourceName()}/recordAccepted`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({})});
});

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && acceptedRecord) fetch(`https://${GetParentResourceName()}/close`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({})});
});
