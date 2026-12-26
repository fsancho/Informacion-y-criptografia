/* La pieza «llaves»: un secreto que es la altura de una curva en el cero (capítulo «Que hagan falta tres»).

       :::pieza llaves

   Se pulsan las partes para juntarlas. Mientras falten, el deslizador mueve el secreto supuesto y siempre hay una curva que pasa
   por las partes. Cuando están todas las que hacen falta, la curva no se puede mover.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('llaves', function (div) {
        var k = 3, N = 5, y, dentro, supuesto = 10, secreto, geo, azar = Math.random;
        function pasa(q, x) { return q.reduce(function (s, a, i) { return s + q.reduce(function (p, b, j) { return i === j ? p : p * (x - b[0]) / (a[0] - b[0]); }, a[1]); }, 0); }
        function nuevo() {
            do { var q = [[0, 1 + Math.floor(19 * azar())]]; for (var i = 1; i < k; i++) { q.push([2 * i, 2 + 16 * azar()]); } y = []; for (var x = 1; x <= N; x++) { y.push(pasa(q, x)); } secreto = q[0][1]; } while (y.some(function (v) { return v < 0.5 || v > 19.5; }));
            dentro = Array(N).fill(false); dentro[1] = true;
        }
        function elegidas() { var v = []; for (var i = 0; i < N; i++) { if (dentro[i]) { v.push([i + 1, y[i]]); } } return v; }
        function curva() {
            var v = elegidas(); if (v.length >= k) { return v.slice(0, k); }
            var q = [[0, supuesto]].concat(v), libres = []; for (var i = N; i > 0; i--) { if (!dentro[i - 1]) { libres.push(i); } }
            while (q.length < k) { q.push([libres.shift(), 10 + (10 - supuesto) * 0.4]); } return q;
        }
        nuevo();
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 260; },
            dibujar: function (g, ancho, alto, c) {
                var q = {izq: 34, der: ancho - 10, arr: 8, aba: alto - 20, x: [-0.4, N + 0.5], y: [-1, 21], nx: null, ny: null}, e = window.mesaMensajes.ejes(g, c, q), v = elegidas(), hay = v.length >= k, Q = curva(); geo = e;
                for (var x = 0; x <= N; x++) { g.fillStyle = c.texto; g.fillText(x, e.x(x), q.aba + 10); }
                window.mesaMensajes.recorta(g, q);
                g.strokeStyle = c.rojo; g.lineWidth = 1; g.setLineDash([4, 3]); g.beginPath(); g.moveTo(e.x(0), q.arr); g.lineTo(e.x(0), q.aba); g.stroke(); g.setLineDash([]);
                if (!hay) { var guarda = supuesto; for (var s = 0; s <= 20; s += 2) { supuesto = s; var R = curva(); g.strokeStyle = 'rgba(140,146,156,0.35)'; g.lineWidth = 1; g.beginPath(); for (var t = 0; t <= N + 0.5; t += 0.1) { g.lineTo(e.x(t), e.y(pasa(R, t))); } g.stroke(); } supuesto = guarda; }
                g.strokeStyle = hay ? c.verde : c.acento; g.lineWidth = 2.2; g.beginPath(); for (var u = 0; u <= N + 0.5; u += 0.05) { g.lineTo(e.x(u), e.y(pasa(Q, u))); } g.stroke();
                g.beginPath(); g.arc(e.x(0), e.y(pasa(Q, 0)), 6, 0, 7); g.fillStyle = hay ? c.verde : c.rojo; g.fill(); g.restore();
                y.forEach(function (w, i) { var X = e.x(i + 1), Y = dentro[i] ? e.y(w) : q.aba - 12; g.beginPath(); g.arc(X, Y, 9, 0, 7); g.fillStyle = dentro[i] ? c.acento : '#fff'; g.fill(); g.strokeStyle = c.acento; g.lineWidth = 1.2; g.stroke(); g.fillStyle = dentro[i] ? '#fff' : c.acento; g.fillText(i + 1, X, Y); });
            },
            info: function () { var n = elegidas().length; return 'Hacen falta <b>' + k + '</b> partes, y hay <b>' + n + '</b>. ' + (n >= k ? 'La curva no se puede mover: el secreto es <b>' + secreto + '</b>.' : 'Mueve el deslizador: con el secreto en ' + Math.round(supuesto) + ' también hay una curva que pasa por lo que tienes.'); },
            pulsar: function (px) { var i = Math.round(geo.ax(px)) - 1; if (i >= 0 && i < N) { dentro[i] = !dentro[i]; } },
            deslizadores: [['secreto supuesto', 0, 20, 1, supuesto, function (v) { supuesto = v; }]],
            botones: [['Que basten dos', function (b) { k = k === 3 ? 2 : 3; b.textContent = k === 3 ? 'Que basten dos' : 'Que hagan falta tres'; nuevo(); }], ['Otro secreto', nuevo]]
        });
        mesa.dibujar();
    });
})();
