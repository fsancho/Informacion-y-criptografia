#=
Ejemplos_Polinomios.jl — prácticas del capítulo «Una mancha en el código»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un dibujo con una mancha
  2. Un cuerpo con dieciséis elementos
=#

## Preparación
include("../../Librerias/Polinomios.jl")
using Random, Plots

azar = MersenneTwister(1)

## 1. Un dibujo con una mancha
#=
Un dibujo de 16 × 16 con 31 tonos. Cada columna se guarda con 14 números más, así que aguanta 7 errores por columna. La
mancha tapa un cuadrado de 7 × 9.
=#
p = 31
dibujo = [round(Int, 15 + 14 * sin(i / 2.5) * cos(j / 3)) for i in 1:16, j in 1:16]
guardado = reduce(hcat, [enviar(dibujo[:, j], 30, p) for j in 1:16])
manchado = copy(guardado)
manchado[12:18, 5:13] .= 0
leido = reduce(hcat, [something(corregir(1:30, manchado[:, j], 16, p), fill(0, 16)) for j in 1:16])
println("columnas recuperadas: ", count(leido[:, j] == dibujo[:, j] for j in 1:16), " de 16")
display(plot(heatmap(manchado; title = "lo guardado, con la mancha"), heatmap(leido; title = "lo que se lee");
             colorbar = false, size = (800, 350), yflip = true))

## 2. Un cuerpo con dieciséis elementos
#=
Los números de 0 a 15, vistos como polinomios de ceros y unos. Se suma sin llevar (xor) y se multiplica como polinomios,
quitando múltiplos de x⁴ + x + 1 (en base dos, 10011). Todos menos el 0 tienen inverso, aunque 16 no sea primo.
=#
function por16(a, b)
    c = 0
    for k in 0:3
        b >> k & 1 == 1 && (c ⊻= a << k)
    end
    for k in 6:-1:4
        c >> k & 1 == 1 && (c ⊻= 0b10011 << (k - 4))
    end
    return c
end
for a in 1:15
    print(a, " → ", findfirst(b -> por16(a, b) == 1, 1:15), a < 15 ? ";  " : "\n")
end
println("con restos de 16 solo tienen inverso ", count(a -> gcd(a, 16) == 1, 1:15), " de los 15")
