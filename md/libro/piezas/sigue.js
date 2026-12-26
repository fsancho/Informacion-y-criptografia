/* La pieza «sigue»: el juego de Shannon (capítulo «La letra que sigue»). Una frase tapada; se adivina letra a letra.

       :::pieza sigue

   Se pulsa una letra del teclado del lienzo. La pieza apunta cuántos intentos cuesta cada una, y con esa lista calcula un límite
   para los bits por letra. Los espacios se ven desde el principio.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('sigue', function (div) {
        var F = ['EL TREN DE LAS OCHO LLEGA SIEMPRE CON RETRASO', 'NO DEJES PARA MAÑANA LO QUE PUEDAS HACER HOY', 'LA TORTUGA GANO LA CARRERA PORQUE LA LIEBRE SE DURMIO', 'EN ESTA CASA LAS LLAVES NUNCA ESTAN DONDE LAS DEJAS'];
        var T = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ'.split(''), cual = 0, pos, malas, lista = [], num = window.mesaMensajes.numero, geo = null;
        function salta() { while (pos < F[cual].length && F[cual][pos] === ' ') { pos++; } }
        function empezar() { pos = 0; malas = []; salta(); }
        function acierta() { lista.push(malas.length + 1); malas = []; pos++; salta(); }
        function decir(c) {
            if (pos >= F[cual].length || malas.indexOf(c) >= 0) { return; }
            if (c === F[cual][pos]) { acierta(); } else { malas.push(c); }
        }
        var mesa = window.mesaMensajes(div, {
            alto: function (ancho) { return ancho < 480 ? 268 : 232; },
            dibujar: function (g, ancho, alto, c) {
                var f = F[cual], porFila = ancho < 480 ? 20 : 30, w = Math.min(22, (ancho - 10) / porFila), x0 = (ancho - porFila * w) / 2, filas = [[]];
                // (la frase, partida por palabras)
                f.split(' ').forEach(function (p) { var l = filas[filas.length - 1]; if (l.length && l.length + 1 + p.length > porFila) { filas.push(p.split('')); } else { if (l.length) { l.push(' '); } filas[filas.length - 1] = l.concat(p.split('')); } });
                var k = 0; g.font = 'bold 15px Georgia, serif';
                filas.forEach(function (l, fi) { l.forEach(function (ch, j) {
                    if (ch !== ' ') { var x = x0 + j * w, y = 8 + fi * 30, visto = k < pos; g.fillStyle = k === pos ? '#fbeceb' : visto ? '#eef1f6' : '#f7f7f9'; g.fillRect(x + 1, y, w - 2, 24); g.strokeStyle = k === pos ? c.rojo : c.gris; g.lineWidth = k === pos ? 1.6 : 1; g.strokeRect(x + 1, y, w - 2, 24); if (visto) { g.fillStyle = c.acento; g.fillText(ch, x + w / 2, y + 13); } }
                    k++; }); k++; });
                var n = 9, tw = Math.min(46, (ancho - 10) / n), tx = (ancho - n * tw) / 2, ty = alto - 3 * 34 - 4; geo = {n: n, w: tw, x: tx, y: ty};
                T.forEach(function (ch, i) { var x = tx + (i % n) * tw, y = ty + Math.floor(i / n) * 34, no = malas.indexOf(ch) >= 0; g.fillStyle = no ? '#f1f1f3' : '#fff'; g.fillRect(x + 2, y + 2, tw - 4, 29); g.strokeStyle = no ? '#e2e4e8' : '#9aa3b1'; g.lineWidth = 1; g.strokeRect(x + 2, y + 2, tw - 4, 29); g.fillStyle = no ? '#b9bec7' : c.texto; g.font = '14px system-ui, sans-serif'; g.fillText(ch, x + tw / 2, y + 17); });
            },
            info: function () {
                var n = lista.length, s = pos >= F[cual].length ? '¡Terminada! Prueba otra frase: las letras se van sumando.' : malas.length ? 'No era: ' + malas.join(', ') + '.' : 'Adivina la letra del recuadro rojo.';
                if (!n) { return s; }
                var v = {}; lista.forEach(function (x) { v[x] = (v[x] || 0) + 1; });
                var H = Object.keys(v).reduce(function (a, x) { return a - v[x] / n * Math.log2(v[x] / n); }, 0);
                return s + '<br>' + n + (n === 1 ? ' letra' : ' letras') + '; a la primera, el <b>' + Math.round(100 * (v[1] || 0) / n) + ' %</b>. Entropía de tus intentos: <b>' + num(H, 2) + '</b> bits por letra.';
            },
            pulsar: function (x, y) { var i = Math.floor((x - geo.x) / geo.w), j = Math.floor((y - geo.y) / 34); if (i >= 0 && i < geo.n && j >= 0 && j < 3) { decir(T[j * geo.n + i]); } },
            botones: [['Dímela', function () { if (pos < F[cual].length) { malas = T.filter(function (x) { return x !== F[cual][pos]; }).slice(0, Math.max(malas.length, 9)); acierta(); } }], ['Otra frase', function () { cual = (cual + 1) % F.length; empezar(); }], ['Borrar la cuenta', function () { lista = []; empezar(); }]]
        });
        empezar(); mesa.dibujar();
    });
})();
