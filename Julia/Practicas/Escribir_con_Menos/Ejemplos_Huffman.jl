#=
Ejemplos_Huffman.jl — prácticas del capítulo «Escribir con menos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Cuánto le sobraba a Morse
  2. Huffman contra partir por el peso
  3. El código de un idioma para escribir en otro
=#

## Preparación
include("../../Librerias/Huffman.jl")
using Printf, Random

frec = frecuencias(collect(quijote()))

## 1. Cuánto le sobraba a Morse
#=
En tiempo: un punto dura 1; una raya, 3; entre señales, 1; y entre letras, 3. Se compara el Morse de verdad con el mejor
reparto de esas mismas señales: las más cortas, para las letras más frecuentes.
=#
morse = Dict('A' => ".-", 'B' => "-...", 'C' => "-.-.", 'D' => "-..", 'E' => ".", 'F' => "..-.", 'G' => "--.",
             'H' => "....", 'I' => "..", 'J' => ".---", 'K' => "-.-", 'L' => ".-..", 'M' => "--", 'N' => "-.",
             'Ñ' => "--.--", 'O' => "---", 'P' => ".--.", 'Q' => "--.-", 'R' => ".-.", 'S' => "...", 'T' => "-",
             'U' => "..-", 'V' => "...-", 'W' => ".--", 'X' => "-..-", 'Y' => "-.--", 'Z' => "--..")
dura(señal) = sum(c == '.' ? 1 : 3 for c in señal) + length(señal) - 1 + 3
letras = sort(collect(keys(frec)); by = c -> -frec[c])
tiempos = sort([dura(morse[c]) for c in letras])
@printf("Morse, en español:       %.2f por letra\n", sum(frec[c] * dura(morse[c]) for c in letras))
@printf("mejor reparto de señales: %.2f por letra\n", sum(frec[c] * t for (c, t) in zip(letras, tiempos)))

## 2. Huffman contra partir por el peso
# ¿Cuántas veces gana, y por cuánto? Partir desde arriba (el método de Fano) casi siempre empata.
Random.seed!(1)
gana, mayor = 0, 0.0
for _ in 1:5000
    p = rand(12) .^ 2
    p ./= sum(p)
    f = Dict(k => p[k] for k in 1:12)
    diferencia = de_media(p, por_mitades(p)) - longitud_media(huffman(f), f)
    global gana += diferencia > 1e-9
    global mayor = max(mayor, diferencia)
end
println("Huffman es mejor en $gana de 5000 casos; como mucho, por ", round(mayor; digits = 3), " bits")

## 3. El código de un idioma para escribir en otro
#=
Un código hecho para el español, usado con un texto en inglés. Lo que se paga de más es, casi, la divergencia entre los
dos idiomas.
=#
ingles = limpiar("""Call me Ishmael. Some years ago, never mind how long precisely, having little or no money in my
    purse, and nothing particular to interest me on shore, I thought I would sail about a little and see the watery part
    of the world. It is a way I have of driving off the spleen and regulating the circulation.""")
fi = frecuencias(collect(ingles))
fe = Dict(c => (get(frec, c, 0) + 1e-5) for c in ABC)       # (la K y la W casi no salen en el Quijote)
@printf("con su propio código:   %.3f bits por letra\n", longitud_media(huffman(fi), fi))
@printf("con el código español:  %.3f\n", longitud_media(huffman(fe), fi))
