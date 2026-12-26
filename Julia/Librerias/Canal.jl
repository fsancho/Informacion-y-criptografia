#============================================================================

Canal.jl — mandar bits por un cable que cambia algunos

El cable cambia cada bit con probabilidad p, sin que un error influya en otro.
Las palabras son números enteros de 64 bits (sus n primeras cifras en base
dos): así, compararlas es muy rápido.

    include("Canal.jl")
    capacidad(0.1)                          # 0.531 bits por cada bit mandado
    fallo_mayoria(0.1, 3)                   # repetir tres veces
    codigo = codigo_al_azar(24, 6)          # 64 palabras sorteadas, de 24 bits
    fallos(codigo, 24, 0.1)                 # qué parte se lee mal

============================================================================#

include("Entropia.jl")
using Random

"""
    capacidad(p) -> Float64

Los bits útiles que caben, como mucho, en cada bit que se manda por el cable.
"""
capacidad(p) = 1 - binaria(p)

"""
    fallo_mayoria(p, n) -> Float64

La probabilidad de leer mal un bit repetido `n` veces (impar) si se hace caso
a la mayoría.
"""
fallo_mayoria(p, n) = sum(binomial(n, k) * p^k * (1 - p)^(n - k)
                          for k in (n+1)÷2:n)

"""
    codigo_al_azar(n, k; azar) -> Vector{UInt64}

`2^k` palabras de `n` bits, sorteadas a cara o cruz sin ningún cuidado.
"""
codigo_al_azar(n, k; azar = Random.default_rng()) =
    [rand(azar, UInt64) >> (64 - n) for _ in 1:2^k]

"""
    ruido(n, p; azar) -> UInt64

Los errores del cable en una palabra de `n` bits: un 1 donde hay que cambiar.
"""
function ruido(n, p; azar = Random.default_rng())
    r = UInt64(0)
    for _ in 1:n
        r = 2r + (rand(azar) < p)
    end
    return r
end

"""
    mas_cercana(codigo, llega) -> Int

El lugar, en el código, de la palabra que menos se diferencia de la que llega.
"""
function mas_cercana(codigo, llega)
    mejor, donde = 65, 0
    for (i, palabra) in enumerate(codigo)
        d = count_ones(xor(palabra, llega))
        d < mejor && ((mejor, donde) = (d, i))
    end
    return donde
end

"""
    fallos(codigo, n, p; veces = 2000, azar) -> Float64

Qué parte de los mensajes se lee mal al mandar palabras del código.
"""
function fallos(codigo, n, p; veces = 2000, azar = Random.default_rng())
    mal = 0
    for _ in 1:veces
        i = rand(azar, eachindex(codigo))
        mal += mas_cercana(codigo, xor(codigo[i], ruido(n, p; azar))) != i
    end
    return mal / veces
end

"""
    informacion(entrada, canal) -> Float64

La información mutua entre lo que se manda y lo que llega. `entrada[x]` es la
probabilidad de mandar x, y `canal[x, y]`, la de que x llegue como y.
"""
function informacion(entrada, canal)
    salida = [sum(entrada[x] * canal[x, y] for x in axes(canal, 1))
              for y in axes(canal, 2)]
    duda = sum(entrada[x] * entropia(canal[x, :]) for x in axes(canal, 1))
    return max(0.0, entropia(salida) - duda)
end
