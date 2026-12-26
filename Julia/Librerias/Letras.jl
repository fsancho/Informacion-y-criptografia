#============================================================================

Letras.jl — pasar de letras a números, y al revés

Casi todo este libro hace cuentas con mensajes, y para eso las letras tienen
que ser números. Aquí la A es el 0 y la Z el 26: 27 letras, con la Ñ. Los
acentos se quitan, y lo que no es una letra, también.

    include("Letras.jl")
    limpiar("¡Mañana, a las 8!")     # "MAÑANAALAS"
    numeros("ABZ")                   # [0, 1, 26]
    texto([0, 1, 26])                # "ABZ"
    quijote(1000)                    # un trozo de español de verdad

============================================================================#

const ABC = collect("ABCDEFGHIJKLMNÑOPQRSTUVWXYZ")
const LUGAR = Dict(letra => k - 1 for (k, letra) in enumerate(ABC))

"""
    limpiar(mensaje; espacios = false) -> String

El mensaje en mayúsculas, sin acentos y solo con las 27 letras. Con
`espacios = true` se conserva un espacio entre palabra y palabra.
"""
function limpiar(mensaje; espacios = false)
    sin_acentos = Dict('Á' => 'A', 'É' => 'E', 'Í' => 'I', 'Ó' => 'O',
                       'Ú' => 'U', 'Ü' => 'U', 'À' => 'A', 'Ç' => 'C')
    limpio = Char[]
    for c in uppercase(mensaje)
        c = get(sin_acentos, c, c)
        if haskey(LUGAR, c)
            push!(limpio, c)
        elseif espacios && !isempty(limpio) && limpio[end] != ' '
            push!(limpio, ' ')
        end
    end
    return String(limpio)
end

"""
    numeros(mensaje) -> Vector{Int}

Cada letra del mensaje, por su número: de A = 0 a Z = 26.
"""
numeros(mensaje) = [LUGAR[c] for c in limpiar(mensaje)]

"""
    texto(lista) -> String

Al revés que `numeros`: las letras que corresponden a una lista de números.
"""
texto(lista) = String([ABC[mod(k, 27)+1] for k in lista])

"""
    quijote(n = 200_000; desde = 1, espacios = false) -> String

`n` letras seguidas del principio del Quijote, ya limpias, desde la letra
`desde`. Es el español con el que se hacen las cuentas de este libro.
"""
function quijote(n = 200_000; desde = 1, espacios = false)
    entero = read(joinpath(@__DIR__, "datos", "quijote.txt"), String)
    letras = collect(limpiar(entero; espacios))
    return String(letras[desde:min(end, desde + n - 1)])
end

"""
    frecuencias(cosas) -> Dict

Qué parte de las veces sale cada cosa distinta de una lista (o cada letra de
un texto).
"""
function frecuencias(cosas)
    veces = Dict{eltype(cosas),Int}()
    for c in cosas
        veces[c] = get(veces, c, 0) + 1
    end
    total = sum(values(veces))
    return Dict(c => v / total for (c, v) in veces)
end
