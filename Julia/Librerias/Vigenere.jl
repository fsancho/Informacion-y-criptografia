#============================================================================

Vigenere.jl — cifrar sumando una palabra que se repite, y romperlo

Las letras son números (A = 0 … Z = 26) y las sumas dan la vuelta: después de
la Z viene la A.

    include("Vigenere.jl")
    secreto = cifrar("ATACAMOS AL ALBA", "SOL")
    descifrar(secreto, "SOL")               # "ATACAMOSALALBA"
    coincidencias(secreto, 3)               # letras iguales a tres de distancia
    romper(cifrar(quijote(600), "MOLINO"))  # encuentra la clave

============================================================================#

include("Letras.jl")

"Las frecuencias de las 27 letras en español, contadas en el Quijote."
const ESPAÑOL = [get(frecuencias(collect(quijote())), c, 0.0) for c in ABC]

"""
    cifrar(mensaje, clave) -> String

Suma a cada letra del mensaje la que le toca de la clave, que se repite.
"""
function cifrar(mensaje, clave)
    m, k = numeros(mensaje), numeros(clave)
    return texto([m[i] + k[mod1(i, length(k))] for i in eachindex(m)])
end

"""
    descifrar(cifrado, clave) -> String

Quita la clave: la misma cuenta, restando.
"""
function descifrar(cifrado, clave)
    c, k = numeros(cifrado), numeros(clave)
    return texto([c[i] - k[mod1(i, length(k))] for i in eachindex(c)])
end

"""
    coincidencias(mensaje, d) -> Float64

Qué parte de las letras es igual a la que está `d` lugares más allá.
"""
function coincidencias(mensaje, d)
    m = numeros(mensaje)
    return count(m[i] == m[i+d] for i in 1:length(m)-d) / (length(m) - d)
end

"""
    indice(mensaje) -> Float64

La probabilidad de que dos letras del mensaje, elegidas al azar en lugares
distintos, sean iguales.
"""
function indice(mensaje)
    n = length(mensaje)
    veces = [count(==(c), mensaje) for c in ABC]
    return sum(v * (v - 1) for v in veces) / (n * (n - 1))
end

"""
    columnas(cifrado, n) -> Vector{String}

Las letras que llevan la misma letra de una clave de longitud `n`.
"""
columnas(cifrado, n) = [String(collect(cifrado)[i:n:end]) for i in 1:n]

"""
    parecido(columna, k) -> Float64

Cuánto se parecen al español las frecuencias de la columna si se le quita `k`.
"""
function parecido(columna, k)
    m = numeros(columna)
    return sum(ESPAÑOL[mod(x - k, 27)+1] for x in m) / length(m)
end

"""
    mejor_letra(columna) -> Int

El desplazamiento que deja la columna más parecida al español.
"""
mejor_letra(columna) = argmax(k -> parecido(columna, k), 0:26)

"""
    longitud(cifrado; hasta = 20) -> Int

La longitud de la clave: la más corta con la que las letras de una misma
columna se repiten casi tanto (el 85 %) como con la mejor de todas. No prueba
las que dejarían menos de diez letras por columna.
"""
function longitud(cifrado; hasta = 20)
    hasta = clamp(length(cifrado) ÷ 10, 1, hasta)
    medias = [sum(indice, columnas(cifrado, n)) / n for n in 1:hasta]
    return findfirst(>=(0.85 * maximum(medias)), medias)
end

"""
    romper(cifrado; hasta = 20) -> String

La clave, sin que nadie la diga: primero su longitud y luego cada letra.
"""
function romper(cifrado; hasta = 20)
    n = longitud(cifrado; hasta)
    return texto([mejor_letra(c) for c in columnas(cifrado, n)])
end
