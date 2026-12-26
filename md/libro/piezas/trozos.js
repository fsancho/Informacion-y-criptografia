/* La pieza «trozos»: cómo corta un mensaje el compresor de Lempel y Ziv (capítulo «Lo que no se puede encoger»).

       :::pieza trozos

   Cada color es un trozo: uno que ya había salido más una letra nueva. Se elige el mensaje y cuántas letras se leen; abajo,
   los bits que ocupa y los que ocuparía sin comprimir.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('trozos', function (div) {
        var ABC = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ', azar = window.mesaMensajes.fijo(11), sorteo = '', n = 60, cual = 0, num = window.mesaMensajes.numero;
        for (var i = 0; i < 400; i++) { sorteo += ABC[Math.floor(27 * azar())]; }
        function rep(s) { var r = ''; while (r.length < 400) { r += s; } return r.slice(0, 400); }
        var M = [['Un estribillo', rep('PINPINERASACAMACANAPUNTODELLIMONQUEPINQUEPANQUEPUN')], ['El Quijote', 'ENUNLUGARDELAMANCHADECUYONOMBRENOQUIEROACORDARMENOHAMUCHOTIEMPOQUEVIVIAUNHIDALGODELOSDELANZAENASTILLEROADARGAANTIGUAROCINFLACOYGALGOCORREDORUNAOLLADEALGOMASVACAQUECARNEROSALPICONLASMASNOCHESDUELOSYQUEBRANTOSLOSSABADOSLANTEJASLOSVIERNESALGUNPALOMINODEAÑADIDURALOSDOMINGOSCONSUMIANLASTRESPARTESDESUHACIENDAELRESTODELLACONCLUIANSAYODEVELARTECALZASDEVELLUDOPARALASFIESTASCONSUSPANTUFLOSDELOMESMOYLOSDIASDEENTRESEMANASEHONRABACONSUVELLORIDELOMASFINO'.slice(0, 400)], ['Letras sorteadas', sorteo], ['Solo la A', rep('A')]];
        function trocear(s) { var v = {'': 1}, t = [], p = ''; for (var k = 0; k < s.length; k++) { p += s[k]; if (!v[p]) { v[p] = 1; t.push(p); p = ''; } } if (p) { t.push(p); } return t; }
        function cifras(k) { return k <= 1 ? 0 : Math.ceil(Math.log2(k)); }
        var mesa = window.mesaMensajes(div, {
            alto: function (ancho) { return Math.ceil(400 / Math.floor((ancho - 8) / 15)) * 19 + 8; },
            dibujar: function (g, ancho, alto, c) {
                var fila = Math.floor((ancho - 8) / 15), k = 0, C = ['#e3e9f3', '#f6e7e4', '#e4f0e7', '#f5eeda'];
                trocear(M[cual][1].slice(0, n)).forEach(function (t, j) { t.split('').forEach(function (ch, q) {
                    var x = 4 + (k % fila) * 15, y = 4 + Math.floor(k / fila) * 19; g.fillStyle = C[j % 4]; g.fillRect(x + (q ? 0 : 1.5), y, q ? 15 : 13.5, 17); g.fillStyle = q === t.length - 1 ? c.rojo : c.acento; g.font = '12px system-ui, sans-serif'; g.fillText(ch, x + 7.5, y + 9); k++; }); });
            },
            info: function () {
                var t = trocear(M[cual][1].slice(0, n)), b = t.reduce(function (s, _, i) { return s + cifras(i + 1) + 5; }, 0), largo = t.reduce(function (m, x) { return Math.max(m, x.length); }, 0);
                return '<b>' + M[cual][0] + '</b>: ' + n + ' letras en <b>' + t.length + '</b> trozos; el más largo, de ' + largo + '.<br>Comprimido, <b>' + b + '</b> bits; tal cual, ' + 5 * n + '. ' + (b < 5 * n ? 'Ocupa el ' + num(100 * b / (5 * n), 0) + ' %.' : '<b>¡Ha crecido!</b>');
            },
            deslizadores: [['letras', 10, 400, 10, n, function (v) { n = v; }]],
            botones: M.map(function (m, j) { return [m[0], function () { cual = j; }]; })
        });
        mesa.dibujar();
    });
})();
