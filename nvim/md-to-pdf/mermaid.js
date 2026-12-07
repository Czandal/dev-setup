// Mermaid support shared by config.js and book.js: a ```mermaid fence becomes a diagram.
// mermaid.min.js is downloaded by ./setup nvim (pinned, checksummed); without it fences stay code blocks.
const fs = require("fs");
const http = require("http");
const os = require("os");
const path = require("path");

const lib = path.join(
    process.env.XDG_DATA_HOME || path.join(os.homedir(), ".local", "share"),
    "md-to-pdf",
    "mermaid.min.js",
);

// md-to-pdf prints once the network is idle and does not await scripts, so rendering would race the
// PDF. The page therefore keeps a request to this tiny local server open until the diagrams are
// drawn (/wait is answered by /done, or after 30 s).
const pending = new Set();
const release = () => {
    for (const res of pending) res.end();
    pending.clear();
};
const server = http.createServer((req, res) => {
    if (req.url === "/done") {
        release();
        return res.end();
    }
    pending.add(res);
    setTimeout(() => res.end(), 30000).unref();
    res.on("close", () => pending.delete(res));
});
server.unref();
server.listen(0, "127.0.0.1");
const base = () => "http://127.0.0.1:" + server.address().port;

// Runs in the page before printing. A broken diagram keeps its source as a code block.
const init = () => `
(async () => {
    const blocks = Array.from(document.querySelectorAll("code.mermaid, code.language-mermaid"));
    if (!blocks.length || !window.mermaid) return;
    const base = ${JSON.stringify(base())};
    fetch(base + "/wait", { mode: "no-cors" }).catch(() => {});
    mermaid.initialize({ startOnLoad: false, theme: "neutral", securityLevel: "strict" });
    for (const code of blocks) {
        const pre = code.closest("pre") || code;
        const div = document.createElement("div");
        div.className = "mermaid";
        div.textContent = code.textContent; // drops highlight.js spans
        pre.replaceWith(div);
        try {
            await mermaid.run({ nodes: [div] });
        } catch (e) {
            div.replaceWith(pre);
            console.error("mermaid:", e && e.message);
        }
    }
    fetch(base + "/done", { mode: "no-cors" }).catch(() => {});
})();`;

module.exports = fs.existsSync(lib) ? [{ path: lib }, { get content() { return init(); } }] : [];
