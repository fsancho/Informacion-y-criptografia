#=
Ejemplos_Registros.jl — prácticas del capítulo «Una máquina de fabricar claves»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Romper la mezcla registro a registro
  2. Qué tomas dan el período máximo
=#

## Preparación
include("../../Librerias/Registros.jl")
using Random

azar = MersenneTwister(1)

## 1. Romper la mezcla registro a registro
#=
Tres registros de longitudes 7, 9 y 11 mezclados. Se conocen 400 bits de la mezcla y las tomas, pero no las semillas. Se
busca primero la del segundo, sola: la que más coincide con la mezcla. Luego, la del tercero. La del primero, al final.
=#
const N = 400
semilla_al_azar(L) = [1; rand(azar, 0:1, L - 1)]
secretas = semilla_al_azar.((7, 9, 11))
tomas = ([1, 7], [4, 9], [2, 11])
m = mezclar((fabricar(secretas[i], tomas[i], N) for i in 1:3)...)
function mejor_semilla(L, nota)
    semillas = [[v >> j & 1 for j in 0:L-1] for v in 1:2^L-1]
    return semillas[argmax([nota(x) for x in semillas])]
end
b = mejor_semilla(9, x -> count(fabricar(x, tomas[2], N) .== m))
c = mejor_semilla(11, x -> count(fabricar(x, tomas[3], N) .== m))
a = mejor_semilla(7, x -> count(mezclar(fabricar(x, tomas[1], N), fabricar(b, tomas[2], N), fabricar(c, tomas[3], N)) .== m))
println("semillas encontradas: ", (a, b, c) == secretas, ", con ", 2^7 + 2^9 + 2^11, " pruebas en vez de ", 2^27)

## 2. Qué tomas dan el período máximo
# Todas las combinaciones de tomas que incluyen la última, para registros de 3 a 10 casillas.
for L in 3:10
    maximas = count(0:2^(L-1)-1) do v
        t = [[j for j in 1:L-1 if v >> (j - 1) & 1 == 1]; L]
        periodo([1; zeros(Int, L - 1)], t) == 2^L - 1
    end
    println("longitud $L: $maximas combinaciones de $(2^(L-1)) llegan a $(2^L - 1)")
end
