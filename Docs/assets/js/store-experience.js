"use strict";
(() => {
    function start() {
        const config = window.SufoStore;
        if (!config) return;
        const $ = (id) => document.getElementById(id);
        const text = (value) => window.SofuLanguage?.text(value) || value;
        const tabs = { terminal: "On-Device (No PC)", direct: "Direct Install", pc: "Desktop (Mac · Win · Linux)", dns: "Enterprise & DNS" };
        for (const [key, label] of Object.entries(tabs)) {
            const tab = $("tab-" + key);
            if (tab) {
                const number = tab.querySelector("span");
                tab.replaceChildren();
                if (number) tab.append(number);
                tab.append(document.createTextNode(config.labels?.[label] || label));
            }
        }
        const ios = /iPhone|iPad|iPod/.test(navigator.userAgent) || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
        const recommended = $(ios ? "tab-terminal" : "tab-pc");
        if (recommended) {
            recommended.dataset.recommended = "true";
            recommended.title = "Recommended for this device";
            recommended.click();
        }
        document.documentElement.dataset.platform = ios ? "ios" : /Mac/.test(navigator.platform) ? "mac" : "pc";
        const sheet = $("store-install-sheet");
        if (sheet) {
            const local = document.createElement("p");
            local.id = "store-local-status";
            local.className = "fine";
            local.setAttribute("role", "status");
            local.textContent = "Checking your local store…";
            sheet.querySelector("#store-track-copy").after(local);
            const vpn = document.createElement("a");
            vpn.className = "button secondary";
            vpn.textContent = "Open LocalDevVPN";
            vpn.href = config.localVPNURL || "localdevvpn://";
            sheet.querySelector(".actions").prepend(vpn);
            async function detect() {
                try {
                    const url = new URL(config.localDetectionURL);
                    if (url.protocol !== "http:" || url.hostname !== "127.0.0.1" || url.port !== "8765" || url.pathname !== "/sufo-store-health") throw Error();
                    const response = await fetch(url, { credentials: "omit", cache: "no-store", referrerPolicy: "no-referrer", signal: AbortSignal.timeout(1800) });
                    const result = await response.json();
                    local.textContent = response.ok && result.service === config.brand && result.ready === true ? "Local store is ready" : "Open a-Shell to start your local store.";
                } catch {
                    local.textContent = "Open a-Shell to start your local store.";
                }
                window.SofuLanguage?.translate(local);
            }
            detect();
            sheet.addEventListener("toggle", (event) => { if (event.newState === "open") detect(); });
        }
        const host = document.querySelector("main");
        if (!host || !$("guided-install")) return;
        const queue = $("my-apps") || document.createElement("section");
        queue.replaceChildren();
        queue.className = "section-shell store-my-apps";
        queue.id = "my-apps";
        const title = document.createElement("h2");
        title.textContent = config.labels?.["My Apps"] || "My Apps";
        const note = document.createElement("p");
        note.textContent = "Saved on this device. Open the local store to see installation status.";
        const list = document.createElement("ul");
        list.className = "store-app-queue";
        queue.append(title, note, list);
        const guide = $("store-shortcuts");
        if (guide) guide.before(queue); else host.append(queue);
        let apps = [];
        try {
            const saved = JSON.parse(localStorage.getItem("sufostore-my-apps") || "[]");
            if (Array.isArray(saved)) apps = saved.filter((app) => typeof app.name === "string" && app.name.length <= 150).slice(0, 50);
        } catch {}
        function save() { try { localStorage.setItem("sufostore-my-apps", JSON.stringify(apps)); } catch {} }
        function render() {
            list.replaceChildren();
            if (!apps.length) {
                const empty = document.createElement("li");
                empty.textContent = "Choose an app to add it here.";
                list.append(empty);
            }
            for (const app of apps) {
                const row = document.createElement("li"), name = document.createElement("strong"), state = document.createElement("span"), label = document.createElement("label"), expiry = document.createElement("input"), remove = document.createElement("button");
                name.textContent = app.name;
                name.dataset.noI18n = "";
                const remaining = Date.parse(app.expiry) - Date.now();
                state.textContent = Number.isFinite(remaining) ? remaining <= 0 ? "Profile expired" : new Intl.RelativeTimeFormat(document.documentElement.lang, { numeric: "always" }).format(Math.ceil(remaining / 86400000), "day") : "Profile expiry not added";
                expiry.type = "datetime-local";
                expiry.value = typeof app.expiry === "string" ? app.expiry : "";
                label.textContent = "Expiry from your provisioning profile";
                label.append(expiry);
                expiry.onchange = () => { app.expiry = expiry.value; save(); render(); };
                remove.textContent = "Remove";
                remove.onclick = () => { apps = apps.filter((candidate) => candidate !== app); save(); render(); };
                row.append(name, state, label, remove);
                list.append(row);
            }
            window.SofuLanguage?.translate(queue);
        }
        document.addEventListener("sufostore:queue", ({ detail }) => {
            const name = detail?.name?.slice(0, 150);
            if (name && !apps.some((app) => app.name === name)) { apps.unshift({ name }); apps = apps.slice(0, 50); save(); render(); }
        });
        document.addEventListener("sofutest:language", render);
        document.addEventListener("visibilitychange", () => { if (!document.hidden) render(); });
        render();
        window.SofuLanguage?.translate(document.body);
    }
    if (window.SufoStore) start();
    else document.addEventListener("sufostore:ready", start, { once: true });
})();
