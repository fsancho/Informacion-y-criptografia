/* La pieza «canal»: un dibujo que viaja por un cable con ruido (capítulo «Cuánto cabe en un cable»).

       :::pieza canal

   A la izquierda, lo que llega al repetir cada bit n veces y hacer caso a la mayoría. A la derecha, el gasto y el acierto de cada
   repetición, y la zona a la que se puede llegar según Shannon (verde).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('canal', function (div) {
        var D = ['000000000000000000000000', '001111000000000000111100', '010000100000000001000010', '010000011111111110000010', '001000000000000000000100', '000100100000000001001000', '000100110000000011001000', '000100000001100000001000', '000100000011110000001000', '000010010000000010010000', '000001001111111100100000', '000000110000000011000000', '000000001111111100000000', '000000000000000000000000'];
        var p = 0.1, n = 1, llega, num = window.mesaMensajes.numero, azar = Math.random;
        function h(q) { return q <= 0 || q >= 1 ? 0 : -q * Math.log2(q) - (1 - q) * Math.log2(1 - q); }
        function mayoria(m) { var s = 0, c = 1; for (var k = 0; k <= m; k++) { if (k > m / 2) { s += c * Math.pow(p, k) * Math.pow(1 - p, m - k); } c = c * (m - k) / (k + 1); } return s; }
        function mandar() { llega = D.map(function (f) { return f.split('').map(function (b) { var e = 0; for (var k = 0; k < n; k++) { e += azar() < p; } return 2 * e > n ? 1 - b : +b; }); }); }
        var mesa = window.mesaMensajes(div, {
            alto: function (ancho) { return ancho < 520 ? 400 : 230; },
            dibujar: function (g, ancho, alto, c) {
                var junto = ancho >= 520, w = junto ? (ancho * 0.5 - 14) / 24 : (ancho - 20) / 24, y0 = junto ? 26 : 6; if (!junto) { w = Math.min(w, 12); }
                var x0 = junto ? 6 : (ancho - 24 * w) / 2;
                D.forEach(function (f, j) { f.split('').forEach(function (b, i) { var v = llega[j][i], mal = v !== +b; g.fillStyle = mal ? (v ? c.rojo : '#f0c9c5') : v ? c.acento : '#f1f3f6'; g.fillRect(x0 + i * w, y0 + j * w, w - 0.6, w - 0.6); }); });
                var q = junto ? {izq: ancho * 0.5 + 44, der: ancho - 10, arr: 12, aba: alto - 26} : {izq: 44, der: ancho - 12, arr: 14 * w + 26, aba: alto - 24};
                q.x = [0, 1]; q.y = [-6, 0]; q.nx = 'bits útiles por bit mandado'; q.ny = null;
                var C = 1 - h(p), e = window.mesaMensajes.ejes(g, c, q);
                g.fillStyle = 'rgba(46,125,79,0.16)'; g.fillRect(e.x(0), q.arr, e.x(C) - e.x(0), q.aba - q.arr); g.strokeStyle = c.verde; g.lineWidth = 2; g.beginPath(); g.moveTo(e.x(C), q.arr); g.lineTo(e.x(C), q.aba); g.stroke();
                g.fillStyle = c.texto; g.textAlign = 'right'; [0, -2, -4, -6].forEach(function (k) { g.fillText(k ? '10' + ({2: '⁻²', 4: '⁻⁴', 6: '⁻⁶'})[-k] : '1', q.izq - 5, e.y(k)); }); g.textAlign = 'center';
                window.mesaMensajes.recorta(g, q); for (var m = 1; m < 60; m += 2) { g.beginPath(); g.arc(e.x(1 / m), e.y(Math.log10(mayoria(m))), m === n ? 6 : 3, 0, 7); g.fillStyle = m === n ? c.rojo : c.acento; g.fill(); } g.restore();
            },
            info: function () {
                var mal = 0; D.forEach(function (f, j) { f.split('').forEach(function (b, i) { mal += llega[j][i] !== +b; }); });
                return 'Cada bit, <b>' + n + (n === 1 ? ' vez' : ' veces') + '</b>: han llegado mal ' + mal + ' de ' + 24 * 14 + '. A la derecha, en vertical, la probabilidad de que un bit llegue mal.<br>Repetir más baja el error y gasta más. Shannon: en toda la zona verde, hasta <b>' + num(1 - h(p), 2) + '</b>, se puede bajar el error <b>cuanto se quiera</b>.';
            },
            deslizadores: [['ruido', 0.01, 0.3, 0.01, p, function (v) { p = v; mandar(); }], ['repeticiones', 1, 15, 2, n, function (v) { n = v; mandar(); }]],
            botones: [['Mandarlo otra vez', mandar]]
        });
        mandar(); mesa.dibujar();
    });
})();
