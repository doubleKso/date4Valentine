/* ============================================
   Valentine's Day Date — React-style App
   ============================================ */

// ─── State ──────────────────────────────────
const state = {
    screen: 'ask',      // 'ask' | 'congrats'
    dodgeCount: 0,
};

// ─── Dodge Hint Messages ────────────────────
const dodgeMessages = [
    "Hmm… that button seems shy! 🙈",
    "Nope! Try again~ 😜",
    "You can't escape love! 💕",
    "The button says NO to No! 😂",
    "Almost… just kidding! 🤭",
    "That button has other plans~ ✨",
    "Nice try, but love always wins! 💖",
    "It's running away from you! 🏃‍♂️💨",
    "Give up and press Yes already! 🥰",
    "The universe wants you to say Yes! 🌌💗",
];

// ─── Floating Hearts ────────────────────────
function createFloatingHearts() {
    const container = document.getElementById('hearts-bg');
    const hearts = ['💕', '💖', '💗', '💝', '💘', '🩷', '♥️', '🌸', '✨'];

    for (let i = 0; i < 20; i++) {
        const span = document.createElement('span');
        span.className = 'floating-heart';
        span.textContent = hearts[Math.floor(Math.random() * hearts.length)];
        span.style.left = Math.random() * 100 + '%';
        span.style.setProperty('--duration', (8 + Math.random() * 10) + 's');
        span.style.setProperty('--delay', (Math.random() * 10) + 's');
        span.style.fontSize = (0.9 + Math.random() * 1.2) + 'rem';
        container.appendChild(span);
    }
}

// ─── Sparkles on Card ───────────────────────
function addSparkles(card) {
    const positions = [
        { top: '8%', left: '10%' },
        { top: '5%', right: '12%' },
        { top: '45%', right: '5%' },
        { bottom: '10%', left: '8%' },
        { bottom: '15%', right: '15%' },
    ];

    positions.forEach((pos, i) => {
        const dot = document.createElement('div');
        dot.className = 'sparkle';
        Object.assign(dot.style, pos);
        dot.style.animationDelay = (i * 0.3) + 's';
        card.appendChild(dot);
    });
}

// ─── Confetti Burst ─────────────────────────
function launchConfetti() {
    const canvas = document.createElement('canvas');
    canvas.id = 'confetti-canvas';
    document.body.appendChild(canvas);
    const ctx = canvas.getContext('2d');

    function resize() {
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;
    }
    resize();
    window.addEventListener('resize', resize);

    const pieces = [];
    const colors = ['#ff2d55', '#ff6b8a', '#ffc2d1', '#ff9eb5', '#ffb6c1',
        '#ff69b4', '#ff85a2', '#ffa0b4', '#e0264b', '#ffd1dc'];

    for (let i = 0; i < 150; i++) {
        pieces.push({
            x: canvas.width / 2,
            y: canvas.height / 2,
            vx: (Math.random() - 0.5) * 18,
            vy: (Math.random() - 0.7) * 18,
            w: 6 + Math.random() * 6,
            h: 4 + Math.random() * 4,
            color: colors[Math.floor(Math.random() * colors.length)],
            rotation: Math.random() * 360,
            rotationSpeed: (Math.random() - 0.5) * 12,
            gravity: 0.18 + Math.random() * 0.08,
            opacity: 1,
            decay: 0.003 + Math.random() * 0.004,
        });
    }

    function frame() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        let alive = false;

        pieces.forEach(p => {
            if (p.opacity <= 0) return;
            alive = true;
            p.x += p.vx;
            p.y += p.vy;
            p.vy += p.gravity;
            p.vx *= 0.99;
            p.rotation += p.rotationSpeed;
            p.opacity -= p.decay;

            ctx.save();
            ctx.translate(p.x, p.y);
            ctx.rotate((p.rotation * Math.PI) / 180);
            ctx.globalAlpha = Math.max(0, p.opacity);
            ctx.fillStyle = p.color;
            ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
            ctx.restore();
        });

        if (alive) {
            requestAnimationFrame(frame);
        } else {
            canvas.remove();
            window.removeEventListener('resize', resize);
        }
    }
    requestAnimationFrame(frame);
}

// ─── Render: Ask Screen ─────────────────────
function renderAsk() {
    const app = document.getElementById('app');

    app.innerHTML = `
        <div class="card" id="ask-card">
            <div class="gif-wrap">
                <img src="https://media.tenor.com/gUiu1zyxfzYAAAAi/bear-kiss-bear-kisses.gif"
                     alt="Cute bears kissing animation" loading="eager">
            </div>
            <h1 class="title">Will you be my Valentine?</h1>
            <p class="subtitle">I have something special to ask you… 💌</p>
            <div class="btn-row">
                <button class="btn btn-yes" id="yes-btn">
                    Yes <span class="btn-emoji">💖</span>
                </button>
                <button class="btn btn-no" id="no-btn">
                    No 😅
                </button>
            </div>
            <p class="dodge-hint" id="dodge-hint"></p>
        </div>
    `;

    addSparkles(document.getElementById('ask-card'));

    // Yes button
    document.getElementById('yes-btn').addEventListener('click', () => {
        state.screen = 'congrats';
        renderCongrats();
    });

    // No button — dodge on hover AND on touch
    const noBtn = document.getElementById('no-btn');

    function dodgeNoButton() {
        state.dodgeCount++;

        const pad = 20;
        const btnW = noBtn.offsetWidth;
        const btnH = noBtn.offsetHeight;
        const maxX = window.innerWidth - btnW - pad;
        const maxY = window.innerHeight - btnH - pad;
        const newX = pad + Math.random() * (maxX - pad);
        const newY = pad + Math.random() * (maxY - pad);

        noBtn.classList.add('dodging');
        noBtn.style.left = newX + 'px';
        noBtn.style.top = newY + 'px';

        // Show hint
        const hint = document.getElementById('dodge-hint');
        hint.textContent = dodgeMessages[(state.dodgeCount - 1) % dodgeMessages.length];
        hint.classList.add('visible');

        // After many tries, shrink the No button
        if (state.dodgeCount >= 3) {
            const shrink = Math.max(0.5, 1 - (state.dodgeCount - 3) * 0.1);
            noBtn.style.transform = `scale(${shrink})`;
        }
        if (state.dodgeCount >= 8) {
            noBtn.textContent = "Okay fine... 🥺";
            noBtn.addEventListener('click', () => {
                state.screen = 'congrats';
                renderCongrats();
            }, { once: true });
        }
    }

    noBtn.addEventListener('mouseenter', dodgeNoButton);
    noBtn.addEventListener('touchstart', (e) => {
        e.preventDefault();
        dodgeNoButton();
    }, { passive: false });
}

// ─── Render: Congrats Screen ────────────────
function renderCongrats() {
    const app = document.getElementById('app');

    app.innerHTML = `
        <div class="congrats-card" id="congrats-card">
            <div class="congrats-gif">
                <img src="https://media.tenor.com/tRAV_2x72_gAAAAi/love.gif"
                     alt="Love celebration animation" loading="eager">
            </div>
            <h1 class="congrats-title">Yayy!! 🎉💖</h1>
            <p class="congrats-sub">I knew you'd say yes!</p>
            <p class="congrats-msg">
                You just made me the <strong>happiest person</strong> in the world! 🥰<br>
                Get ready for the most amazing Valentine's Day ever! 🌹✨
            </p>
            <div class="date-info">
                <p><span class="emoji-label">📅</span> February 14, 2026</p>
                <p><span class="emoji-label">💝</span> It's a date!</p>
                <p><span class="emoji-label">🥰</span> Can't wait to see you!</p>
            </div>
        </div>
    `;

    addSparkles(document.getElementById('congrats-card'));
    launchConfetti();

    // Second confetti burst after a short delay
    setTimeout(launchConfetti, 1200);
}

// ─── Boot ───────────────────────────────────
document.addEventListener('DOMContentLoaded', () => {
    createFloatingHearts();
    renderAsk();
});
