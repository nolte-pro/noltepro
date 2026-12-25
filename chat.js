(function () {
  if (document.getElementById("nolte-chat-btn")) return;
  var css = document.createElement("style");
  css.textContent =
    "#nolte-chat-btn{position:fixed;right:20px;bottom:20px;z-index:9999;width:60px;height:60px;border-radius:50%;" +
    "background:#b8860b;color:#fff;font-size:28px;border:none;cursor:pointer;box-shadow:0 4px 14px rgba(0,0,0,.4)}" +
    "#nolte-chat-panel{position:fixed;right:20px;bottom:90px;z-index:9999;width:360px;max-width:90vw;height:480px;" +
    "max-height:70vh;background:#1a1a1a;color:#f5f0e6;border-radius:12px;display:none;flex-direction:column;" +
    "box-shadow:0 8px 30px rgba(0,0,0,.5);font-family:Georgia,serif;overflow:hidden}" +
    "#nolte-chat-head{background:#b8860b;padding:12px 16px;font-weight:bold}" +
    "#nolte-chat-log{flex:1;overflow-y:auto;padding:12px;font-size:14px;line-height:1.4}" +
    ".nolte-msg{margin:8px 0;padding:8px 12px;border-radius:10px;max-width:85%}" +
    ".nolte-user{background:#2e2e2e;margin-left:auto}" +
    ".nolte-bot{background:#33302a}" +
    "#nolte-chat-form{display:flex;border-top:1px solid #444}" +
    "#nolte-chat-input{flex:1;background:#111;color:#fff;border:none;padding:10px;font-size:14px;outline:none}" +
    "#nolte-chat-send{background:#b8860b;color:#fff;border:none;padding:0 16px;cursor:pointer}";
  document.head.appendChild(css);
  var btn = document.createElement("button");
  btn.id = "nolte-chat-btn"; btn.textContent = "💬";
  var panel = document.createElement("div");
  panel.id = "nolte-chat-panel";
  panel.innerHTML =
    '<div id="nolte-chat-head">Консультант Nolte Küchen</div>' +
    '<div id="nolte-chat-log"></div>' +
    '<form id="nolte-chat-form"><input id="nolte-chat-input" placeholder="Ваш вопрос..." autocomplete="off">' +
    '<button id="nolte-chat-send" type="submit">→</button></form>';
  document.body.appendChild(btn); document.body.appendChild(panel);
  var log = panel.querySelector("#nolte-chat-log");
  var hist = [];
  function addMsg(text, who) {
    var d = document.createElement("div");
    d.className = "nolte-msg nolte-" + who; d.textContent = text;
    log.appendChild(d); log.scrollTop = log.scrollHeight;
  }
  addMsg("Здравствуйте! Я текстовый консультант кухонь Nolte. Спросите о моделях, материалах, ценах или отправьте заявку.", "bot");
  btn.addEventListener("click", function () {
    panel.style.display = panel.style.display === "flex" ? "none" : "flex";
  });
  panel.querySelector("#nolte-chat-form").addEventListener("submit", function (e) {
    e.preventDefault();
    var input = panel.querySelector("#nolte-chat-input");
    var text = input.value.trim(); if (!text) return;
    input.value = ""; addMsg(text, "user");
    fetch("https://voice.noltepro.ru/chat", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ message: text, history: hist })
    }).then(function (r) { return r.json(); })
      .then(function (d) {
        addMsg(d.reply || "Не удалось получить ответ.", "bot");
        hist.push({ role: "user", text: text }, { role: "assistant", text: d.reply || "" });
      })
      .catch(function () { addMsg("Проблема со связью. Попробуйте ещё раз.", "bot"); });
  });
})();
