#=
Ejemplos_Lengua.jl — prácticas del capítulo «La letra que sigue»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. ¿Quién escribe? Reconocer un idioma por la sorpresa
  2. Rellenar huecos
  3. Qué letras sorprenden dentro de una palabra
=#

## Preparación
include("../../Librerias/Lengua.jl")
using Printf, Plots

libro = quijote(180_000)

## 1. ¿Quién escribe? Reconocer un idioma por la sorpresa
# Dos modelos pequeños, uno por idioma, y a cada frase se la queda el que menos se sorprende.
ingles = """It was the best of times, it was the worst of times, it was the age of wisdom, it was the age of
    foolishness, it was the epoch of belief, it was the epoch of incredulity, it was the season of light, it was the
    season of darkness, it was the spring of hope, it was the winter of despair, we had everything before us, we had
    nothing before us, we were all going direct to heaven, we were all going direct the other way."""
modelos = ["español" => aprender(first(libro, 330), 2), "inglés" => aprender(ingles, 2)]
for frase in ("the winter was cold and the light was poor", "el invierno era largo y la luz era poca",
              "no todo lo que brilla es oro", "all that glitters is not gold")
    costes = [bits_por_letra(m, frase) for (_, m) in modelos]
    @printf("%-45s %s\n", frase, modelos[argmin(costes)][1])
end

## 2. Rellenar huecos
#=
Se tapa una letra de cada cinco, y se pone en su sitio la más probable según las cuatro anteriores. Con lo de detrás
también a la vista se acertaría más: pruébalo.
=#
m = aprender(libro, 4)
nuevo = collect(quijote(3000; desde = 190_001))
tapadas = 5:5:3000
aciertos = count(tapadas) do i
    ps = probabilidades(m, nuevo[i-4:i-1])
    argmax(ps) == nuevo[i]
end
@printf("acierta %d de %d huecos (el %.0f %%); diciendo siempre E, acertaría el %.0f %%\n", aciertos, length(tapadas),
        100aciertos / length(tapadas), 100count(i -> nuevo[i] == 'E', tapadas) / length(tapadas))

## 3. Qué letras sorprenden dentro de una palabra
# La sorpresa de cada letra de una frase: los picos están al empezar las palabras.
frase = collect(limpiar("el caballero andante llego a la venta al anochecer"))
s = [sorpresa(probabilidades(m, frase[max(1, i - 4):i-1])[frase[i]]) for i in eachindex(frase)]
display(bar(s; xticks = (eachindex(frase), string.(frase)), label = "", ylabel = "bits", size = (900, 300)))
for (c, b) in zip(frase, s)
    b > 6 && @printf("%s: %.1f bits\n", c, b)
end
