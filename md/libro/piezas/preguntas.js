/* La pieza «preguntas»: adivinar un animal entre ocho con preguntas de sí o no (capítulo «Veinte preguntas»).

       :::pieza preguntas

   Se marcan animales y se pregunta «¿es uno de estos?». Cada barra es la probabilidad que le queda a cada uno. Se apuntan las
   preguntas de cada partida y la media, con los ocho igual de probables o con unos mucho más que otros.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('preguntas', function (div) {
        var A = ['gato', 'perro', 'loro', 'burro', 'tigre', 'foca', 'grillo', 'pulpo'];
        var DES = [1 / 2, 1 / 4, 1 / 8, 1 / 16, 1 / 64, 1 / 64, 1 / 64, 1 / 64], IGU = A.map(function () { return 1 / 8; });
        var p0 = DES, vivo, marca, secreto, cuantas, bits, ultimo, partidas = 0, total = 0, num = window.mesaMensajes.numero, azar = Math.random;
        function nueva() {
            vivo = A.map(function () { return true; }); marca = A.map(function () { return false; }); cuantas = 0; bits = 0; ultimo = '';
            var u = azar(), k = 0; while (k < 7 && u >= p0[k]) { u -= p0[k]; k++; } secreto = k;
        }
        function peso(f) { return A.reduce(function (s, _, k) { return s + (f(k) ? p0[k] : 0); }, 0); }
        function quedan() { return vivo.filter(Boolean).length; }
        function preguntar() {
            if (quedan() === 1) { nueva(); return; }
            var dentro = function (k) { return vivo[k] && marca[k]; }, n = A.filter(function (_, k) { return dentro(k); }).length;
            if (!n || n === quedan()) { ultimo = 'Marca algunos animales, pero no todos: si no, la respuesta no te dice nada.'; return; }
            var si = marca[secreto], antes = peso(function (k) { return vivo[k]; });
            A.forEach(function (_, k) { vivo[k] = vivo[k] && (marca[k] === si); marca[k] = false; });
            var gana = Math.log2(antes / peso(function (k) { return vivo[k]; })); cuantas++; bits += gana;
            ultimo = '<b>' + (si ? 'Sí' : 'No') + '</b>. La respuesta te ha dado ' + num(gana, 2) + ' bits.';
            if (quedan() === 1) { partidas++; total += cuantas; ultimo += ' ¡Era el <b>' + A[secreto] + '</b>! En ' + cuantas + (cuantas === 1 ? ' pregunta' : ' preguntas') + ', ' + num(bits, 2) + ' bits en total.'; }
        }
        var filaAlto = 27, izq = 62;
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 8 * filaAlto + 10; },
            dibujar: function (g, ancho, alto, c) {
                var suma = peso(function (k) { return vivo[k]; }), L = ancho - izq - 62;
                A.forEach(function (a, k) {
                    var y = 8 + k * filaAlto, q = vivo[k] ? p0[k] / suma : 0;
                    g.fillStyle = marca[k] && vivo[k] ? '#fbeceb' : '#f4f5f8'; g.fillRect(izq, y, L, 19);
                    g.fillStyle = marca[k] ? c.rojo : c.acento; g.fillRect(izq, y, L * q, 19);
                    g.font = '13px system-ui, sans-serif'; g.textAlign = 'right'; g.fillStyle = vivo[k] ? c.texto : '#c3c7ce'; g.fillText(a, izq - 8, y + 10);
                    g.textAlign = 'left'; g.fillText(vivo[k] ? num(100 * q, q > 0 && q < 0.1 ? 1 : 0) + ' %' : '—', izq + L + 8, y + 10);
                });
            },
            info: function () {
                return (ultimo || 'Pulsa en los animales por los que quieras preguntar, y luego «¿Es uno de estos?».') + '<br>Partidas: <b>' + partidas + '</b>' + (partidas ? '. Preguntas de media: <b>' + num(total / partidas, 2) + '</b>' : '');
            },
            pulsar: function (x, y) { var k = Math.floor((y - 4) / filaAlto); if (k >= 0 && k < 8 && vivo[k] && quedan() > 1) { marca[k] = !marca[k]; } },
            botones: [['¿Es uno de estos?', preguntar], ['Otro animal', nueva],
                ['Todos igual de probables', function (b) { p0 = p0 === DES ? IGU : DES; b.textContent = p0 === DES ? 'Todos igual de probables' : 'Unos más que otros'; partidas = total = 0; nueva(); }]]
        });
        nueva(); mesa.dibujar();
    });
})();
