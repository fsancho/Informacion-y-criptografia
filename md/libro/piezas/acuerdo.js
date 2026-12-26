/* La pieza «acuerdo»: dos personas acuerdan un número hablando en voz alta (capítulo «Ponerse de acuerdo a gritos»).

       :::pieza acuerdo

   Arriba, lo que guarda cada una y lo que pasa por el cable. Debajo, todos los valores de 4^x con restos de 467: Eva sabe la
   altura (la línea roja), pero no en qué x está. El botón la hace probar, una por una.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('acuerdo', function (div) {
        var P = 467, G = 4, Q = 233, a = 71, b = 158, eva = -1, V = [1];
        for (var i = 1; i < Q; i++) { V.push(V[i - 1] * G % P); }
        function pot(g, x) { var r = 1; for (var i = 0; i < x; i++) { r = r * g % P; } return r; }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 330; },
            dibujar: function (g, ancho, alto, c) {
                var A = V[a], B = V[b], w = Math.min(150, (ancho - 110) / 2), xi = 4, xd = ancho - w - 4, m = ancho / 2;
                function caja(x, t, sec, manda, recibe, k) {
                    g.fillStyle = '#f1f3f6'; g.fillRect(x, 4, w, 112); g.strokeStyle = c.acento; g.strokeRect(x, 4, w, 112); g.fillStyle = c.acento; g.font = 'bold 13px system-ui, sans-serif'; g.fillText(t, x + w / 2, 18);
                    g.font = '12px system-ui, sans-serif'; g.fillStyle = c.texto; g.fillText('guarda ' + sec, x + w / 2, 40); g.fillText('manda 4^' + sec + ' → ' + manda, x + w / 2, 58); g.fillText('hace ' + recibe + '^' + sec, x + w / 2, 80); g.fillStyle = c.verde; g.font = 'bold 15px system-ui, sans-serif'; g.fillText(k, x + w / 2, 101);
                }
                caja(xi, 'Ana', a, A, B, pot(B, a)); caja(xd, 'Bruno', b, B, A, pot(A, b));
                function flecha(y, x1, x2, t) { var s = Math.sign(x2 - x1); g.strokeStyle = c.rojo; g.lineWidth = 1.6; g.beginPath(); g.moveTo(x1, y); g.lineTo(x2, y); g.moveTo(x2 - 7 * s, y - 4); g.lineTo(x2, y); g.lineTo(x2 - 7 * s, y + 4); g.stroke(); g.lineWidth = 1; g.fillStyle = c.rojo; g.font = 'bold 13px system-ui, sans-serif'; g.fillText(t, m, y - 9); }
                flecha(44, xi + w + 6, xd - 6, A); flecha(84, xd - 6, xi + w + 6, B); g.font = '11px system-ui, sans-serif'; g.fillStyle = c.texto; g.fillText('Eva lo oye', m, 104);
                var q = {izq: 34, der: ancho - 8, arr: 130, aba: alto - 20, x: [0, Q], y: [0, P], nx: 'x', ny: null}, e = window.mesaMensajes.ejes(g, c, q);
                g.strokeStyle = c.rojo; g.beginPath(); g.moveTo(q.izq, e.y(A)); g.lineTo(q.der, e.y(A)); g.stroke();
                V.forEach(function (v, x) { g.fillStyle = x <= eva ? '#b9862b' : c.acento; g.beginPath(); g.arc(e.x(x), e.y(v), 2, 0, 7); g.fill(); });
                if (eva >= a) { g.beginPath(); g.arc(e.x(a), e.y(A), 6, 0, 7); g.strokeStyle = c.rojo; g.lineWidth = 2; g.stroke(); }
            },
            info: function () { return 'Todos saben que se usa el <b>4</b> y restos de <b>467</b>. ' + (eva < 0 ? 'Los puntos son 4<sup>x</sup>. Eva busca cuál está a la altura de la línea roja.' : eva >= a ? 'Eva ha encontrado el ' + a + ' tras ' + (a + 1) + ' pruebas. Con un número de seiscientas cifras no acabaría nunca.' : 'Eva lleva ' + (eva + 1) + ' pruebas.'); },
            deslizadores: [['secreto de Ana', 2, 232, 1, a, function (v) { a = v; eva = -1; }], ['secreto de Bruno', 2, 232, 1, b, function (v) { b = v; eva = -1; }]],
            mover: function () { if (eva >= a) { eva = -1; } eva++; return eva < a; }, ritmo: 25
        });
        mesa.dibujar(); var B = [].slice.call(div.querySelectorAll('button')).pop(); if (B) { B.title = 'Eva prueba una x tras otra'; }
    });
})();
