#=
Ejemplos_Reparto.jl — prácticas del capítulo «Que hagan falta tres»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Una imagen repartida entre cuatro
  2. Una votación secreta
=#

## Preparación
include("../../Librerias/Reparto.jl")
using Plots

azar = MersenneTwister(6)

## 1. Una imagen repartida entre cuatro
# Cada punto de la imagen es un secreto. Hacen falta dos de las cuatro partes. Una sola parece ruido.
p = 31
imagen = [15 + 15 * (abs(hypot(i - 20, j - 20) - 12) < 3 || abs(i - j) < 2) for i in 1:40, j in 1:40]
partes = [repartir(v, 2, 4, p; azar) for v in imagen]
parte(k) = [q[k][2] for q in partes]
junta = [juntar(q[[2, 4]], p) for q in partes]
println("recuperada con las partes 2 y 4: ", junta == imagen)
display(plot((heatmap(m; title = t, colorbar = false, ticks = false) for (m, t) in ((parte(2), "parte 2"), (parte(4), "parte 4"), (junta, "las dos")))...;
             layout = (1, 3), size = (800, 280)))

## 2. Una votación secreta
#=
Veinte personas votan 0 o 1. Cada voto se reparte entre tres urnas, y hacen falta las tres. Cada urna suma lo que recibe. Al
final se juntan las tres sumas: sale el recuento, y ninguna urna ha visto un voto.
=#
votos = rand(azar, 0:1, 20)
repartos = [repartir(v, 3, 3, p; azar) for v in votos]
urnas = [(i, mod(sum(r[i][2] for r in repartos), p)) for i in 1:3]
println("lo que recibe la urna 1: ", [r[1][2] for r in repartos])
println("síes: ", juntar(urnas, p), " (contados a la vista: ", sum(votos), ")")
