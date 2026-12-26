#============================================================================

Entropia.jl — cuánto se ignora, medido en preguntas de sí o no

    include("Entropia.jl")
    sorpresa(1/8)                      # 3.0: tres bits
    entropia([1/2, 1/4, 1/4])          # 1.5 bits
    por_mitades([0.5, 0.25, 0.25])     # [1, 2, 2]: preguntas para cada uno

Las probabilidades van en una lista cualquiera; las que valen cero no cuentan.

============================================================================#

include("Letras.jl")

"""
    sorpresa(p) -> Float64

Los bits que da saber que ha ocurrido algo de probabilidad `p`: log₂(1/p).
"""
sorpresa(p) = -log2(p)

"""
    entropia(ps) -> Float64

La entropía, en bits: la sorpresa media de una lista de probabilidades.
"""
entropia(ps) = sum((p * sorpresa(p) for p in ps if p > 0); init = 0.0)

"""
    binaria(p) -> Float64

La entropía de una respuesta que es «sí» con probabilidad `p`.
"""
binaria(p) = entropia((p, 1 - p))

"""
    divergencia(ps, qs) -> Float64

Los bits que se desperdician al creer que las probabilidades son `qs` cuando
en realidad son `ps` (la divergencia de Kullback y Leibler).
"""
divergencia(ps, qs) = sum((p * log2(p / q) for (p, q) in zip(ps, qs) if p > 0);
                          init = 0.0)

"""
    por_mitades(ps) -> Vector{Int}

Una manera de preguntar: ordenar las cosas de más a menos probable y partir la
lista, cada vez, por donde los dos trozos pesen lo más parecido posible. Da el
número de preguntas que hacen falta para llegar a cada cosa.
"""
function por_mitades(ps)
    preguntas = zeros(Int, length(ps))
    function partir(grupo)
        length(grupo) == 1 && return
        pesos = cumsum(ps[grupo])
        corte = argmin(abs.(pesos[1:end-1] .- pesos[end] / 2))
        preguntas[grupo] .+= 1
        partir(grupo[1:corte])
        partir(grupo[corte+1:end])
    end
    partir(sortperm(ps; rev = true))
    return preguntas
end

"""
    de_media(ps, preguntas) -> Float64

El número medio de preguntas, si cada cosa sale con su probabilidad.
"""
de_media(ps, preguntas) = sum(ps .* preguntas)
