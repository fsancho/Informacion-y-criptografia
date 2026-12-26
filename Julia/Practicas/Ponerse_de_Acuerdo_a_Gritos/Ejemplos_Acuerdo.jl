#=
Ejemplos_Acuerdo.jl — prácticas del capítulo «Ponerse de acuerdo a gritos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Una conversación entera
  2. Los órdenes que hay
=#

## Preparación
include("../../Librerias/Acuerdo.jl")
include("../../Librerias/Cuaderno.jl")
using Random

azar = MersenneTwister(1)

## 1. Una conversación entera
#=
Se acuerda una clave, y con ella se pone en marcha un generador que hace de cuaderno. (El generador de Julia sirve para
verlo, no para guardar secretos de verdad.)
=#
p = primo_seguro(big(10)^40)
a, b = rand(azar, big(1):p÷2, 2)
A, B = potencia(big(4), a, p), potencia(big(4), b, p)
clave_ana, clave_bruno = potencia(B, a, p), potencia(A, b, p)
hojas(clave, n) = cuaderno(n; azar = MersenneTwister(clave % 2^31))
mensaje = "NOSVEMOSELLUNESALASOCHO"
cifrado = sumar(mensaje, hojas(clave_ana, length(mensaje)))
println("por el cable: ", A, ", ", B, " y ", cifrado)
println("Bruno lee:    ", restar(cifrado, hojas(clave_bruno, length(cifrado))))

## 2. Los órdenes que hay
# Con restos de un primo, el orden siempre divide a p − 1. ¿Cuántos números tienen cada orden?
for p in (31, 47)
    ordenes = [orden(g, p) for g in 1:p-1]
    println("p = $p: ", join(("$d → $(count(==(d), ordenes))" for d in sort(unique(ordenes))), ", "))
end
