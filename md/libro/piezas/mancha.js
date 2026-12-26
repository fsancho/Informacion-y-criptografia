/* La pieza «mancha»: tres números escondidos en siete puntos de una parábola (capítulo «Una mancha en el código»).

       :::pieza mancha

   Al pulsar un punto se borra o se estropea (se mueve de sitio). La pieza busca la parábola que pasa por más puntos: es el
   mensaje. Con demasiados daños, hay varias, o gana una falsa.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('mancha', function (div) {
        var N = 7, P = [6, 9, 11], y, estado, modo = 'borrar', azar = Math.random, geo;
        // P: los valores en x = 1, 2, 3; los otros cuatro puntos salen de la parábola que pasa por ellos
        function por(q, x) { return q[0][1] * (x - q[1][0]) * (x - q[2][0]) / ((q[0][0] - q[1][0]) * (q[0][0] - q[2][0])) + q[1][1] * (x - q[0][0]) * (x - q[2][0]) / ((q[1][0] - q[0][0]) * (q[1][0] - q[2][0])) + q[2][1] * (x - q[0][0]) * (x - q[1][0]) / ((q[2][0] - q[0][0]) * (q[2][0] - q[1][0])); }
        function base() { return [[1, P[0]], [2, P[1]], [3, P[2]]]; }
        function limpio() { y = []; estado = []; for (var x = 1; x <= N; x++) { y.push(por(base(), x)); estado.push(0); } }
        function vivos() { var v = []; for (var i = 0; i < N; i++) { if (estado[i] !== 1) { v.push([i + 1, y[i]]); } } return v; }
        function mejores() {
            var v = vivos(), R = [], max = 0; if (v.length < 3) { return {q: [], n: v.length}; }
            for (var a = 0; a < v.length; a++) { for (var b = a + 1; b < v.length; b++) { for (var d = b + 1; d < v.length; d++) {
                var q = [v[a], v[b], v[d]], n = v.filter(function (w) { return Math.abs(por(q, w[0]) - w[1]) < 1e-6; }).length;
                if (n > max) { max = n; R = []; }
                if (n === max && !R.some(function (r) { return [0, 4, 9].every(function (x) { return Math.abs(por(r, x) - por(q, x)) < 1e-6; }); })) { R.push(q); }
            } } } return {q: R, n: max};
        }
        function nuevo() { do { P = [0, 0, 0].map(function () { return 1 + Math.floor(9 * azar()); }); limpio(); } while (y.some(function (v) { return v < -14 || v > 24; })); }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 270; },
            dibujar: function (g, ancho, alto, c) {
                var q = {izq: 30, der: ancho - 10, arr: 8, aba: alto - 20, x: [0.4, N + 0.6], y: [-16, 26], nx: null, ny: null}, e = window.mesaMensajes.ejes(g, c, q); geo = e;
                g.fillStyle = 'rgba(29,58,95,0.05)'; g.fillRect(e.x(0.5), q.arr, e.x(3.5) - e.x(0.5), q.aba - q.arr);
                for (var x = 1; x <= N; x++) { g.fillStyle = c.texto; g.fillText(x, e.x(x), q.aba + 10); }
                g.textAlign = 'left'; g.fillText('los datos', e.x(0.5) + 5, q.arr + 9); g.fillText('los añadidos', e.x(3.5) + 5, q.arr + 9); g.textAlign = 'center';
                var m = mejores(); window.mesaMensajes.recorta(g, q);
                if (m.n >= 3) { m.q.slice(0, 6).forEach(function (r) { g.strokeStyle = m.q.length > 1 ? '#c9a227' : c.verde; g.lineWidth = m.q.length > 1 ? 1.2 : 2; g.beginPath(); for (var x = 0.4; x <= N + 0.6; x += 0.05) { g.lineTo(e.x(x), e.y(por(r, x))); } g.stroke(); }); }
                g.restore();
                y.forEach(function (v, i) { var X = e.x(i + 1), Y = e.y(v); if (estado[i] === 1) { g.strokeStyle = '#aab0ba'; g.lineWidth = 2; g.beginPath(); g.moveTo(X - 5, Y - 5); g.lineTo(X + 5, Y + 5); g.moveTo(X + 5, Y - 5); g.lineTo(X - 5, Y + 5); g.stroke(); return; } g.beginPath(); g.arc(X, Y, 6, 0, 7); g.fillStyle = estado[i] === 2 ? c.rojo : c.acento; g.fill(); });
            },
            info: function () {
                var m = mejores(), b = estado.filter(function (s) { return s === 1; }).length, f = estado.filter(function (s) { return s === 2; }).length, t = 'Borrados: ' + b + '. Falsos: ' + f + '. ';
                if (m.n < 3) { return t + 'Quedan menos de tres puntos: <b>cualquier parábola vale</b> y no se sabe nada.'; }
                if (m.q.length > 1) { return t + 'Hay <b>' + m.q.length + '</b> parábolas empatadas, con ' + m.n + ' puntos cada una: no se sabe cuál es.'; }
                var r = [1, 2, 3].map(function (x) { return Math.round(100 * por(m.q[0], x)) / 100; }), ok = r.every(function (v, i) { return Math.abs(v - P[i]) < 1e-6; });
                return t + 'La parábola que pasa por más puntos (' + m.n + ') da el mensaje <b>' + r.map(function (v) { return window.mesaMensajes.numero(v, Number.isInteger(v) ? 0 : 2); }).join(' · ') + '</b>' + (ok ? ', que es el bueno.' : ', que <b>no</b> es el que se mandó.');
            },
            pulsar: function (px, py) { var i = Math.round(geo.ax(px)) - 1; if (i < 0 || i >= N) { return; } var bueno = por(base(), i + 1); if (estado[i]) { estado[i] = 0; y[i] = bueno; } else if (modo === 'borrar') { estado[i] = 1; } else { estado[i] = 2; do { y[i] = Math.round(-10 + 30 * azar()); } while (Math.abs(y[i] - bueno) < 3); } },
            botones: [['Al pulsar: borrar', function (b) { modo = modo === 'borrar' ? 'falsear' : 'borrar'; b.textContent = 'Al pulsar: ' + modo; }], ['Limpiar', limpio], ['Otro mensaje', nuevo]]
        });
        limpio(); mesa.dibujar();
    });
})();
