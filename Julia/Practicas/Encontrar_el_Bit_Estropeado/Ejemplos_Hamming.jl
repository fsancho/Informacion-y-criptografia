#=
Ejemplos_Hamming.jl — prácticas del capítulo «Encontrar el bit estropeado»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Mandar un texto por un cable con ruido
  2. Palabras más largas: menos gasto y menos protección
  3. El juego de los sombreros
=#

## Preparación
include("../../Librerias/Hamming.jl")
include("../../Librerias/Letras.jl")
using Printf, Statistics

azar = MersenneTwister(2)

## 1. Mandar un texto por un cable con ruido
# Cada letra son 5 bits; se mandan en grupos de cuatro, con y sin código.
mensaje = "ENUNLUGARDELAMANCHADECUYONOMBRENOQUIEROACORDARME"
bits = reduce(vcat, digits(n; base = 2, pad = 5) for n in numeros(mensaje))
en_letras(b) = texto(min.(26, [sum(b[i+k] * 2^k for k in 0:4) for i in 1:5:length(b)-4]))
p = 0.03
println("sin código:  ", en_letras(estropear(bits, p; azar)))
recibido = Int[]
for i in 1:4:length(bits)
    append!(recibido, datos(arreglar(estropear(hamming(bits[i:i+3]), p; azar))))
end
println("con Hamming: ", en_letras(recibido))

## 2. Palabras más largas: menos gasto y menos protección
println("bits  datos  gasto   se pierde (p = 0.001)")
for r in 2:9
    n = 2^r - 1
    falla = 1 - 0.999^n - n * 0.001 * 0.999^(n - 1)
    @printf("%4d %5d %6.1f %%  %.5f\n", n, n - r, 100r / n, falla)
end

## 3. El juego de los sombreros
#=
Cada persona, en su lugar, prueba los dos colores: si con uno de ellos la fila sería una palabra del código, dice el otro.
Se gana siempre que la fila NO sea una palabra del código: 7 de cada 8 veces.
=#
function gana(fila)
    dicho = map(1:7) do i
        for color in 0:1
            prueba = copy(fila)
            prueba[i] = color
            sindrome(prueba) == 0 && return 1 - color
        end
        return nothing                                   # se calla
    end
    hablan = findall(!isnothing, dicho)
    return !isempty(hablan) && all(dicho[i] == fila[i] for i in hablan)
end
@printf("ganan %d de las 128 filas posibles\n", count(gana(digits(k; base = 2, pad = 7)) for k in 0:127))
