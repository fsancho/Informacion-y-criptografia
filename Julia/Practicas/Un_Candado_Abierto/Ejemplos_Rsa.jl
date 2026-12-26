#=
Ejemplos_Rsa.jl — prácticas del capítulo «Un candado abierto»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Muchos candados y un sorteo malo
  2. La misma nota para tres
=#

## Preparación
include("../../Librerias/Rsa.jl")
using Random

azar = MersenneTwister(1)

## 1. Muchos candados y un sorteo malo
#=
Doscientos aparatos hacen su candado con dos primos de doce cifras, pero el sorteo solo tiene quinientos primos distintos.
Separar uno cuesta trabajo. Comparar cada dos con el máximo común divisor, nada.
=#
bolsa = [siguiente_primo(rand(azar, big(10)^11:big(10)^12)) for _ in 1:500]
candados = [prod(bolsa[randperm(azar, 500)[1:2]]) for _ in 1:200]
rotos = [i for i in 1:200 if any(1 < gcd(candados[i], candados[j]) < candados[i] for j in 1:200 if j != i)]
println("de 200 candados, se abren ", length(rotos), " solo comparándolos entre sí")

## 2. La misma nota para tres
#=
El mismo mensaje, con exponente 3, a tres personas. Con los tres restos se reconstruye m³ entero, porque es menor que el
producto de los tres n. Y de un cubo entero se saca la raíz.
=#
primo_para_3(desde) = (q = siguiente_primo(desde); q % 3 == 2 ? q : primo_para_3(q + 1))
ns = [primo_para_3(rand(azar, big(10)^39:big(10)^40)) * primo_para_3(rand(azar, big(10)^39:big(10)^40)) for _ in 1:3]
m = a_numero("LAFIESTAESELVIERNESENLAPLAYA")
cs = [potencia(m, 3, n) for n in ns]
function juntar_restos(cs, ns)                       # el número menor que el producto que deja esos restos
    N = prod(ns)
    return mod(sum(c * (N ÷ n) * invmod(N ÷ n, n) for (c, n) in zip(cs, ns)), N)
end
function raiz_cubica(v)
    abajo, arriba = big(0), v
    while abajo < arriba
        medio = (abajo + arriba + 1) ÷ 2
        medio^3 <= v ? (abajo = medio) : (arriba = medio - 1)
    end
    return abajo
end
println("leído sin ninguna llave: ", a_mensaje(raiz_cubica(juntar_restos(cs, ns))))
