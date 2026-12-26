/* La pieza «control»: un número con su cifra de control, para estropearlo (capítulo «La letra del DNI»).

       :::pieza control

   Se pulsa una cifra para cambiarla (sube una) o se permutan dos vecinas. La pieza compara el control del número bueno con el del que
   se ha escrito. Se puede dividir entre 23, como el DNI, o entre otros números que lo hacen peor.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('control', function (div) {
        var L = 'TRWAGMYFPDXBNJZSQVHLCKE', bien = [4, 5, 0, 7, 2, 9, 1, 6], mal = bien.slice(), m = 23, azar = Math.random, geo, nota = '';
        function resto(c) { return c.reduce(function (r, x) { return (10 * r + x) % m; }, 0); }
        function control(c) { var r = resto(c); return m === 23 ? L[r] : String(r); }
        function distintas() { return mal.filter(function (x, i) { return x !== bien[i]; }).length; }
        function busca() {   // (un error de una cifra o de dos vecinas que no se note)
            for (var i = 0; i < 8; i++) { for (var d = 1; d < 10; d++) { var c = bien.slice(); c[i] = (c[i] + d) % 10; if (resto(c) === resto(bien)) { mal = c; return; } } }
            for (i = 0; i < 7; i++) { c = bien.slice(); c[i] = bien[i + 1]; c[i + 1] = bien[i]; if (c[i] !== bien[i] && resto(c) === resto(bien)) { mal = c; return; } }
            nota = 'He probado los 72 cambios de una cifra y todas las permutas de vecinas: <b>se notan todos</b>.';
        }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 148; },
            dibujar: function (g, ancho, alto, c) {
                var w = Math.min(46, (ancho - 70) / 9.6), x0 = (ancho - 9.6 * w) / 2 + 20; geo = {x: x0, w: w};
                [[bien, 8, 'bueno'], [mal, 76, 'escrito']].forEach(function (f) {
                    g.font = '12px system-ui, sans-serif'; g.fillStyle = c.texto; g.textAlign = 'right'; g.fillText(f[2], x0 - 7, f[1] + 24); g.textAlign = 'center';
                    f[0].forEach(function (d, i) { var otro = d !== bien[i]; g.fillStyle = otro ? '#fbeceb' : '#f4f5f8'; g.fillRect(x0 + i * w + 2, f[1], w - 4, 46); g.strokeStyle = otro ? c.rojo : '#c9ced7'; g.lineWidth = otro ? 1.8 : 1; g.strokeRect(x0 + i * w + 2, f[1], w - 4, 46); g.fillStyle = otro ? c.rojo : c.acento; g.font = '22px Georgia, serif'; g.fillText(d, x0 + (i + 0.5) * w, f[1] + 25); });
                    var q = control(f[0]), igual = q === control(bien); g.fillStyle = f[1] < 50 ? c.acento : igual ? c.verde : c.rojo; g.fillRect(x0 + 8.4 * w, f[1], w * 1.1, 46); g.fillStyle = '#fff'; g.font = 'bold 20px Georgia, serif'; g.fillText(q, x0 + 8.95 * w, f[1] + 25);
                });
            },
            info: function () {
                var n = distintas(), ig = control(mal) === control(bien), t = 'Se divide entre <b>' + m + '</b>. ';
                if (nota) { return t + nota; }
                if (!n) { return t + 'Pulsa una cifra de abajo para escribirla mal.'; }
                return t + (ig ? 'Hay ' + n + (n === 1 ? ' cifra distinta' : ' cifras distintas') + ' y el control es el mismo: <b>el error cuela</b>.' : 'El control no coincide: <b>se nota</b>.');
            },
            pulsar: function (x, y) { nota = ''; var i = Math.floor((x - geo.x) / geo.w); if (i >= 0 && i < 8 && y > 66) { mal[i] = (mal[i] + 1) % 10; } },
            botones: [['Permutar dos vecinas', function () { nota = ''; mal = bien.slice(); var i; do { i = Math.floor(7 * azar()); } while (bien[i] === bien[i + 1]); mal[i] = bien[i + 1]; mal[i + 1] = bien[i]; }], ['Buscar un error que cuele', function () { nota = ''; mal = bien.slice(); busca(); }],
                ['Escribirlo bien', function () { nota = ''; mal = bien.slice(); }], ['Otro divisor', function () { nota = ''; m = m === 23 ? 24 : m === 24 ? 21 : m === 21 ? 10 : 23; mal = bien.slice(); }]]
        });
        mesa.dibujar();
    });
})();
