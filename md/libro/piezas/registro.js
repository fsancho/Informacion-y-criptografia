/* La pieza «registro»: un registro de cinco casillas que fabrica bits (capítulo «Una máquina de fabricar claves»).

       :::pieza registro

   Se pulsan las casillas para cambiar el estado, y los enganches de debajo para elegir cuáles se suman. Un paso: sale el bit de
   la izquierda y entra por la derecha la suma.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('registro', function (div) {
        var L = 5, S = [1, 0, 0, 0, 0], T = [1, 0, 1, 0, 0], salida = [], geo;   // T[i]: si la casilla i entra en la suma (la 0 es la más vieja)
        function paso() { var n = 0; S.forEach(function (b, i) { n ^= b & T[i]; }); salida.push(S.shift()); S.push(n); }
        function ciclo() { var e = S.slice(), i = 0, v = {}; while (!(e.join('') in v)) { v[e.join('')] = i++; var n = 0; e.forEach(function (b, j) { n ^= b & T[j]; }); e = e.slice(1).concat(n); } return i - v[e.join('')]; }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 210; },
            dibujar: function (g, ancho, alto, c) {
                var w = 46, x0 = ancho / 2 - L * w / 2, y0 = 12; geo = {x0: x0, y0: y0, w: w};
                var suma = S.reduce(function (a, b, i) { return a ^ (b & T[i]); }, 0), ys = y0 + w + 48, xs = x0 + L * w + 34;
                g.strokeStyle = '#8a9099'; g.lineWidth = 1.5;
                g.beginPath(); g.moveTo(x0 + w / 2 - (w / 2), ys); g.lineTo(xs, ys); g.lineTo(xs, y0 + w / 2); g.lineTo(x0 + L * w + 4, y0 + w / 2); g.stroke();
                g.beginPath(); g.moveTo(x0 + L * w + 11, y0 + w / 2 - 5); g.lineTo(x0 + L * w + 3, y0 + w / 2); g.lineTo(x0 + L * w + 11, y0 + w / 2 + 5); g.stroke();
                g.beginPath(); g.moveTo(x0 - 4, y0 + w / 2); g.lineTo(x0 - 26, y0 + w / 2); g.moveTo(x0 - 19, y0 + w / 2 - 5); g.lineTo(x0 - 27, y0 + w / 2); g.lineTo(x0 - 19, y0 + w / 2 + 5); g.stroke();
                S.forEach(function (b, i) {
                    var x = x0 + i * w; g.fillStyle = b ? c.acento : '#f1f3f6'; g.fillRect(x + 2, y0, w - 4, w); g.strokeStyle = c.acento; g.lineWidth = 1; g.strokeRect(x + 2, y0, w - 4, w);
                    g.font = '20px system-ui, sans-serif'; g.fillStyle = b ? '#fff' : c.acento; g.fillText(b, x + w / 2, y0 + w / 2);
                    g.strokeStyle = T[i] ? c.rojo : c.gris; g.lineWidth = T[i] ? 2.5 : 1; g.beginPath(); g.moveTo(x + w / 2, y0 + w); g.lineTo(x + w / 2, ys); g.stroke();
                    g.beginPath(); g.arc(x + w / 2, y0 + w + 24, 8, 0, 7); g.fillStyle = T[i] ? c.rojo : '#fff'; g.fill(); g.stroke();
                });
                g.beginPath(); g.arc(xs, y0 + w + 20, 12, 0, 7); g.fillStyle = '#fff'; g.fill(); g.strokeStyle = c.acento; g.lineWidth = 1.2; g.stroke(); g.font = '14px system-ui, sans-serif'; g.fillStyle = c.acento; g.fillText(suma, xs, y0 + w + 20);
                var u = 11, por = Math.min(31, Math.floor((ancho - 16) / u)), v = salida.slice(-por * 3), X = (ancho - por * u) / 2;
                v.forEach(function (b, i) { g.fillStyle = b ? c.acento : '#e6e9ee'; g.fillRect(X + (i % por) * u, 134 + Math.floor(i / por) * 24, u - 1, 19); });
            },
            info: function () { var c = ciclo(), cero = S.every(function (b) { return !b; }); return (cero ? 'Todo ceros: de ahí no sale. ' : 'Con estos enganches se repite cada <b>' + c + '</b> ' + (c === 1 ? 'paso' : 'pasos') + (c === 31 ? ', que es lo máximo posible. ' : '. ')) + 'Bits fabricados: ' + salida.length + '.<br>Pulsa las casillas para cambiarlas y los círculos para poner o quitar enganches.'; },
            pulsar: function (x, y) { var i = Math.floor((x - geo.x0) / geo.w); if (i < 0 || i >= L) { return; } if (y < geo.y0 + geo.w) { S[i] ^= 1; salida = []; } else if (y < geo.y0 + geo.w + 44) { T[i] ^= 1; salida = []; } },
            mover: function () { if (salida.length >= 93) { salida = []; } paso(); return salida.length < 93; }, ritmo: 180,
            botones: [['Un paso', paso], ['31 pasos', function () { for (var i = 0; i < 31; i++) { paso(); } }], ['Vaciar', function () { salida = []; }]]
        });
        mesa.dibujar();
    });
})();
