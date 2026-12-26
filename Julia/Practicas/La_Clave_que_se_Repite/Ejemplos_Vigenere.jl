#=
Ejemplos_Vigenere.jl — prácticas del capítulo «La clave que se repite»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Trozos repetidos, como Kasiski
  2. Una tabla desordenada, por tanteo
=#

## Preparación
include("../../Librerias/Vigenere.jl")
using Random

azar = MersenneTwister(5)

## 1. Trozos repetidos, como Kasiski
# Las distancias entre trozos de cinco letras repetidos: casi todas son múltiplos de la longitud de la clave.
secreto = collect(cifrar(quijote(3000; desde = 5000), "MOLINO"))
visto, distancias = Dict{String,Int}(), Int[]
for i in 1:length(secreto)-4
    trozo = String(secreto[i:i+4])
    haskey(visto, trozo) && push!(distancias, i - visto[trozo])
    visto[trozo] = i
end
println(length(distancias), " trozos repetidos; múltiplos de 6: ", count(d -> d % 6 == 0, distancias))
println("los primeros: ", first(distancias, 12))

## 2. Una tabla desordenada, por tanteo
#=
Cambiar cada letra por otra según una tabla tiene 27! claves. Pero se puede mejorar una tabla poco a poco: se intercambian
dos letras, y si el resultado suena más a español, se deja. Se mide con las parejas de letras seguidas.
=#
parejas = let m = numeros(quijote()), v = ones(27, 27)
    for i in 1:length(m)-1
        v[m[i]+1, m[i+1]+1] += 1
    end
    log2.(v ./ sum(v))
end
claro = numeros(quijote(1500; desde = 60_000))
tabla = shuffle(azar, 0:26)
cifrado = [tabla[x+1] for x in claro]
veces = zeros(27, 27)
for i in 1:length(cifrado)-1
    veces[cifrado[i]+1, cifrado[i+1]+1] += 1
end
puntos(t) = sum(veces[a, b] * parejas[t[a], t[b]] for a in 1:27, b in 1:27 if veces[a, b] > 0)
function trepar(puntos; intentos = 12)
    mejor, nota = collect(1:27), -Inf
    for _ in 1:intentos
        t = shuffle(azar, 1:27)
        s, sigue = puntos(t), true
        while sigue
            sigue = false
            for i in 1:26, j in i+1:27
                t[i], t[j] = t[j], t[i]
                nueva = puntos(t)
                if nueva > s
                    s, sigue = nueva, true
                else
                    t[i], t[j] = t[j], t[i]
                end
            end
        end
        s > nota && ((mejor, nota) = (copy(t), s))
    end
    return mejor
end
hallada = trepar(puntos)
println(first(texto([hallada[c+1] - 1 for c in cifrado]), 80))
println("letras bien descifradas: ", round(Int, 100count(hallada[c+1] - 1 == m for (c, m) in zip(cifrado, claro)) / length(claro)), " %")
