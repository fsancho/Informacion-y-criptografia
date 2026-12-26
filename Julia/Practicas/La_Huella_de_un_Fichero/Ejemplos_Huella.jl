#=
Ejemplos_Huella.jl — prácticas del capítulo «La huella de un fichero»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Dos contratos con la misma huella
  2. Una cadena de páginas
=#

## Preparación
include("../../Librerias/Huella.jl")

azar = MersenneTwister(1)

## 1. Dos contratos con la misma huella
#=
Cada contrato tiene doce sitios donde se puede poner una cosa u otra sin cambiar lo que dice: 4096 versiones del bueno y
otras tantas del malo. Con una huella de 22 bits, es muy probable que una de unas coincida con una de otras.
=#
function version(v, cantidad)
    elige(k, a, b) = v >> k & 1 == 0 ? a : b
    return string("Yo, Ana,", elige(0, " ", "  "), "me ", elige(1, "comprometo", "obligo"), " a pagar", elige(2, " a Bruno", " a Don Bruno"),
                  elige(3, " ", " la cantidad de "), cantidad, " euros", elige(4, "", ","), elige(5, " antes", " no más tarde"), " del día ",
                  elige(6, "1", "uno"), " de ", elige(7, "mayo", "Mayo"), elige(8, ".", ". "), elige(9, " Firmado", " Lo firmo"),
                  elige(10, "", ","), elige(11, " Ana", " Ana."))
end
buenos = Dict(huella_corta(version(v, 100), 22) => v for v in 0:4095)
parejas = [(buenos[h], v) for v in 0:4095 for h in (huella_corta(version(v, 9000), 22),) if haskey(buenos, h)]
println("parejas con la misma huella de 22 bits: ", length(parejas), " (se esperaba ", round(4096^2 / 2^22; digits = 1), ")")
for (b, m) in first(parejas, 1)
    println(version(b, 100), "\n", version(m, 9000))
end

## 2. Una cadena de páginas
# Cada página lleva la huella de la anterior y un número buscado para que la suya empiece por 12 ceros.
function pagina(anterior, texto; ceros = 12)
    k = 0
    while huella_corta(string(anterior, texto, k), ceros) != 0
        k += 1
    end
    return (texto = texto, k = k, huella = huella(string(anterior, texto, k)))
end
cadena, anterior = [], "principio"
for t in ("Ana paga 3 a Bruno", "Bruno paga 1 a Carla", "Carla paga 2 a Ana", "Ana paga 5 a Carla")
    global anterior
    push!(cadena, pagina(anterior, t))
    anterior = cadena[end].huella
end
foreach(p -> println(rpad(p.texto, 22), " pruebas: ", lpad(p.k + 1, 5), "   ", p.huella[1:16], "…"), cadena)
function correcta(cadena)
    anterior = "principio"
    for p in cadena
        huella(string(anterior, p.texto, p.k)) == p.huella || return false
        anterior = p.huella
    end
    return true
end
cambiada = copy(cadena)
cambiada[2] = merge(cadena[2], (texto = "Bruno paga 9 a Carla",))
println("la cadena cuadra: ", correcta(cadena), "; con la segunda página cambiada: ", correcta(cambiada))
