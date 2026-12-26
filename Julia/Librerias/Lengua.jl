#============================================================================

Lengua.jl — cuánto ayuda lo leído a adivinar lo que sigue

Un MODELO de orden k apunta, para cada grupo de hasta k letras, qué letras han
venido detrás y cuántas veces. Con eso da probabilidades a la letra siguiente.

    include("Lengua.jl")
    condicionada(quijote(), 2)              # bits por letra, sabiendo dos
    m = aprender(quijote(), 4)
    probabilidades(m, "QUIJOT")             # la E, casi segura
    bits_por_letra(m, "UN TEXTO NUEVO")     # lo que cuesta escribirlo con él
    imitar(m, 80)                           # ochenta letras inventadas

============================================================================#

include("Entropia.jl")
using Random

"""
    condicionada(txt, k) -> Float64

La entropía de una letra del texto cuando se conocen las `k` anteriores,
medida con las frecuencias del propio texto: H(k+1 letras) − H(k letras).
"""
function condicionada(txt, k)
    letras = collect(txt)
    grupos(m) = [String(letras[i:i+m-1]) for i in 1:length(letras)-m+1]
    largo = entropia(values(frecuencias(grupos(k + 1))))
    return k == 0 ? largo : largo - entropia(values(frecuencias(grupos(k))))
end

struct Modelo
    orden::Int
    veces::Vector{Dict{String,Dict{Char,Int}}}    # veces[j+1]: tras j letras
end

"""
    aprender(txt, k) -> Modelo

Lee un texto y apunta qué letra viene detrás de cada grupo de 0, 1, …, k.
"""
function aprender(txt, k)
    letras = collect(limpiar(txt))
    veces = [Dict{String,Dict{Char,Int}}() for _ in 0:k]
    for i in eachindex(letras), j in 0:min(k, i - 1)
        detras = get!(Dict{Char,Int}, veces[j+1], String(letras[i-j:i-1]))
        detras[letras[i]] = get(detras, letras[i], 0) + 1
    end
    return Modelo(k, veces)
end

"""
    probabilidades(modelo, antes; peso = 3) -> Dict{Char,Float64}

Las probabilidades de la letra que sigue a `antes`. Empieza sin saber nada
(1/27 para todas) y las va corrigiendo con lo visto tras una letra, tras dos…
Lo que se sabía cuenta como `peso` observaciones más.
"""
function probabilidades(modelo, antes; peso = 3)
    letras = collect(antes)
    ps = Dict(c => 1 / 27 for c in ABC)
    for j in 0:min(modelo.orden, length(letras))
        detras = get(modelo.veces[j+1], String(letras[end-j+1:end]), nothing)
        detras === nothing && break
        total = sum(values(detras))
        for c in ABC
            ps[c] = (get(detras, c, 0) + peso * ps[c]) / (total + peso)
        end
    end
    return ps
end

"""
    bits_por_letra(modelo, txt) -> Float64

Lo que cuesta, de media, escribir un texto con palabras hechas a la medida de
las probabilidades del modelo. Nunca es menos que la entropía de verdad.
"""
function bits_por_letra(modelo, txt)
    letras = collect(limpiar(txt))
    k = modelo.orden
    return sum(sorpresa(probabilidades(modelo, letras[max(1, i - k):i-1])[letras[i]])
               for i in eachindex(letras)) / length(letras)
end

"""
    intentos(modelo, txt) -> Vector{Int}

El juego de Shannon, jugado por el modelo: para cada letra, cuántas ha tenido
que decir, de la más a la menos probable, hasta acertar.
"""
function intentos(modelo, txt)
    letras = collect(limpiar(txt))
    k = modelo.orden
    return map(eachindex(letras)) do i
        ps = probabilidades(modelo, letras[max(1, i - k):i-1])
        count(c -> (ps[c], c) >= (ps[letras[i]], letras[i]), ABC)
    end
end

"""
    imitar(modelo, n; semilla = 1) -> String

`n` letras sorteadas una a una con las probabilidades del modelo.
"""
function imitar(modelo, n; semilla = 1)
    azar, letras = MersenneTwister(semilla), Char[]
    for _ in 1:n
        ps = probabilidades(modelo, letras[max(1, end - modelo.orden + 1):end];
                            peso = 0.01)
        u, elegida = rand(azar), 'A'
        for c in ABC
            elegida = c
            u -= ps[c]
            u < 0 && break
        end
        push!(letras, elegida)
    end
    return String(letras)
end
