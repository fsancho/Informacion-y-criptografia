#============================================================================

Huffman.jl — códigos de ceros y unos que se leen sin separaciones

Un CÓDIGO es un diccionario que da a cada símbolo su palabra de ceros y unos:
Dict('A' => "0", 'B' => "10", 'C' => "11").

    include("Huffman.jl")
    codigo = huffman(frecuencias(collect("ABRACADABRA")))
    bits = codificar("ABRACADABRA", codigo)
    descodificar(bits, codigo)               # ['A', 'B', 'R', …]
    kraft(codigo)                            # 1.0

============================================================================#

include("Entropia.jl")

"""
    huffman(frec) -> Dict

El código de Huffman de unos símbolos con sus frecuencias: une una y otra vez
los dos grupos que menos pesan, y añade un 0 delante a las palabras de uno y
un 1 a las del otro.
"""
function huffman(frec)
    palabra = Dict(s => "" for s in keys(frec))
    grupos = [(p, [s]) for (s, p) in sort(collect(frec); by = string ∘ first)]
    length(grupos) == 1 && return Dict(s => "0" for s in keys(frec))
    while length(grupos) > 1
        sort!(grupos; by = first)               # los que menos pesan, delante
        (p1, a), (p2, b) = popfirst!(grupos), popfirst!(grupos)
        foreach(s -> palabra[s] = "0" * palabra[s], a)
        foreach(s -> palabra[s] = "1" * palabra[s], b)
        push!(grupos, (p1 + p2, vcat(a, b)))
    end
    return palabra
end

"""
    codificar(mensaje, codigo) -> String

El mensaje, símbolo a símbolo, en ceros y unos y sin separaciones.
"""
codificar(mensaje, codigo) = join(codigo[s] for s in mensaje)

"""
    descodificar(bits, codigo) -> Vector

Lee de izquierda a derecha: en cuanto lo leído es una palabra del código, la
apunta y empieza otra. Solo acierta seguro si el código es prefijo.
"""
function descodificar(bits, codigo)
    simbolo = Dict(p => s for (s, p) in codigo)
    mensaje, leido = keytype(codigo)[], ""
    for b in bits
        leido *= b
        if haskey(simbolo, leido)
            push!(mensaje, simbolo[leido])
            leido = ""
        end
    end
    return mensaje
end

"""
    lecturas(bits, codigo) -> Vector{String}

Todas las maneras de leer una lista de bits con un código, sea como sea.
"""
function lecturas(bits, codigo)
    isempty(bits) && return [""]
    todas = String[]
    for (s, p) in sort(collect(codigo); by = first)
        if startswith(bits, p)
            append!(todas, string.(s, lecturas(bits[length(p)+1:end], codigo)))
        end
    end
    return todas
end

"""
    es_prefijo(codigo) -> Bool

Si ninguna palabra del código es el principio de otra.
"""
function es_prefijo(codigo)
    palabras = collect(values(codigo))
    return !any(i != j && startswith(palabras[j], palabras[i])
                for i in eachindex(palabras), j in eachindex(palabras))
end

"""
    kraft(codigo) -> Float64

La suma de 2^(−longitud) de las palabras: lo que ocupan en el árbol.
"""
kraft(codigo) = sum(2.0^-length(p) for p in values(codigo))

"""
    longitud_media(codigo, frec) -> Float64

Los bits por símbolo que gasta el código, de media.
"""
longitud_media(codigo, frec) = sum(p * length(codigo[s]) for (s, p) in frec)

"""
    bloques(frec, n) -> Dict

Las frecuencias de los grupos de `n` símbolos seguidos, si son independientes.
"""
function bloques(frec, n)
    n == 1 && return Dict(string(s) => p for (s, p) in frec)
    return Dict(string(a, s) => pa * p for (a, pa) in bloques(frec, n - 1)
                for (s, p) in frec)
end
