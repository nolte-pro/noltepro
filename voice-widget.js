(function () {
  if (window.__nolteVoiceWidget) return;
  window.__nolteVoiceWidget = true;

  var API = "https://voice.noltepro.ru";
  var BTN_SIZE = 60;

  var btn = document.createElement("div");
  btn.innerHTML = "&#127908;";
  Object.assign(btn.style, {
    position: "fixed", right: "24px", bottom: "24px",
    width: BTN_SIZE + "px", height: BTN_SIZE + "px",
    borderRadius: "50%", background: "#1a5f4a", color: "#fff",
    fontSize: "26px", display: "flex", alignItems: "center",
    justifyContent: "center", cursor: "pointer", zIndex: 99999,
    boxShadow: "0 4px 14px rgba(0,0,0,.3)", userSelect: "none"
  });
  document.body.appendChild(btn);

  var panel = document.createElement("div");
  panel.textContent = "Нажмите, чтобы говорить";
  Object.assign(panel.style, {
    position: "fixed", right: "24px", bottom: (24 + BTN_SIZE + 10) + "px",
    maxWidth: "280px", padding: "10px 14px", borderRadius: "12px",
    background: "#fff", color: "#222", fontSize: "14px",
    boxShadow: "0 4px 14px rgba(0,0,0,.25)", zIndex: 99999,
    display: "none", lineHeight: "1.4"
  });
  document.body.appendChild(panel);

  function say(t) { panel.textContent = t; panel.style.display = "block"; }
  function hide() { panel.style.display = "none"; }

  var rec = null, chunks = [], busy = false;

  function encodeWav(samples, rate) {
    var n = samples.length, buf = new ArrayBuffer(44 + n * 2),
        v = new DataView(buf), i, s;
    function str(o, t) { for (var j = 0; j < t.length; j++) v.setUint8(o + j, t.charCodeAt(j)); }
    str(0, "RIFF"); v.setUint32(4, 36 + n * 2, true); str(8, "WAVE");
    str(12, "fmt "); v.setUint32(16, 16, true); v.setUint16(20, 1, true);
    v.setUint16(22, 1, true); v.setUint32(24, rate, true);
    v.setUint32(28, rate * 2, true); v.setUint16(32, 2, true);
    v.setUint16(34, 16, true); str(36, "data"); v.setUint32(40, n * 2, true);
    for (i = 0; i < n; i++) { s = Math.max(-1, Math.min(1, samples[i])); v.setInt16(44 + i * 2, s < 0 ? s * 32768 : s * 32767, true); }
    return buf;
  }

  async function blobToWav(blob) {
    var ab = await blob.arrayBuffer();
    var ctx = new (window.AudioContext || window.webkitAudioContext)();
    var audio = await ctx.decodeAudioData(ab);
    var src = audio.getChannelData(0);
    var k = Math.max(1, Math.round(audio.sampleRate / 16000));
    var out = [];
    for (var i = 0; i < src.length; i += k) out.push(src[i]);
    if (audio.numberOfChannels > 1) {
      var ch2 = audio.getChannelData(1);
      for (i = 0; i < out.length; i++) out[i] = (out[i] + ch2[i * k]) / 2;
    }
    ctx.close();
    return encodeWav(out, 16000);
  }

  async function send(blob) {
    busy = true;
    btn.style.background = "#c8842a";
    say("Обрабатываю запрос…");
    try {
      var wav = await blobToWav(blob);
      var fd = new FormData();
      fd.append("audio", new Blob([wav], { type: "audio/wav" }), "recording.wav");
      var r = await fetch(API + "/voice", { method: "POST", body: fd });
      if (!r.ok) {
        var t = "";
        try { t = (await r.json()).error || ""; } catch (e) {}
        say(t || "Сервер не ответил. Попробуйте ещё раз.");
        return;
      }
      var ct = r.headers.get("Content-Type") || "";
      if (ct.indexOf("audio") !== -1) {
        var url = URL.createObjectURL(await r.blob());
        say("Отвечаю голосом…");
        var a = new Audio(url);
        await a.play();
        hide();
      } else {
        var j = await r.json();
        say(j.reply || j.error || "Пустой ответ сервера.");
      }
    } catch (e) {
      say("Ошибка связи с сервером. Проверьте интернет.");
    } finally {
      busy = false;
      btn.style.background = "#1a5f4a";
      btn.innerHTML = "&#127908;";
    }
  }

  btn.addEventListener("click", function () {
    if (busy) return;
    if (rec && rec.state === "recording") { rec.stop(); return; }
    if (!navigator.mediaDevices || !window.MediaRecorder) {
      say("Браузер не поддерживает запись. Попробуйте Chrome.");
      return;
    }
    navigator.mediaDevices.getUserMedia({ audio: true }).then(function (stream) {
      chunks = [];
      rec = new MediaRecorder(stream);
      rec.ondataavailable = function (e) { if (e.data.size) chunks.push(e.data); };
      rec.onstop = function () {
        stream.getTracks().forEach(function (t) { t.stop(); });
        btn.innerHTML = "&#127908;";
        if (chunks.length) send(new Blob(chunks));
      };
      rec.start();
      btn.innerHTML = "&#9209;";
      say("Говорите! Нажмите ещё раз, чтобы отправить.");
    }).catch(function () {
      say("Нет доступа к микрофону. Разрешите его в настройках браузера.");
    });
  });
})();