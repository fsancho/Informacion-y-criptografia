#=
Ejemplos_Control.jl — prácticas del capítulo «La letra del DNI»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El reparto de las letras
  2. Un control que no suma: el de Verhoeff
  3. ¿Dónde está el error? Candidatos
=#

## Preparación
include("../../Librerias/Control.jl")
using Printf, Random

## 1. El reparto de las letras
# Si los números se reparten sin orden, cada letra sale igual de veces: una de cada 23.
Random.seed!(1)
veces = Dict(l => 0 for l in LETRAS_DNI)
for _ in 1:230_000
    veces[letra_dni(rand(1:99_999_999))] += 1
end
println("de 230 000 números, entre ", minimum(values(veces)), " y ", maximum(values(veces)), " de cada letra")

## 2. Un control que no suma: el de Verhoeff
#=
Con pesos y restos entre 10 no se pueden notar a la vez todos los cambios y todas las permutas. Verhoeff lo consiguió
(1969) con una «suma» de diez elementos en la que el orden importa: los giros y las simetrías de un pentágono. Los
números del 0 al 4 son giros; del 5 al 9, simetrías.
=#
function componer(a, b)                       # primero b, luego a
    a < 5 && b < 5 && return mod(a + b, 5)
    a < 5 && return 5 + mod(a + b - 5, 5)
    b < 5 && return 5 + mod(a - 5 - b, 5)
    return mod(a - b, 5)
end
barajar = [1, 5, 7, 6, 2, 8, 3, 0, 9, 4]      # la permutación que se aplica cada vez más veces según el lugar
function verhoeff(cifras)
    total = 0
    for (i, c) in enumerate(cifras)
        for _ in 1:i
            c = barajar[c+1]
        end
        total = componer(total, c)
    end
    return total
end
r = cuelan(verhoeff, 10)
@printf("Verhoeff:  una cifra %.2f %%   permutas %.2f %%   dos cifras %.1f %%\n", 100r.una, 100r.giro, 100r.dos)

## 3. ¿Dónde está el error? Candidatos
#=
Con la letra se sabe que hay un error, pero ¿cuántos números a un solo cambio de distancia tienen esa letra? Uno por cada
lugar, a veces: por eso no se puede arreglar.
=#
escrito, letra = 45072196, letra_dni(45072916)
candidatos = [escrito + d * 10^k for k in 0:7 for d in -9:9
              if d != 0 && 0 <= escrito ÷ 10^k % 10 + d <= 9 && letra_dni(escrito + d * 10^k) == letra]
println("escrito $escrito, con la letra $letra (no cuadra). Podría ser: ", candidatos)
