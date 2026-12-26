/* La pieza «mentira»: adivinar un número del 0 al 15 con siete preguntas, aunque una respuesta sea mentira (Introducción).

       :::pieza mentira

   Las preguntas son los siete bits del código de Hamming de cada número: «¿está tu número en esta lista?».  */
(function () {
    'use strict';
    window.libroPiezas.registrar('mentira', function (div) {
        var R = [];
        function palabra(n) { var d = [n >> 3 & 1, n >> 2 & 1, n >> 1 & 1, n & 1]; return [d[0] ^ d[1] ^ d[3], d[0] ^ d[2] ^ d[3], d[0], d[1] ^ d[2] ^ d[3], d[1], d[2], d[3]]; }
        var orden = [2, 4, 5, 6, 0, 1, 3];                                  // primero, los cuatro bits; luego, los tres de más
        function lee() { var w = Array(7).fill(0), s = 0; R.forEach(function (r, i) { w[orden[i]] = r; }); w.forEach(function (b, i) { if (b) { s ^= i + 1; } }); if (s) { w[s - 1] ^= 1; } return {n: 8 * w[2] + 4 * w[4] + 2 * w[5] + w[6], falla: s ? orden.indexOf(s - 1) : -1}; }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 176; },
            dibujar: function (g, ancho, alto, c) {
                var w = Math.min(46, (ancho - 20) / 7), x0 = (ancho - 7 * w) / 2, fin = R.length === 7 ? lee() : null;
                for (var i = 0; i < 7; i++) { var x = x0 + i * w; g.fillStyle = i < R.length ? (fin && fin.falla === i ? c.rojo : c.acento) : '#f1f3f6'; g.fillRect(x + 2, 4, w - 4, 26); g.strokeStyle = i === R.length ? c.rojo : c.gris; g.lineWidth = i === R.length ? 2 : 1; g.strokeRect(x + 2, 4, w - 4, 26); g.fillStyle = i < R.length ? '#fff' : c.texto; g.font = '13px system-ui, sans-serif'; g.fillText(i < R.length ? (R[i] ? 'sí' : 'no') : i + 1, x + w / 2, 18); }
                if (fin) { g.fillStyle = c.verde; g.font = 'bold 64px Georgia, serif'; g.fillText(fin.n, ancho / 2, 106); return; }
                var u = Math.min(62, (ancho - 16) / 8), X = (ancho - 8 * u) / 2; g.font = 'bold 18px system-ui, sans-serif';
                for (var n = 0; n < 16; n++) { var si = palabra(n)[orden[R.length]], a = X + (n % 8) * u, b = 50 + Math.floor(n / 8) * 58; g.fillStyle = si ? '#dfe7f1' : '#fff'; g.fillRect(a + 2, b, u - 4, 50); g.strokeStyle = si ? c.acento : '#eceef1'; g.lineWidth = 1; g.strokeRect(a + 2, b, u - 4, 50); g.fillStyle = si ? c.acento : '#d3d7dd'; g.fillText(n, a + u / 2, b + 26); }
            },
            info: function () {
                if (R.length < 7) { return 'Pregunta <b>' + (R.length + 1) + '</b> de 7: ¿está tu número entre los marcados?' + (R.length ? '' : ' (Puedes mentir <b>una</b> vez, donde quieras.)'); }
                var f = lee(); return 'Tu número es el <b>' + f.n + '</b>. ' + (f.falla < 0 ? 'Y no has mentido.' : 'Y has mentido en la respuesta <b>' + (f.falla + 1) + '</b>.');
            },
            botones: [['Sí', function () { if (R.length < 7) { R.push(1); } }], ['No', function () { if (R.length < 7) { R.push(0); } }], ['Empezar', function () { R = []; }]]
        });
        mesa.dibujar();
    });
})();
