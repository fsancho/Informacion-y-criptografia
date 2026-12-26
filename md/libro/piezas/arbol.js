/* La pieza «arbol»: el código de Huffman, unión a unión (capítulo «Escribir con menos»).

       :::pieza arbol

   Abajo, las letras con las veces que salen. Cada paso une los dos grupos que menos pesan. Al acabar se leen los códigos: el 0,
   a la izquierda; el 1, a la derecha.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('arbol', function (div) {
        var T = ['ABRACADABRA', 'ENEREENVENENE', 'ABCDEFGH', 'AAAAAAAAAAAAAAAB'], cual = 0, raices, num = window.mesaMensajes.numero;
        function empezar() {
            var v = {}; T[cual].split('').forEach(function (c) { v[c] = (v[c] || 0) + 1; });
            raices = Object.keys(v).sort().map(function (c) { return {s: c, p: v[c], h: 0}; });
        }
        function dos() {
            var o = raices.slice().sort(function (a, b) { return a.p - b.p || a.h - b.h || (primera(a) < primera(b) ? -1 : 1); }); return [o[0], o[1]];
        }
        function primera(n) { return n.s || primera(n.a); }
        function unir() {
            if (raices.length < 2) { return false; }
            var d = dos(), i = raices.indexOf(d[0]); raices[i] = {a: d[0], b: d[1], p: d[0].p + d[1].p, h: 1 + Math.max(d[0].h, d[1].h)};
            raices.splice(raices.indexOf(d[1]), 1); return raices.length > 1;
        }
        function hojas(n, pre, lista) { if (n.s) { lista.push([n.s, n.p, pre]); } else { hojas(n.a, pre + '0', lista); hojas(n.b, pre + '1', lista); } return lista; }
        function codigos() { return raices.length > 1 ? null : hojas(raices[0], '', []); }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 290; },
            dibujar: function (g, ancho, alto, c) {
                var L = [], sig = raices.length > 1 ? dos() : [], H = Math.max(4, raices.reduce(function (m, n) { return Math.max(m, n.h); }, 0));
                raices.forEach(function (n) { hojas(n, '', []).forEach(function (h) { L.push(h[0]); }); });
                var paso = (ancho - 20) / L.length, k = 0, dy = (alto - 70) / H;
                function pinta(n) {
                    var x, y;
                    if (n.s) { x = 10 + paso * (k + 0.5); k++; y = alto - 26; } else { var a = pinta(n.a), b = pinta(n.b); x = (a.x + b.x) / 2; y = alto - 26 - n.h * dy;
                        g.strokeStyle = '#8f98a6'; g.lineWidth = 1.4; [[a, '0'], [b, '1']].forEach(function (q) { g.beginPath(); g.moveTo(x, y); g.lineTo(q[0].x, q[0].y - 13); g.stroke(); g.fillStyle = c.texto; g.font = '12px system-ui, sans-serif'; g.fillText(q[1], (x + q[0].x) / 2 + (q[1] === '0' ? -9 : 9), (y + q[0].y) / 2 - 8); }); }
                    var cerca = sig.indexOf(n) >= 0;
                    g.beginPath(); g.arc(x, y, 14, 0, 7); g.fillStyle = cerca ? c.rojo : n.s ? c.acento : '#fff'; g.fill(); g.strokeStyle = cerca ? c.rojo : c.acento; g.lineWidth = 1.5; g.stroke();
                    g.fillStyle = cerca || n.s ? '#fff' : c.acento; g.font = '12px system-ui, sans-serif'; g.fillText(n.p, x, y + 1);
                    if (n.s) { g.fillStyle = c.texto; g.font = 'bold 13px system-ui, sans-serif'; g.fillText(n.s, x, y + 21); }
                    return {x: x, y: y};
                }
                raices.forEach(pinta);
            },
            info: function () {
                var q = codigos(), n = T[cual].length;
                if (!q) { return '<b>' + T[cual] + '</b>. En rojo, los dos que menos pesan: son los siguientes en unirse.'; }
                var b = q.reduce(function (s, x) { return s + x[1] * x[2].length; }, 0), H = q.reduce(function (s, x) { return s - x[1] / n * Math.log2(x[1] / n); }, 0), f = Math.ceil(Math.log2(q.length));
                return '<b>' + T[cual] + '</b>: ' + q.map(function (x) { return x[0] + '&nbsp;=&nbsp;' + x[2]; }).join(', ') + '<br>Ocupa <b>' + b + '</b> bits, ' + num(b / n, 2) + ' por letra. Con todas las palabras iguales, ' + n * f + '. La entropía: ' + num(H, 2) + ' bits por letra.';
            },
            botones: [['Unir los dos menores', unir], ['Hasta el final', function () { while (unir()) { /* sigue */ } }], ['Empezar', empezar], ['Otro mensaje', function () { cual = (cual + 1) % T.length; empezar(); }]]
        });
        empezar(); unir(); mesa.dibujar();
    });
})();
