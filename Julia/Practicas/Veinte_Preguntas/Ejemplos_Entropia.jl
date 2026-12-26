#=
Ejemplos_Entropia.jl — prácticas del capítulo «Veinte preguntas»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. La entropía de contraseñas elegidas de varias maneras
  2. ¿Cuántos datos hacen falta para medir una entropía?
  3. La mejor pregunta del «¿Quién es quién?»
=#

## Preparación
include("../../Librerias/Entropia.jl")
using Printf, Random, Plots

## 1. La entropía de contraseñas elegidas de varias maneras
# Lo que cuenta es de cuántas maneras igual de probables se podía haber elegido.
maneras = ["ocho letras sorteadas" => 27.0^8,
           "una palabra de 80 000 y dos cifras" => 80_000 * 100.0,
           "cuatro palabras sorteadas entre 2048" => 2048.0^4,
           "una fecha de los últimos 80 años" => 80 * 365.25]
for (nombre, cuantas) in maneras
    @printf("%-38s %5.1f bits\n", nombre, log2(cuantas))
end

## 2. ¿Cuántos datos hacen falta para medir una entropía?
#=
La entropía calculada con las frecuencias de una muestra sale, de media, BAJA: lo que aún no ha salido no cuenta. Con las
letras del Quijote se ve cuántas hacen falta para fiarse.
=#
largo = quijote()
verdad = entropia(values(frecuencias(collect(largo))))
Random.seed!(1)
todas = collect(largo)
for n in (30, 100, 300, 1000, 10_000)
    medias = [entropia(values(frecuencias(rand(todas, n)))) for _ in 1:200]
    @printf("con %5d letras: %.3f de media (con todas, %.3f)\n", n, sum(medias) / 200, verdad)
end

## 3. La mejor pregunta del «¿Quién es quién?»
#=
Veinticuatro personas, cada una con cinco rasgos de sí o no. Se elige siempre la pregunta con más entropía, y se cuenta
cuántas hacen falta. Con preguntas perfectas serían log₂ 24 ≈ 4.6.
=#
Random.seed!(3)
rasgos = rand(24, 9) .< [0.5 0.4 0.3 0.25 0.2 0.5 0.35 0.45 0.3]
function preguntas_hasta(quien)
    quedan, hechas = collect(1:24), 0
    while length(quedan) > 1
        valor = [binaria(sum(rasgos[quedan, r]) / length(quedan)) for r in 1:9]
        maximum(valor) == 0 && return hechas + length(quedan) / 2       # (iguales en todo: a probar uno a uno)
        r = argmax(valor)
        quedan = filter(k -> rasgos[k, r] == rasgos[quien, r], quedan)
        hechas += 1
    end
    return hechas
end
cuantas = [preguntas_hasta(q) for q in 1:24]
println("preguntas: ", cuantas)
@printf("de media %.2f; el mínimo teórico, %.2f\n", sum(cuantas) / 24, log2(24))
