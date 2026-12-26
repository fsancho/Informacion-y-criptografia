/* La pieza «cuaderno»: dos dibujos cifrados con cuadritos sorteados (capítulo «Un secreto perfecto»).

       :::pieza cuaderno

   Cada dibujo se suma (sin llevar) con un cuaderno del mismo tamaño. Los dos cifrados parecen ruido. Si el cuaderno es el mismo,
   al sumar los dos cifrados el cuaderno se va y aparecen los dos dibujos.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('cuaderno', function (div) {
        var N = 26, mismo = false, k1, k2, azar = Math.random;
        function hacer(f) { var m = []; for (var j = 0; j < N; j++) { for (var i = 0; i < N; i++) { m.push(f((i + 0.5) / N * 2 - 1, (j + 0.5) / N * 2 - 1) ? 1 : 0); } } return m; }
        var A = hacer(function (x, y) { var r = Math.hypot(x, y); return Math.abs(r - 0.8) < 0.09 || Math.hypot(Math.abs(x) - 0.3, y + 0.25) < 0.13 || (y > 0.1 && Math.abs(r - 0.48) < 0.08); });
        var B = hacer(function (x, y) { return (Math.abs(x) < 0.55 && y > 0 && y < 0.8 && !(Math.abs(x) < 0.13 && y > 0.25 && y < 0.55)) || (y <= 0 && Math.abs(Math.hypot(x, y + 0.15) - 0.42) < 0.09 && y < 0); });
        function sorteo() { return A.map(function () { return azar() < 0.5 ? 1 : 0; }); }
        function nuevos() { k1 = sorteo(); k2 = mismo ? k1 : sorteo(); }
        function mas(a, b) { return a.map(function (v, i) { return v ^ b[i]; }); }
        nuevos();
        var mesa = window.mesaMensajes(div, {
            alto: function (ancho) { var s = Math.min(150, (ancho - 60) / 3); return ancho < 620 ? 3 * s + 74 : 2 * s + 48; },
            dibujar: function (g, ancho, alto, c) {
                var estrecho = ancho < 620, s = Math.min(150, (ancho - 60) / 3), x0 = estrecho ? (ancho - 3 * s - 48) / 2 : (ancho - 4 * s - 96) / 2, p = s / N, C1 = mas(A, k1), C2 = mas(B, k2);
                function pinta(m, x, y, t, color) { g.fillStyle = '#f1f3f6'; g.fillRect(x, y, s, s); g.fillStyle = color; m.forEach(function (v, i) { if (v) { g.fillRect(x + (i % N) * p, y + Math.floor(i / N) * p, p + 0.2, p + 0.2); } }); g.strokeStyle = c.gris; g.strokeRect(x, y, s, s); g.fillStyle = c.texto; g.fillText(t, x + s / 2, y + s + 9); }
                function signo(t, x, y) { g.font = '16px system-ui'; g.fillStyle = c.texto; g.fillText(t, x, y); g.font = '11px system-ui, sans-serif'; }
                [[A, k1, C1, 1], [B, k2, C2, 2]].forEach(function (f, j) { var y = 4 + j * (s + 24); pinta(f[0], x0, y, 'dibujo ' + f[3], c.acento); signo('+', x0 + s + 12, y + s / 2); pinta(f[1], x0 + s + 24, y, mismo ? 'el mismo cuaderno' : 'cuaderno ' + f[3], '#8a9099'); signo('=', x0 + 2 * s + 36, y + s / 2); pinta(f[2], x0 + 2 * s + 48, y, 'cifrado ' + f[3], c.rojo); });
                var X = estrecho ? x0 + s + 24 : x0 + 3 * s + 96, Y = estrecho ? 4 + 2 * (s + 24) : 4 + (s + 24) / 2; pinta(mas(C1, C2), X, Y, 'cifrado 1 + cifrado 2', c.verde);
            },
            info: function () { return mismo ? 'Un cuaderno <b>para los dos</b>. Por separado, cada cifrado sigue pareciendo ruido. Juntos, enseñan los dos dibujos.' : 'Un cuaderno <b>para cada dibujo</b>. Ni un cifrado, ni el otro, ni los dos juntos dicen nada.'; },
            botones: [['Usar el mismo cuaderno', function (b) { mismo = !mismo; b.textContent = mismo ? 'Un cuaderno para cada uno' : 'Usar el mismo cuaderno'; nuevos(); }], ['Sortear otra vez', nuevos]]
        });
        mesa.dibujar();
    });
})();
