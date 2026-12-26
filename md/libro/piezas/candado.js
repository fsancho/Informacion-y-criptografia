/* La pieza «candado»: RSA con primos pequeños (capítulo «Un candado abierto»).

       :::pieza candado

   A la izquierda los mensajes de 0 a n − 1; a la derecha, en qué se convierte cada uno al elevarlo al cubo. Una raya por mensaje;
   el elegido, con su camino de vuelta.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('candado', function (div) {
        var P = [5, 7, 11, 17, 23], ip = 0, iq = 2, m = 7;
        function pot(b, e, n) { var r = 1; b %= n; while (e > 0) { if (e & 1) { r = r * b % n; } b = b * b % n; e >>= 1; } return r; }
        function datos() { var p = P[ip], q = P[iq], n = p * q, f = (p - 1) * (q - 1), d = 0; for (var x = 1; x < f; x++) { if (3 * x % f === 1) { d = x; } } return {p: p, q: q, n: n, f: f, d: d}; }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 250; },
            dibujar: function (g, ancho, alto, c) {
                var D = datos(), x1 = ancho * 0.2, x2 = ancho * 0.8, y = function (v) { return 20 + v / (D.n - 1) * (alto - 34); }; if (m >= D.n) { m = m % D.n; mesa.poner(0, m); }
                g.fillStyle = c.texto; g.fillText('mensaje', x1, 7); g.fillText('cifrado', x2, 7);
                var veces = {}; for (var v = 0; v < D.n; v++) { var w = pot(v, 3, D.n); veces[w] = (veces[w] || 0) + 1; g.strokeStyle = 'rgba(29,58,95,0.13)'; g.lineWidth = 1; g.beginPath(); g.moveTo(x1, y(v)); g.lineTo(x2, y(w)); g.stroke(); }
                for (var u = 0; u < D.n; u++) { g.fillStyle = c.acento; g.fillRect(x1 - 3, y(u) - 0.8, 6, 1.6); g.fillStyle = !veces[u] ? '#e3e6eb' : veces[u] > 1 ? c.rojo : c.acento; g.fillRect(x2 - 3, y(u) - 0.8, 6, 1.6); }
                var k = pot(m, 3, D.n); g.strokeStyle = c.rojo; g.lineWidth = 2.4; g.beginPath(); g.moveTo(x1, y(m)); g.lineTo(x2, y(k)); g.stroke();
                g.font = 'bold 14px system-ui, sans-serif'; g.fillStyle = c.rojo; g.textAlign = 'right'; g.fillText(m, x1 - 9, y(m)); g.textAlign = 'left'; g.fillText(k, x2 + 9, y(k)); g.textAlign = 'center';
            },
            info: function () {
                var D = datos(), k = pot(m, 3, D.n), t = 'Candado: n = ' + D.p + ' · ' + D.q + ' = <b>' + D.n + '</b>, y se eleva a <b>3</b>. ' + m + '³ deja resto <b>' + k + '</b>.<br>';
                return t + (D.p === D.q ? 'Los primos tienen que ser distintos.' : D.d ? 'Llave: se eleva a <b>' + D.d + '</b>. ' + k + '<sup>' + D.d + '</sup> deja resto <b>' + pot(k, D.d, D.n) + '</b>: el mensaje.' : 'Con estos primos el 3 no sirve: en rojo, cifrados a los que llegan <b>varios</b> mensajes. No hay llave.');
            },
            deslizadores: [['mensaje', 0, 100, 1, m, function (v) { m = v; }]],
            botones: [['Otro primo', function () { ip = (ip + 1) % P.length; if (ip === iq) { ip = (ip + 1) % P.length; } }], ['Otro segundo primo', function () { iq = (iq + 1) % P.length; if (ip === iq) { iq = (iq + 1) % P.length; } }]]
        });
        mesa.dibujar();
    });
})();
