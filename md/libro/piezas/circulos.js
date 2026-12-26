/* La pieza «circulos»: siete bits en tres círculos (capítulo «Encontrar el bit estropeado»).

       :::pieza circulos

   Los cuatro del centro son datos; los tres de fuera, comprobaciones: en cada círculo tiene que haber un número par de unos. Se
   pulsa un bit para estropearlo; se pintan los círculos que no cuadran, y «Arreglar» cambia el bit que está justo en ellos.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('circulos', function (div) {
        // en qué círculos está cada bit (1, 2 y 4: arriba, izquierda, derecha), y dónde se dibuja, en unidades del radio
        var B = [{c: 7, x: 0, y: 0.06}, {c: 3, x: -0.5, y: -0.24}, {c: 5, x: 0.5, y: -0.24}, {c: 6, x: 0, y: 0.64}, {c: 1, x: 0, y: -0.98}, {c: 2, x: -0.88, y: 0.56}, {c: 4, x: 0.88, y: 0.56}];
        var C = [[0, -0.5], [-0.46, 0.3], [0.46, 0.3]], v, bueno, geo, aviso = '', azar = Math.random;
        function sorteo() { v = [0, 0, 0, 0, 0, 0, 0].map(function (_, i) { return i < 4 ? Math.floor(2 * azar()) : 0; }); [1, 2, 4].forEach(function (c, j) { v[4 + j] = v.slice(0, 4).reduce(function (s, x, i) { return s + (B[i].c & c ? x : 0); }, 0) % 2; }); bueno = v.slice(); aviso = ''; }
        function malos() { return [1, 2, 4].reduce(function (m, c) { return m + (v.reduce(function (s, x, i) { return s + (B[i].c & c ? x : 0); }, 0) % 2 ? c : 0); }, 0); }
        function errores() { return v.filter(function (x, i) { return x !== bueno[i]; }).length; }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 300; },
            dibujar: function (g, ancho, alto, c) {
                var R = 92, r = 88, cx = ancho / 2, cy = 152, m = malos(); geo = {R: R, cx: cx, cy: cy};
                C.forEach(function (q, j) { var mal = m & [1, 2, 4][j]; g.beginPath(); g.arc(cx + q[0] * R * 1.12, cy + q[1] * R * 1.12, r, 0, 7); g.fillStyle = mal ? 'rgba(192,57,43,0.13)' : 'rgba(29,58,95,0.06)'; g.fill(); g.strokeStyle = mal ? c.rojo : c.acento; g.lineWidth = mal ? 2.6 : 1.4; g.stroke(); });
                B.forEach(function (b, i) { var x = cx + b.x * R * 1.12, y = cy + b.y * R * 1.12, mal = v[i] !== bueno[i]; g.beginPath(); g.arc(x, y, 15, 0, 7); g.fillStyle = i < 4 ? c.acento : '#fff'; g.fill(); g.strokeStyle = mal ? c.rojo : c.acento; g.lineWidth = mal ? 4 : 1.5; g.stroke(); g.fillStyle = i < 4 ? '#fff' : c.acento; g.font = 'bold 15px system-ui, sans-serif'; g.fillText(v[i], x, y + 1); });
            },
            info: function () {
                var m = malos(), e = errores(), n = [1, 2, 4].filter(function (c) { return m & c; }).length;
                if (aviso) { return aviso; }
                if (!m) { return e ? 'Todos los círculos cuadran, y hay <b>' + e + '</b> bits cambiados: <b>no se nota nada</b>.' : 'En cada círculo hay un número par de unos. Pulsa un bit para estropearlo.'; }
                return (n === 1 ? 'Falla un círculo' : 'Fallan ' + (n === 2 ? 'dos' : 'los tres') + ' círculos') + ' (en rojo). El bit culpable es el que está en ' + (n === 1 ? 'él y en ningún otro' : n === 2 ? 'esos dos y no en el tercero' : 'los tres') + '. Bits cambiados: ' + e + '.';
            },
            pulsar: function (x, y) { aviso = ''; B.forEach(function (b, i) { if (Math.hypot(geo.cx + b.x * geo.R * 1.12 - x, geo.cy + b.y * geo.R * 1.12 - y) < 20) { v[i] = 1 - v[i]; } }); },
            botones: [['Arreglar', function () { var m = malos(), e = errores(); aviso = ''; if (!m) { return; } B.forEach(function (b, i) { if (b.c === m) { v[i] = 1 - v[i]; } }); aviso = errores() === 0 ? 'Arreglado: vuelve a ser el mensaje del principio.' : 'Había <b>' + e + '</b> errores, y al «arreglar» ha quedado una palabra correcta que <b>no</b> es la que era.'; }],
                ['Otro mensaje', sorteo]]
        });
        sorteo(); mesa.dibujar();
    });
})();
