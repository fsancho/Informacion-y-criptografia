#=
Ejemplos_Prueba.jl — prácticas del capítulo «Demostrar que se sabe»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un mapa de tres colores, sin enseñarlo
  2. Un acuerdo firmado
=#

## Preparación
include("../../Librerias/Prueba.jl")

azar = MersenneTwister(1)

## 1. Un mapa de tres colores, sin enseñarlo
#=
Seis países y sus fronteras. En cada ronda, Ana baraja los tres colores y manda la huella de cada país con su color y un texto
sorteado: es como tapar las casillas. Bruno elige una frontera, y Ana destapa esos dos países.
=#
fronteras = [(1, 2), (1, 3), (2, 3), (2, 4), (3, 4), (3, 5), (4, 5), (4, 6), (5, 6)]
bueno, malo = [1, 2, 3, 1, 2, 3], [1, 2, 3, 1, 2, 2]    # en el segundo, 5 y 6 coinciden
function ronda(colores)
    barajados = shuffle(azar, 1:3)[colores]
    sal = [randstring(azar, 20) for _ in 1:6]
    tapados = [huella("$(barajados[i])$(sal[i])") for i in 1:6]
    a, b = rand(azar, fronteras)
    destapa(i) = huella("$(barajados[i])$(sal[i])") == tapados[i]
    return destapa(a) && destapa(b) && barajados[a] != barajados[b]
end
for (nombre, colores) in (("bueno", bueno), ("con un fallo", malo)), rondas in (1, 10, 40)
    pasa = count(all(ronda(colores) for _ in 1:rondas) for _ in 1:500) / 500
    println("mapa $nombre, $rondas rondas: convence el $(round(100pasa; digits = 1)) % de las veces")
end

## 2. Un acuerdo firmado
#=
El acuerdo a gritos, con firmas: cada persona firma lo que dice. Eva, en medio, puede cambiar los números, pero no firmar por
nadie.
=#
G = GRUPO
(xa, ya), (xb, yb), (xe, ye) = (llaves_schnorr(G; azar) for _ in 1:3)
a, A = comprometer(G; azar)
fa = firmar(string("Ana:", A), xa, G; azar)
println("Bruno acepta lo de Ana: ", firma_buena(string("Ana:", A), fa, ya, G))
e, E = comprometer(G; azar)
fe = firmar(string("Ana:", E), xe, G; azar)
println("Bruno acepta lo de Eva: ", firma_buena(string("Ana:", E), fe, ya, G))
