#=
Ejemplos_Cuaderno.jl — prácticas del capítulo «Un secreto perfecto»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Tirar del hilo
  2. Cuántas hojas gastadas delatan un cuaderno mal sorteado
=#

## Preparación
include("../../Librerias/Cuaderno.jl")
using Printf

azar = MersenneTwister(4)

## 1. Tirar del hilo
#=
Dos mensajes con el mismo cuaderno. Se conocen las primeras letras del primero, y se alargan los dos a la vez: en cada paso
se prueban las 27 letras siguientes y se guardan las mejores parejas, según cómo suenan los dos textos.
=#
m1, m2 = quijote(60; desde = 5740), quijote(60; desde = 60_000)
k = cuaderno(60; azar)
resta = mod.(numeros(sumar(m1, k)) .- numeros(sumar(m2, k)), 27)
function hilo(resta, sabido; guardar = 3000)
    a = numeros(sabido)
    lista = [(0.0, a, mod.(a .- resta[eachindex(a)], 27))]
    for i in length(a)+1:length(resta)
        nuevas = [(s + PAREJAS[x[end]+1, l+1] + PAREJAS[y[end]+1, mod(l - resta[i], 27)+1], [x; l], [y; mod(l - resta[i], 27)])
                  for (s, x, y) in lista for l in 0:26]
        lista = first(sort(nuevas; by = first, rev = true), guardar)
    end
    return lista[1]
end
_, x, y = hilo(resta, m1[1:9])
println("hallado:   ", texto(x), "\nde verdad: ", m1)
println("hallado:   ", texto(y), "\nde verdad: ", m2)
println("letras bien: ", count(x .== numeros(m1)), " de 60 (mirando solo parejas de letras; con palabras enteras saldrían casi todas)")

## 2. Cuántas hojas gastadas delatan un cuaderno mal sorteado
# Un «cuaderno» en el que el 0 sale un poco más de la cuenta. Se cifra muchas veces la misma letra: ¿cuándo se nota?
torcido(n) = [rand(azar) < 0.02 ? 0 : rand(azar, 0:26) for _ in 1:n]
for n in (100, 1000, 10_000, 100_000)
    ceros = count(==(0), torcido(n)) / n
    ruido_normal = sqrt(1 / 27 * 26 / 27 / n)
    @printf("%6d letras: el 0 sale el %.2f %% (debería, el %.2f ± %.2f %%)\n", n, 100ceros, 100 / 27, 200ruido_normal)
end
