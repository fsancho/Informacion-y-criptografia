/* La pieza «huella»: ocho trozos de un fichero y el árbol de sus huellas (capítulo «La huella de un fichero»).

       :::pieza huella

   Al pulsar un trozo se cambia una letra: en rojo, las huellas que cambian. En el otro modo, al pulsar se marca lo que hay que
   mandar para demostrar que ese trozo está: en verde, las huellas vecinas. (La huella es de juguete: 16 bits.)  */
(function () {
    'use strict';
    window.libroPiezas.registrar('huella', function (div) {
        var T0 = ['EN UN', 'LUGAR', 'DE LA', 'MANCHA', 'DE CUYO', 'NOMBRE', 'NO', 'QUIERO'], T = T0.slice(), sitio = -1, modo = 'cambiar', geo;
        function h(s) { var v = 2166136261; for (var i = 0; i < s.length; i++) { v = Math.imul(v ^ s.charCodeAt(i), 16777619); v ^= v >>> 13; v = Math.imul(v, 1540483477); v ^= v >>> 15; } return ('000' + ((v >>> 0) & 65535).toString(16).toUpperCase()).slice(-4); }
        function arbol(t) { var P = [t.map(function (x) { return h('0' + x); })]; while (P[P.length - 1].length > 1) { var p = P[P.length - 1], n = []; for (var i = 0; i < p.length; i += 2) { n.push(h('1' + p[i] + p[i + 1])); } P.push(n); } return P; }
        var A0 = arbol(T0);
        var mesa = window.mesaMensajes(div, {
            alto: function () { return 250; },
            dibujar: function (g, ancho, alto, c) {
                var A = arbol(T), w = (ancho - 8) / 8, yT = 226, X = function (p, i) { return 4 + (i + 0.5) * w * Math.pow(2, p); }, Y = function (p) { return 178 - p * 52; }; geo = {w: w};
                g.lineWidth = 1; g.strokeStyle = c.gris; for (var p = 0; p < 3; p++) { A[p].forEach(function (_, i) { g.beginPath(); g.moveTo(X(p, i), Y(p)); g.lineTo(X(p + 1, i >> 1), Y(p + 1)); g.stroke(); }); }
                T.forEach(function (t, i) { g.beginPath(); g.moveTo(X(0, i), Y(0)); g.lineTo(X(0, i), yT); g.stroke(); });
                var letra = w < 50 ? '9px' : '12px';
                A.forEach(function (f, p) { f.forEach(function (v, i) {
                    var cambia = v !== A0[p][i], vecina = modo === 'probar' && sitio >= 0 && p < 3 && ((sitio >> p) ^ 1) === i, camino = modo === 'probar' && sitio >= 0 && (sitio >> p) === i, W = Math.min(w - 4, 52);
                    g.fillStyle = vecina ? c.verde : cambia ? c.rojo : camino ? '#d9e1ec' : '#f1f3f6'; g.fillRect(X(p, i) - W / 2, Y(p) - 11, W, 22); g.strokeStyle = c.acento; g.strokeRect(X(p, i) - W / 2, Y(p) - 11, W, 22);
                    g.fillStyle = vecina || cambia ? '#fff' : c.acento; g.font = letra + ' Consolas, monospace'; g.fillText(v, X(p, i), Y(p) + 1);
                }); });
                T.forEach(function (t, i) { g.fillStyle = t !== T0[i] ? c.rojo : i === sitio && modo === 'probar' ? c.verde : c.texto; g.font = (w < 50 ? '8.5px' : '12px') + ' system-ui, sans-serif'; g.fillText(t, X(0, i), yT + 8); });
            },
            info: function () {
                if (modo === 'cambiar') { var n = arbol(T).reduce(function (s, f, p) { return s + f.filter(function (v, i) { return v !== A0[p][i]; }).length; }, 0); return n ? 'Han cambiado <b>' + n + '</b> huellas, y entre ellas la de arriba.' : 'Abajo, un fichero en ocho trozos. Pulsa uno para cambiarle una letra.'; }
                return sitio < 0 ? 'Pulsa el trozo que quieras demostrar que está.' : 'Con el trozo «' + T[sitio] + '» y las <b>3</b> huellas en verde se calcula la de arriba. No hace falta enseñar los otros siete trozos.';
            },
            pulsar: function (x) { var i = Math.floor((x - 4) / geo.w); if (i < 0 || i > 7) { return; } if (modo === 'cambiar') { T[i] = T[i] === T0[i] ? T0[i].slice(0, -1) + 'X' : T0[i]; } else { sitio = i; } },
            botones: [['Demostrar que un trozo está', function (b) { modo = modo === 'cambiar' ? 'probar' : 'cambiar'; sitio = -1; T = T0.slice(); b.textContent = modo === 'cambiar' ? 'Demostrar que un trozo está' : 'Cambiar un trozo'; }], ['Como estaba', function () { T = T0.slice(); sitio = -1; }]]
        });
        mesa.dibujar();
    });
})();
