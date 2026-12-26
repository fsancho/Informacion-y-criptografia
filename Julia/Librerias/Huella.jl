#============================================================================

Huella.jl — resumir cualquier cosa en unas pocas cifras

La huella de verdad es SHA-256, que viene con Julia. Aquí se puede recortar a
los bits que se quiera, para ver qué pasa cuando son pocos.

    include("Huella.jl")
    huella("hola")                          # 64 cifras en base 16
    huella_corta("hola", 20)                # un número de 20 bits
    arbol = arbol_huellas(["a", "b", "c", "d"])
    camino = camino_hasta(arbol, 3)         # lo que hace falta para probarlo
    comprobar_camino("c", 3, camino, arbol[end][1])

============================================================================#

using SHA, Random
include("Acuerdo.jl")

"La huella SHA-256 de un texto, en base 16."
huella(texto) = bytes2hex(sha256(texto))

"Los primeros `bits` de la huella, como número."
huella_corta(texto, bits) =
    parse(BigInt, huella(texto); base = 16) >> (256 - bits) % UInt64

"""
    buscar_choque(bits; azar) -> (uno, otro, pruebas)

Dos textos distintos con la misma huella de `bits` bits: guarda todas las que
van saliendo hasta que una se repite.
"""
function buscar_choque(bits; azar = Random.default_rng())
    vistas = Dict{UInt64,String}()
    for pruebas in 1:typemax(Int)
        t = randstring(azar, 12)
        h = huella_corta(t, bits)
        haskey(vistas, h) && vistas[h] != t && return vistas[h], t, pruebas
        vistas[h] = t
    end
end

"""
    buscar_igual(texto, bits; azar) -> (otro, pruebas)

Otro texto con la misma huella de `bits` bits que uno dado.
"""
function buscar_igual(texto, bits; azar = Random.default_rng())
    meta = huella_corta(texto, bits)
    for pruebas in 1:typemax(Int)
        t = randstring(azar, 12)
        t != texto && huella_corta(t, bits) == meta && return t, pruebas
    end
end

"""
    arbol_huellas(trozos) -> Vector{Vector{String}}

El árbol de Merkle: abajo, la huella de cada trozo; en cada piso, la huella de
cada dos. Si sobra una, sube repetida. El último piso tiene una sola: la raíz.
Para comparar listas de distinta longitud hay que dar también el número de
trozos: ["a", "b", "c"] y ["a", "b", "c", "c"] tienen la misma raíz.
"""
function arbol_huellas(trozos)
    pisos = [[huella("0" * t) for t in trozos]]
    while length(pisos[end]) > 1
        p = pisos[end]
        push!(pisos, [huella("1" * p[i] * p[min(i + 1, end)])
                      for i in 1:2:length(p)])
    end
    return pisos
end

"""
    camino_hasta(arbol, i) -> Vector{String}

Las huellas vecinas que hay que dar para que otra persona compruebe el trozo
`i` conociendo solo la raíz: una por piso.
"""
function camino_hasta(arbol, i)
    camino = String[]
    for p in arbol[1:end-1]
        push!(camino, p[min(isodd(i) ? i + 1 : i - 1, end)])
        i = (i + 1) ÷ 2
    end
    return camino
end

"""
    comprobar_camino(trozo, i, camino, raiz) -> Bool

¿Es ese el trozo número `i` del fichero que tiene esa raíz?
"""
function comprobar_camino(trozo, i, camino, raiz)
    h = huella("0" * trozo)
    for vecina in camino
        h = isodd(i) ? huella("1" * h * vecina) : huella("1" * vecina * h)
        i = (i + 1) ÷ 2
    end
    return h == raiz
end
