#=
Ejemplos_Canal.jl — prácticas del capítulo «Cuánto cabe en un cable»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Casi todos los códigos al azar son buenos
  2. Un código que se lee pasándose dudas
=#

## Preparación
include("../../Librerias/Canal.jl")
using Printf, Statistics, Plots

azar = MersenneTwister(3)

## 1. Casi todos los códigos al azar son buenos
# Cien códigos sorteados del mismo tamaño: ¿cuánto se parecen entre sí?
resultados = [fallos(codigo_al_azar(32, 8; azar), 32, 0.1; azar, veces = 1500) for _ in 1:100]
@printf("cien códigos de 256 palabras de 32 bits: fallan entre el %.1f %% y el %.1f %%; de media, el %.1f %%\n",
        100minimum(resultados), 100maximum(resultados), 100mean(resultados))
display(histogram(100resultados; label = "", xlabel = "% de mensajes mal leídos", ylabel = "códigos"))

## 2. Un código que se lee pasándose dudas
#=
La idea de Gallager (1962), en pequeño: cada comprobación mira pocos bits, y cada bit está en tres comprobaciones. Para
leer, se cambia una y otra vez el bit que está en más comprobaciones que fallan. No hace falta comparar con todas las
palabras, así que se puede hacer con palabras de miles de bits.
=#
function comprobaciones(n, por_fila; azar)             # cada bit, en tres; cada fila, con `por_fila` bits
    filas = Vector{Int}[]
    for _ in 1:3
        orden = randperm(azar, n)
        append!(filas, [orden[i:i+por_fila-1] for i in 1:por_fila:n])
    end
    return filas
end
function limpiar_errores(llega, filas; vueltas = 200)
    w = copy(llega)
    donde = [Int[] for _ in w]
    for (f, fila) in enumerate(filas), i in fila
        push!(donde[i], f)
    end
    for _ in 1:vueltas
        falla = [isodd(sum(w[i] for i in fila)) for fila in filas]
        any(falla) || break
        quejas = [count(falla[f] for f in unique(donde[i])) for i in eachindex(w)]
        peor = maximum(quejas)
        w[rand(azar, findall(==(peor), quejas))] ⊻= 1
    end
    return w
end
n = 1200
filas = comprobaciones(n, 6; azar)                     # la mitad de los bits, útiles
for p in (0.01, 0.02, 0.03, 0.04, 0.05)
    bien = count(1:20) do _
        llega = Int.(rand(azar, n) .< p)               # se manda la palabra todo ceros: por simetría, da igual cuál
        all(==(0), limpiar_errores(llega, filas))
    end
    @printf("ruido %.2f: se limpian del todo %2d de 20 palabras de %d bits (el límite de Shannon, ruido 0.11)\n", p, bien, n)
end
