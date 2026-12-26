#============================================================================

Prueba.jl — convencer de que se sabe algo sin decirlo

Todo pasa con las potencias de g, con restos de un primo p = 2q + 1. El secreto
es una x; lo que se publica, y = g^x.

    include("Prueba.jl")
    x, y = llaves_schnorr(GRUPO)
    r, t = comprometer(GRUPO)               # 1. quien prueba manda t
    c = rand(0:GRUPO.q-1)                   # 2. quien duda pregunta
    s = responder(x, r, c, GRUPO)           # 3. la respuesta
    convence(y, t, c, s, GRUPO)             # true
    f = firmar("hola", x, GRUPO)            # lo mismo, sin nadie que pregunte
    firma_buena("hola", f, y, GRUPO)

============================================================================#

include("Huella.jl")

"Un primo seguro de 61 bits, su q y el 4: para hacer pruebas deprisa."
const GRUPO = let p = primo_seguro(big(2)^60)
    (p = p, q = (p - 1) ÷ 2, g = big(4))
end

"El secreto x y lo que se publica, y = g^x."
function llaves_schnorr(G; azar = Random.default_rng())
    x = rand(azar, 1:G.q-1)
    return x, potencia(G.g, x, G.p)
end

"El primer mensaje: t = g^r, con r sorteado y guardado."
function comprometer(G; azar = Random.default_rng())
    r = rand(azar, 0:G.q-1)
    return r, potencia(G.g, r, G.p)
end

"La respuesta a la pregunta c: r + c·x, con restos de q."
responder(x, r, c, G) = mod(r + c * x, G.q)

"¿Es buena la respuesta? g^s tiene que ser t·y^c."
convence(y, t, c, s, G) =
    potencia(G.g, s, G.p) == producto(t, potencia(y, c, G.p), G.p)

"""
    fingir(y, G; retos, azar) -> (t, c, s)

Una conversación que convence, hecha SIN saber el secreto: se eligen primero
la pregunta y la respuesta, y se calcula el primer mensaje.
"""
function fingir(y, G; retos = G.q, azar = Random.default_rng())
    c, s = rand(azar, 0:retos-1), rand(azar, 0:G.q-1)
    t = producto(potencia(G.g, s, G.p),
                 potencia(invmod(y, G.p), c, G.p), G.p)
    return t, c, s
end

"La pregunta que haría la huella: depende de t y del mensaje."
pregunta(t, mensaje, G) =
    mod(parse(BigInt, huella(string(t, "|", mensaje)); base = 16), G.q)

"La firma de un mensaje: (t, s)."
function firmar(mensaje, x, G; azar = Random.default_rng())
    r, t = comprometer(G; azar)
    return (t = t, s = responder(x, r, pregunta(t, mensaje, G), G))
end

"¿Firmó este mensaje quien publicó y?"
firma_buena(mensaje, f, y, G) =
    convence(y, f.t, pregunta(f.t, mensaje, G), f.s, G)

"""
    cueva(sabe, rondas; azar) -> Bool

Una visita a la cueva: ¿sale siempre por el lado que le piden? Quien no sabe
abrir la puerta solo acierta si entró por ese lado.
"""
cueva(sabe, rondas; azar = Random.default_rng()) =
    all(sabe || rand(azar, Bool) == rand(azar, Bool) for _ in 1:rondas)
