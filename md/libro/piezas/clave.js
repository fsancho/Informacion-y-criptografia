/* La pieza «clave»: romper un mensaje cifrado con una palabra que se repite (capítulo «La clave que se repite»).

       :::pieza clave

   Arriba, para cada longitud de clave, cuánto se repiten las letras dentro de cada columna: se pulsa una barra para elegirla.
   Debajo, las letras de una columna (azul) contra las del español (gris): el deslizador las mueve hasta que casan.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('clave', function (div) {
        var ABC = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ', ES = [0.1258, .0162, .0361, .0528, .138, .0049, .0106, .012, .0518, .0065, .0, .0571, .0274, .0657, .0022, .0998, .021, .0197, .0602, .0761, .0375, .049, .0108, .0, .0001, .0145, .0042];
        var T = 'LALIBERTADSANCHOESUNODELOSMASPRECIOSOSDONESQUEALOSHOMBRESDIERONLOSCIELOSCONELLANOPUEDENIGUALARSELOSTESOROSQUEENCIERRALATIERRANIELMARENCUBREPORLALIBERTADASICOMOPORLAHONRASEPUEDEYDEBEAVENTURARLAVIDAYPORELCONTRARIOELCAUTIVERIOESELMAYORMALQUEPUEDEVENIRALOSHOMBRES';
        function n(s) { return s.split('').map(function (c) { return ABC.indexOf(c); }); }
        var K = n('MOLINO'), C = n(T).map(function (v, i) { return (v + K[i % 6]) % 27; }), largo = 1, clave = [0], col = 0, MAX = 14, geo;
        function columna(l, i) { return C.filter(function (_, j) { return j % l === i; }); }
        function cuenta(v) { var f = ABC.split('').map(function () { return 0; }); v.forEach(function (x) { f[x]++; }); return f; }
        function indice(l) { var s = 0; for (var i = 0; i < l; i++) { var v = columna(l, i), m = v.length; s += cuenta(v).reduce(function (a, x) { return a + x * (x - 1); }, 0) / (m * (m - 1)); } return s / l; }
        var I = []; for (var l = 1; l <= MAX; l++) { I.push(indice(l)); }
        function mejor(i) { var f = cuenta(columna(largo, i)), b = 0, m = -1; for (var k = 0; k < 27; k++) { var s = 0; f.forEach(function (x, j) { s += x * ES[(j - k + 27) % 27]; }); if (s > m) { m = s; b = k; } } return b; }
        function elegir(l) { largo = l; clave = Array(l).fill(0); col = 0; }
        var mesa = window.mesaMensajes(div, {
            alto: function (ancho) { return ancho < 520 ? 330 : 290; },
            dibujar: function (g, ancho, alto, c) {
                var x0 = 8, w = (ancho - 16) / MAX, aba = 92; geo = {x0: x0, w: w, aba: aba + 18};
                g.textAlign = 'left'; g.fillStyle = c.texto; g.fillText('letras repetidas en cada columna, según la longitud de la clave', x0, 8); g.textAlign = 'center';
                I.forEach(function (v, i) { var h = v / 0.085 * 72; g.fillStyle = i + 1 === largo ? c.rojo : c.acento; g.fillRect(x0 + i * w + 2, aba - h, w - 4, h); g.fillStyle = c.texto; g.fillText(i + 1, x0 + i * w + w / 2, aba + 9); });
                [1 / 27, 0.0755].forEach(function (v) { var y = aba - v / 0.085 * 72; g.strokeStyle = c.verde; g.setLineDash([4, 3]); g.beginPath(); g.moveTo(x0, y); g.lineTo(ancho - 8, y); g.stroke(); g.setLineDash([]); });
                var f = cuenta(columna(largo, col)), t = f.reduce(function (a, b) { return a + b; }), u = (ancho - 16) / 27, b2 = 206;
                g.textAlign = 'left'; g.fillStyle = c.texto; g.fillText('columna ' + (col + 1) + ' de ' + largo + ' (azul) y español (gris)', x0, 124); g.textAlign = 'center';
                for (var j = 0; j < 27; j++) { var e = ES[j] * 400, h = f[(j + clave[col]) % 27] / t * 400; g.fillStyle = c.gris; g.fillRect(x0 + j * u + 1, b2 - e, u - 2, e); g.fillStyle = c.acento; g.fillRect(x0 + j * u + u * 0.32, b2 - Math.min(h, 76), u * 0.36, Math.min(h, 76)); g.fillStyle = c.texto; g.fillText(ABC[j], x0 + j * u + u / 2, b2 + 9); }
                g.font = '13px Consolas, monospace'; var por = Math.floor((ancho - 16) / 9), y = 234; 
                for (var i = 0; i < Math.min(C.length, por * (ancho < 520 ? 5 : 3)); i++) { g.fillStyle = i % largo === col ? c.rojo : clave[i % largo] ? c.acento : '#8a9099'; g.fillText(ABC[(C[i] - clave[i % largo] + 27) % 27], x0 + 4 + (i % por) * 9, y + Math.floor(i / por) * 18); }
            },
            info: function () { return 'Clave de ' + largo + (largo === 1 ? ' letra' : ' letras') + ': <b>' + clave.map(function (k) { return ABC[k]; }).join('') + '</b>. ' + (largo === 1 ? 'Pulsa la primera barra que sobresalga.' : 'Mueve el deslizador hasta que lo azul case con lo gris, y pasa a otra columna.'); },
            pulsar: function (x, y) { if (y < geo.aba) { var i = Math.floor((x - geo.x0) / geo.w); if (i >= 0 && i < MAX) { elegir(i + 1); mesa.poner(0, 0); } } },
            deslizadores: [['letra de la clave', 0, 26, 1, 0, function (v) { clave[col] = Math.round(v); }, function (v) { return ABC[Math.round(v)]; }]],
            botones: [['Otra columna', function () { col = (col + 1) % largo; mesa.poner(0, clave[col]); }], ['Casar esta', function () { mesa.poner(0, mejor(col)); }], ['Casar todas', function () { for (var i = 0; i < largo; i++) { clave[i] = mejor(i); } mesa.poner(0, clave[col]); }]]
        });
        mesa.dibujar();
    });
})();
