/* La pieza «cueva»: convencer sin contar (capítulo «Demostrar que se sabe»).

       :::pieza cueva

   Una cueva con dos pasillos que se juntan al fondo en una puerta. Ana entra por uno sin que la vean; Bruno grita por cuál tiene
   que salir. Si sabe abrir, siempre puede.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('cueva', function (div) {
        var sabe = true, rondas = 0, fallos = 0, entra = null, pide = null, azar = Math.random;
        function ronda() { entra = azar() < 0.5 ? 0 : 1; pide = azar() < 0.5 ? 0 : 1; rondas++; if (!sabe && entra !== pide) { fallos++; } }
        function vaciar() { rondas = fallos = 0; entra = pide = null; }
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 230; },
            dibujar: function (g, ancho, alto, c) {
                var x = ancho / 2, y = 108, R = 76, mal = !sabe && entra !== pide;
                g.lineCap = 'round'; g.strokeStyle = '#dfe3e9'; g.lineWidth = 30; g.beginPath(); g.arc(x, y, R, 0, 7); g.stroke(); g.beginPath(); g.moveTo(x, y + R); g.lineTo(x, 222); g.stroke(); g.lineCap = 'butt';
                g.lineWidth = 5; g.strokeStyle = sabe ? c.verde : c.rojo; g.beginPath(); g.moveTo(x, y - R - 15); g.lineTo(x, y - R + 15); g.stroke();
                g.font = 'bold 15px system-ui, sans-serif'; g.fillStyle = pide === 0 ? c.rojo : c.texto; g.fillText('A', x - R - 30, y); g.fillStyle = pide === 1 ? c.rojo : c.texto; g.fillText('B', x + R + 30, y);
                g.font = '11px system-ui, sans-serif'; g.fillStyle = c.texto; g.fillText('puerta', x, y - R + 26);
                if (entra !== null) {
                    var s = entra ? 1 : -1, t = pide ? 1 : -1, a0 = Math.PI / 2; g.lineWidth = 3; g.strokeStyle = c.acento;
                    g.beginPath(); g.moveTo(x, 216); g.lineTo(x, y + R + 4); g.arc(x, y, R + 4, a0, entra ? 0 : Math.PI, !!entra); g.stroke();
                    if (!mal) { g.strokeStyle = c.verde; g.setLineDash([5, 4]); g.beginPath(); if (entra === pide) { g.arc(x, y, R - 5, entra ? 0 : Math.PI, a0, !entra); } else { g.arc(x, y, R - 5, entra ? 0 : Math.PI, entra ? -1.5 * Math.PI : 2.5 * Math.PI, !!entra); } g.lineTo(x + 7 * t, 216); g.stroke(); g.setLineDash([]); }
                    g.beginPath(); g.arc(x + s * R, y, 7, 0, 7); g.fillStyle = mal ? c.rojo : c.acento; g.fill();
                    g.textAlign = 'left'; g.fillStyle = c.texto; g.font = '12px system-ui, sans-serif'; g.fillText('Bruno: «¡sal por ' + 'AB'[pide] + '!»', x + 24, 210); g.textAlign = 'center';
                }
            },
            info: function () {
                if (!rondas) { return 'Ana dice que sabe abrir la puerta del fondo. Entra sin que se vea por dónde, y Bruno le pide por qué lado salir.'; }
                return 'Rondas: <b>' + rondas + '</b>. ' + (fallos ? 'Ha fallado ' + fallos + (fallos === 1 ? ' vez' : ' veces') + ': <b>no sabe abrirla</b>.' : 'No ha fallado ninguna. Sin saber abrirla, esto pasa una vez de cada <b>' + Math.pow(2, rondas).toLocaleString('es') + '</b>.');
            },
            botones: [['Una ronda', ronda], ['Diez rondas', function () { for (var i = 0; i < 10; i++) { ronda(); } }], ['Que Ana no sepa abrir', function (b) { sabe = !sabe; b.textContent = sabe ? 'Que Ana no sepa abrir' : 'Que Ana sepa abrir'; vaciar(); }], ['Empezar', vaciar]]
        });
        mesa.dibujar();
    });
})();
