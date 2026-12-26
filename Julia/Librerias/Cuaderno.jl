#============================================================================

Cuaderno.jl — el cuaderno de un solo uso, y lo que pasa si se usa dos veces

El cuaderno es una lista de números sorteados, tan larga como el mensaje. Se
suma para cifrar y se resta para descifrar.

    include("Cuaderno.jl")
    k = cuaderno(9)
    secreto = sumar("VENMAÑANA", k)
    restar(secreto, k)                      # "VENMAÑANA"
    filtra(ESPAÑOL, fill(1/27, 27))         # 0 bits: no se escapa nada

============================================================================#

include("Vigenere.jl")
include("Canal.jl")

"""
    cuaderno(n; azar) -> Vector{Int}

`n` números de 0 a 26, sorteados con la misma probabilidad.
"""
cuaderno(n; azar = Random.default_rng()) = rand(azar, 0:26, n)

"""
    sumar(mensaje, k) -> String

El mensaje cifrado con los números de `k`, uno por letra.
"""
sumar(mensaje, k) = texto(numeros(mensaje) .+ k)

"""
    restar(cifrado, k) -> String

El mensaje, quitando los números de `k`.
"""
restar(cifrado, k) = texto(numeros(cifrado) .- k)

"""
    filtra(mensajes, claves) -> Float64

Cuántos bits sobre una letra del mensaje da ver la letra cifrada.
`mensajes[i]` y `claves[i]` son las probabilidades de cada letra.
"""
function filtra(mensajes, claves)
    n = length(mensajes)
    canal = [claves[mod(c - m, n)+1] for m in 0:n-1, c in 0:n-1]
    return max(0.0, informacion(mensajes, canal))   # sin el −0 del redondeo
end

const PAREJAS = let m = numeros(quijote()), v = ones(27, 27)
    for i in 1:length(m)-1
        v[m[i]+1, m[i+1]+1] += 1
    end
    log2.(v ./ sum(v; dims = 2))
end

"""
    suena(trozo) -> Float64

Cuánto suena a español un trozo de texto: la media de bits de cada pareja de
letras seguidas (cuanto más cerca de cero, mejor).
"""
function suena(trozo)
    m = numeros(trozo)
    return sum(PAREJAS[m[i]+1, m[i+1]+1] for i in 1:length(m)-1) /
           (length(m) - 1)
end

"""
    deslizar(resta, palabra) -> Vector{Tuple}

`resta` es la diferencia de dos mensajes cifrados con el mismo cuaderno. Supone
que `palabra` está en el primero, en cada lugar posible, y mira qué saldría en
el segundo: lista de (cuánto suena, lugar, trozo), de mejor a peor.
"""
function deslizar(resta, palabra)
    p = numeros(palabra)
    n = length(p)
    pruebas = map(1:length(resta)-n+1) do i
        trozo = texto(p .- resta[i:i+n-1])
        (suena(trozo), i, trozo)
    end
    return sort(pruebas; rev = true)
end
