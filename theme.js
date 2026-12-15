/* SAMP-Style Chat: Timestamps + Scroll */
(function() {
  // Guard against multiple script loads from refreshThemes()
  if (window.__sampThemeLoaded) return;
  window.__sampThemeLoaded = true;

  // ── Server time offset (seconds) sent by sv_theme.lua ──────────────
  var serverTimeOffsetSeconds = 0;

  window.addEventListener('message', function(e) {
    var data = e.data || e.detail;
    if (!data) return;

    // Handle server time sync from cl_config.lua → SendNUIMessage
    if (data.type === 'SET_TIME_OFFSET') {
      serverTimeOffsetSeconds = data.offsetSeconds || 0;
      return;
    }

    // ── Timestamp injection ─────────────────────────────────────────
    if (data.type !== 'ON_MESSAGE' || !data.message) return;

    // Noclip: no "X joined." / "X left." messages in the chat
    var rawText = (data.message.args || []).join(' ').replace(/\^[0-9]/g, '').replace(/<[^>]*>/g, '').trim();
    if (rawText.length < 80 && (/^[*\s]*\S+ joined\.?\s*$/i.test(rawText) || /^[*\s]*\S+ left\.?\s*$/i.test(rawText) || / a (rejoint|quitté) le serveur\.?\s*$/i.test(rawText))) {
      e.stopImmediatePropagation();
      return;
    }

    // Per-message guard: only timestamp once
    if (data.message._ts) return;
    data.message._ts = true;

    var ts = getTimestamp();
    var msg = data.message;

    if (msg.template) {
      // bw_chat templates: <div style="..."> text {0} {1} </div>
      // Insert timestamp right after the first '>'
      var idx = msg.template.indexOf('>');
      if (idx >= 0) {
        msg.template =
          msg.template.substring(0, idx + 1) +
          '<span class="chat-ts">' + ts + '</span>' +
          msg.template.substring(idx + 1);
      } else {
        msg.template = '<span class="chat-ts">' + ts + '</span>' + msg.template;
      }
    } else if (msg.args && msg.args.length > 0) {
      msg.args[0] = ts + msg.args[0];
    }
  }, true);

  // ── Timestamp helper – uses server-adjusted time ────────────────────
  function getTimestamp() {
    var d = new Date(Date.now() + serverTimeOffsetSeconds * 1000);
    return '[' +
      String(d.getHours()).padStart(2, '0')   + ':' +
      String(d.getMinutes()).padStart(2, '0') + ':' +
      String(d.getSeconds()).padStart(2, '0') + '] ';
  }

  // ── Mousewheel scroll on chat messages area ──────────────────────────
  function setupScroll() {
    var msgs = document.querySelector('.chat-messages');
    if (!msgs) {
      setTimeout(setupScroll, 500);
      return;
    }
    if (msgs.__scrollAttached) return;
    msgs.__scrollAttached = true;
    msgs.addEventListener('wheel', function(e) {
      e.preventDefault();
      msgs.scrollTop += (e.deltaY > 0 ? 80 : -80);
    }, { passive: false });
  }
  setupScroll();

})();
