// Reads the invite after # (format v1, InviteLink.cs). It never leaves the browser: nothing here sends a request.
"use strict";
(function () {
  const byId = id => document.getElementById(id);
  const damaged = "This invite link is damaged. Ask the host to copy it again.";

  function read(text) {
    let invite;
    try {
      const bytes = Uint8Array.from(atob(text.replace(/-/g, "+").replace(/_/g, "/")), c => c.charCodeAt(0));
      invite = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(bytes));
    } catch { return { problem: damaged }; }
    if (invite === null || typeof invite !== "object" || !Number.isInteger(invite.v) || invite.v < 1) return { problem: damaged };
    if (invite.v > 1) return { problem: "This invite needs a newer page. Ask the host for the current address." };
    if (["126", "132", "150"].includes(invite.line)) return { problem: "This invite is for another version of the game (line " + invite.line + "), not 3.12." };
    const valid = invite.line === "312" && /^p312-v[0-9]+\.[0-9]+\.[0-9]+$/.test(invite.tag) && /^[A-Za-z0-9.-]{1,253}$/.test(invite.host) &&
      Number.isInteger(invite.port) && invite.port >= 1 && invite.port <= 65535 && /^[0-9A-Fa-f]{64}$/.test(invite.pin) &&
      /^[A-Za-z0-9](?:[A-Za-z0-9 ._-]{0,38}[A-Za-z0-9])?$/.test(invite.name);
    return valid ? { invite } : { problem: damaged };
  }

  function show() {
    const text = location.hash.slice(1).replace(/\/+$/, "");
    const { invite, problem } = text ? read(text) : {};
    byId("problem").hidden = !problem;
    byId("problem").textContent = problem || "";
    byId("join").hidden = !invite;
    byId("title").textContent = invite ? "Join " + invite.name : "Amberline 312 Player";
    if (!invite) return;
    byId("lead").textContent = "You are invited to " + invite.name + " (" + invite.host + "), a League of Legends 3.12 server. Continue only if you know the host.";
    byId("open").href = "amberline-312-player:" + text;
    byId("link").value = location.href;
  }

  byId("link").addEventListener("focus", event => event.target.select());
  byId("copy").addEventListener("click", async () => {
    byId("link").select();
    try { await navigator.clipboard.writeText(byId("link").value); byId("copy").textContent = "Copied"; } catch { /* the link stays selected */ }
  });
  window.addEventListener("hashchange", show);
  show();
})();
