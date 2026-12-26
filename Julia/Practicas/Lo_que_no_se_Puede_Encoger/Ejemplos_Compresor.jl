#=
Ejemplos_Compresor.jl — prácticas del capítulo «Lo que no se puede encoger»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Qué trozos aprende
  2. Llegar al límite de una fuente conocida
  3. Parecidos entre textos, con un compresor
=#

## Preparación
include("../../Librerias/Compresor.jl")
using Printf, Random

## 1. Qué trozos aprende
# Los trozos más largos que ha encontrado en el Quijote: son palabras y frases que se repiten.
letras = collect(quijote())
trozos = trocear(letras)
hechos = String[]
for (viejo, s) in trozos
    push!(hechos, (viejo == 0 ? "" : hechos[viejo]) * (s === nothing ? "" : string(s)))
end
println(length(hechos), " trozos; los más largos:")
foreach(println, first(sort(hechos; by = length, rev = true), 8))

## 2. Llegar al límite de una fuente conocida
#=
Una moneda trucada: se sabe la entropía, y se ve lo despacio que Lempel–Ziv se acerca. A cambio, no necesita que le digan
que la moneda está trucada.
=#
Random.seed!(1)
@printf("entropía: %.3f bits por tirada\n", binaria(0.1))
for n in (10^3, 10^4, 10^5, 10^6)
    tiradas = rand(n) .< 0.1
    @printf("%8d tiradas: %.3f\n", n, ocupa(trocear(tiradas), 2) / n)
end

## 3. Parecidos entre textos, con un compresor
#=
Lo que cuesta comprimir B después de A, comparado con comprimir B solo: si A ayuda, es que se parecen.
=#
tam(x) = ocupa(trocear(collect(x)), 27)
ayuda(a, b) = 1 - (tam(a * b) - tam(a)) / tam(b)
uno, otro = quijote(60_000), quijote(6000; desde = 150_001)
revuelto = String(shuffle(collect(uno)))
@printf("el Quijote ayuda a comprimir más Quijote:      %4.0f %%\n", 100ayuda(uno, otro))
@printf("sus letras revueltas, a comprimir más Quijote: %4.0f %%\n", 100ayuda(revuelto, otro))
