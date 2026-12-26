#============================================================================

Compresor.jl — comprimir haciendo el diccionario sobre la marcha

El método de Lempel y Ziv (1978): el mensaje se corta en trozos, y cada trozo
es uno que ya había salido más un símbolo nuevo. Se escriben el número del
trozo viejo y el símbolo.

    include("Compresor.jl")
    trozos = trocear("ABABABA")        # [(0,'A'), (0,'B'), (1,'B'), (3,'A')]
    recomponer(trozos)                 # ['A', 'B', 'A', …]
    comprimir("ABABABA")               # los mismos trozos, en ceros y unos
    ocupa(trozos, 27)                  # cuántos bits son, sin escribirlos

============================================================================#

include("Entropia.jl")

"""
    trocear(mensaje) -> Vector{Tuple}

Los trozos de Lempel y Ziv: parejas (número del trozo que se repite, símbolo
que se añade). El trozo 0 es el vacío.
"""
function trocear(mensaje)
    S = eltype(mensaje)
    numero = Dict{Tuple{Int,S},Int}()          # (trozo, símbolo) → trozo nuevo
    trozos, actual = Tuple{Int,Union{S,Nothing}}[], 0
    for s in mensaje
        if haskey(numero, (actual, s))
            actual = numero[(actual, s)]       # ya se conoce: sigue creciendo
        else
            push!(trozos, (actual, s))
            numero[(actual, s)] = length(trozos)
            actual = 0
        end
    end
    actual > 0 && push!(trozos, (actual, nothing))   # el final, a medias
    return trozos
end

"""
    recomponer(trozos) -> Vector

El mensaje, a partir de sus trozos.
"""
function recomponer(trozos)
    S = Base.nonnothingtype(fieldtype(eltype(trozos), 2))
    hechos = Vector{S}[]
    for (viejo, s) in trozos
        nuevo = viejo == 0 ? S[] : copy(hechos[viejo])
        s === nothing || push!(nuevo, s)
        push!(hechos, nuevo)
    end
    return reduce(vcat, hechos; init = S[])
end

"Las cifras en base dos que hacen falta para distinguir `n` cosas."
cifras(n) = n <= 1 ? 0 : ndigits(n - 1; base = 2)

"""
    ocupa(trozos, alfabeto) -> Int

Los bits que ocupan los trozos: en el que hace `i`, el número de un trozo
viejo (hay `i` posibles, con el vacío) y un símbolo del alfabeto.
"""
ocupa(trozos, alfabeto) = sum(cifras(i) + (t[2] === nothing ? 0 : cifras(alfabeto))
                              for (i, t) in enumerate(trozos); init = 0)

"""
    comprimir(mensaje) -> String

El mensaje comprimido, en ceros y unos. Admite letras (de las 27) o un texto
que ya sea de ceros y unos.
"""
function comprimir(mensaje)
    de_bits = all(in("01"), mensaje)
    alfabeto = de_bits ? 2 : 27
    lugar(s) = de_bits ? s - '0' : LUGAR[s]
    escribe(n, c) = c == 0 ? "" : string(n; base = 2, pad = c)
    partes = map(enumerate(trocear(collect(mensaje)))) do (i, (viejo, s))
        escribe(viejo, cifras(i)) *
            (s === nothing ? "" : escribe(lugar(s), cifras(alfabeto)))
    end
    return join(partes)
end
